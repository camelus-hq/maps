import 'dart:async';
import 'dart:io';

import 'package:http/http.dart' as http;
import 'package:path_provider/path_provider.dart';

import '../../core/errors/app_exception.dart';
import '../../domain/entities/speech_model.dart';
import '../../domain/ports/speech_model_store.dart';

/// [SpeechModelStore] that downloads the model over HTTP into the app's support
/// directory.
///
/// The download is **resumable** (`Range: bytes=<have>-` against a `.part`
/// file) and **atomic**: the partial is only renamed into place once the whole
/// body arrived and its length matches what the server promised, so a cancelled
/// or truncated download is never mistaken for an installed model. All external
/// data is treated as hostile — a missing/!numeric `Content-Length`, a server
/// that ignores `Range`, a short body and a disk error each have an explicit
/// path, and the size is always re-checked on the bytes written.
class HttpSpeechModelStore implements SpeechModelStore {
  HttpSpeechModelStore({
    required this.client,
    required this.url,
    this.info = fluidSpeechMini,
    Future<Directory> Function()? directory,
    this.connectTimeout = const Duration(seconds: 30),
    this.inactivityTimeout = const Duration(seconds: 60),
  }) : _directory = directory ?? getApplicationSupportDirectory;

  final http.Client client;

  /// The model's download URL (from `AppConfig.speechModelUrl`).
  final String url;

  @override
  final SpeechModelInfo info;

  /// Where the model is written. Overridden in tests.
  final Future<Directory> Function() _directory;

  final Duration connectTimeout;
  final Duration inactivityTimeout;

  /// Progress is reported at most once per this many bytes, so a fast download
  /// does not rebuild the UI for every socket chunk.
  static const int _progressStep = 256 * 1024;

  /// A downloaded file smaller than this is treated as a failed download even
  /// when the server sent no length.
  static const int _minimumBytes = 1024;

  Future<File> _file() async =>
      File('${(await _directory()).path}/${info.fileName}');

  Future<File> _partialFile() async =>
      File('${(await _directory()).path}/${info.fileName}.part');

  @override
  Future<String> filePath() async => (await _file()).path;

  @override
  Future<bool> isInstalled() async {
    final File file = await _file();
    if (!await file.exists()) {
      return false;
    }
    // The file only reaches this name after a verified, complete download (see
    // [download]); the size sanity check guards a hand-placed or truncated file.
    return await file.length() >= _minimumBytes;
  }

  @override
  Future<int> partialBytes() async {
    final File part = await _partialFile();
    if (!await part.exists()) {
      return 0;
    }
    return part.length();
  }

  @override
  Future<SpeechModelProbe> probe() async {
    final Uri? uri = Uri.tryParse(url);
    if (uri == null || (uri.scheme != 'http' && uri.scheme != 'https')) {
      return const SpeechModelProbe(reachable: false);
    }
    try {
      final http.StreamedResponse response = await client
          .send(http.Request('HEAD', uri))
          .timeout(connectTimeout);
      if (response.statusCode >= 200 && response.statusCode < 300) {
        return SpeechModelProbe(
          reachable: true,
          totalBytes: _totalFromHeaders(response, 0),
        );
      }
      // Some hosts refuse HEAD; ask for a single byte instead.
      if (response.statusCode == 405 || response.statusCode == 501) {
        return await _probeWithRange(uri);
      }
      return const SpeechModelProbe(reachable: false);
    } on TimeoutException {
      return const SpeechModelProbe(reachable: false);
    } catch (_) {
      return const SpeechModelProbe(reachable: false);
    }
  }

  Future<SpeechModelProbe> _probeWithRange(Uri uri) async {
    try {
      final http.Request request = http.Request('GET', uri)
        ..headers['range'] = 'bytes=0-0';
      final http.StreamedResponse response = await client
          .send(request)
          .timeout(connectTimeout);
      if (response.statusCode != 206 && response.statusCode != 200) {
        return const SpeechModelProbe(reachable: false);
      }
      // Drain (and discard) the single byte.
      await response.stream.drain<void>().timeout(inactivityTimeout);
      return SpeechModelProbe(
        reachable: true,
        totalBytes: _totalFromHeaders(response, 0),
      );
    } on TimeoutException {
      return const SpeechModelProbe(reachable: false);
    } catch (_) {
      return const SpeechModelProbe(reachable: false);
    }
  }

  @override
  Stream<SpeechDownloadProgress> download() async* {
    final Uri? uri = Uri.tryParse(url);
    if (uri == null || (uri.scheme != 'http' && uri.scheme != 'https')) {
      yield const SpeechDownloadProgress(
        stage: SpeechModelStage.failed,
        error: ValidationException('The model source is not a valid URL.'),
      );
      return;
    }

    final File part = await _partialFile();
    final File target = await _file();
    try {
      await part.parent.create(recursive: true);
    } on FileSystemException catch (error) {
      yield SpeechDownloadProgress(
        stage: SpeechModelStage.failed,
        error: NetworkException(
          'Could not open the model directory.',
          cause: error,
        ),
      );
      return;
    }

    int have = await part.exists() ? await part.length() : 0;
    final http.Request request = http.Request('GET', uri);
    if (have > 0 && !await target.exists()) {
      request.headers['range'] = 'bytes=$have-';
    } else {
      have = 0;
    }

    final http.StreamedResponse response;
    try {
      response = await client.send(request).timeout(connectTimeout);
    } on TimeoutException {
      yield const SpeechDownloadProgress(
        stage: SpeechModelStage.failed,
        error: RequestTimeoutException('The model download timed out.'),
      );
      return;
    } catch (error) {
      yield SpeechDownloadProgress(
        stage: SpeechModelStage.failed,
        error: OfflineException(
          'Could not reach the model source.',
          cause: error,
        ),
      );
      return;
    }

    if (response.statusCode == 416) {
      // The partial is already the whole file: promote it.
      yield* _finish(part, target, have, await _lengthOf(part));
      return;
    }
    if (response.statusCode != 200 && response.statusCode != 206) {
      yield SpeechDownloadProgress(
        stage: SpeechModelStage.failed,
        received: have,
        error: NetworkException(
          'The model source returned HTTP ${response.statusCode}.',
        ),
      );
      return;
    }
    // A 200 means the server ignored our Range: start over.
    final bool resumed = response.statusCode == 206 && have > 0;
    if (!resumed) {
      have = 0;
    }
    final int total = _totalFromHeaders(response, have);

    final IOSink sink;
    try {
      sink = part.openWrite(mode: resumed ? FileMode.append : FileMode.write);
    } on FileSystemException catch (error) {
      yield SpeechDownloadProgress(
        stage: SpeechModelStage.failed,
        received: have,
        total: total,
        error: NetworkException(
          'Could not write the model file.',
          cause: error,
        ),
      );
      return;
    }

    int received = have;
    int reported = -_progressStep;
    yield SpeechDownloadProgress(
      stage: SpeechModelStage.downloading,
      received: received,
      total: total,
    );
    try {
      await for (final List<int> chunk in response.stream.timeout(
        inactivityTimeout,
      )) {
        sink.add(chunk);
        received += chunk.length;
        if (received - reported >= _progressStep) {
          reported = received;
          yield SpeechDownloadProgress(
            stage: SpeechModelStage.downloading,
            received: received,
            total: total,
          );
        }
      }
      await sink.flush();
      await sink.close();
    } on TimeoutException {
      await _closeQuietly(sink);
      yield SpeechDownloadProgress(
        stage: SpeechModelStage.failed,
        received: received,
        total: total,
        error: RequestTimeoutException('The model download stalled.'),
      );
      return;
    } catch (error) {
      await _closeQuietly(sink);
      yield SpeechDownloadProgress(
        stage: SpeechModelStage.failed,
        received: received,
        total: total,
        error: NetworkException('The model download failed.', cause: error),
      );
      return;
    }

    if (received < _minimumBytes || (total > 0 && received != total)) {
      yield SpeechDownloadProgress(
        stage: SpeechModelStage.failed,
        received: received,
        total: total,
        error: NetworkException(
          'The model download is incomplete ($received of $total bytes).',
        ),
      );
      return;
    }
    yield* _finish(part, target, received, total);
  }

  /// Moves the completed partial into place and reports readiness.
  Stream<SpeechDownloadProgress> _finish(
    File part,
    File target,
    int received,
    int total,
  ) async* {
    try {
      if (await target.exists()) {
        await target.delete();
      }
      await part.rename(target.path);
    } on FileSystemException catch (error) {
      yield SpeechDownloadProgress(
        stage: SpeechModelStage.failed,
        received: received,
        total: total,
        error: NetworkException('Could not save the model file.', cause: error),
      );
      return;
    }
    yield SpeechDownloadProgress(
      stage: SpeechModelStage.ready,
      received: received,
      total: total > 0 ? total : received,
    );
  }

  @override
  Future<void> remove() async {
    for (final File file in <File>[await _file(), await _partialFile()]) {
      try {
        if (await file.exists()) {
          await file.delete();
        }
      } on FileSystemException {
        // Best effort: the caller re-reads the state afterwards.
      }
    }
  }

  /// The promised body length from a response: `Content-Range` when present
  /// (a resumed 206), else `Content-Length`, plus the bytes already held.
  static int _totalFromHeaders(http.StreamedResponse response, int have) {
    final String? range = response.headers['content-range'];
    if (range != null) {
      final int slash = range.lastIndexOf('/');
      if (slash >= 0) {
        final int? total = int.tryParse(range.substring(slash + 1).trim());
        if (total != null && total > 0) {
          return total;
        }
      }
    }
    final int? length = int.tryParse(response.headers['content-length'] ?? '');
    if (length == null || length <= 0) {
      return 0;
    }
    // A 206 sends only the remaining bytes: the total is have + length.
    return response.statusCode == 206 ? have + length : length;
  }

  static Future<int> _lengthOf(File file) async =>
      await file.exists() ? file.length() : 0;

  Future<void> _closeQuietly(IOSink sink) async {
    try {
      await sink.close();
    } catch (_) {
      // The partial stays on disk for the next attempt.
    }
  }
}
