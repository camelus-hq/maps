import 'dart:io';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:openmaps/data/ai/http_speech_model_store.dart';
import 'package:openmaps/domain/entities/speech_model.dart';

/// The model store: resumable, verified, atomic, and hostile-input safe.
void main() {
  late Directory dir;

  setUp(() async {
    dir = await Directory.systemTemp.createTemp('speech-model-test');
  });

  tearDown(() async {
    if (await dir.exists()) {
      await dir.delete(recursive: true);
    }
  });

  HttpSpeechModelStore build(http.Client client) => HttpSpeechModelStore(
    client: client,
    url: 'https://models.example.org/model.gguf',
    directory: () async => dir,
  );

  File modelFile() => File('${dir.path}/${fluidSpeechMini.fileName}');
  File partFile() => File('${dir.path}/${fluidSpeechMini.fileName}.part');

  /// A body of [size] bytes of a recognisable pattern.
  Uint8List body(int size) =>
      Uint8List.fromList(List<int>.generate(size, (int i) => (i % 251)));

  group('probe', () {
    test('reports the Content-Length from a HEAD', () async {
      late http.Request captured;
      final HttpSpeechModelStore store = build(
        MockClient((http.Request request) async {
          captured = request;
          return http.Response(
            '',
            200,
            headers: <String, String>{'content-length': '4096'},
          );
        }),
      );

      final SpeechModelProbe probe = await store.probe();

      expect(captured.method, 'HEAD');
      expect(probe.reachable, isTrue);
      expect(probe.totalBytes, 4096);
    });

    test('falls back to a one-byte range when HEAD is refused', () async {
      final List<http.Request> requests = <http.Request>[];
      final HttpSpeechModelStore store = build(
        MockClient((http.Request request) async {
          requests.add(request);
          if (request.method == 'HEAD') {
            return http.Response('', 405);
          }
          return http.Response(
            '',
            206,
            headers: <String, String>{
              'content-range': 'bytes 0-0/8000',
              'content-length': '1',
            },
          );
        }),
      );

      final SpeechModelProbe probe = await store.probe();

      expect(requests.map((http.Request r) => r.method), <String>[
        'HEAD',
        'GET',
      ]);
      expect(requests.last.headers['range'], 'bytes=0-0');
      expect(probe.reachable, isTrue);
      expect(probe.totalBytes, 8000);
    });

    test('reports unreachable on a failure or a bad response', () async {
      expect(
        await build(
          MockClient(
            (http.Request r) async => throw http.ClientException('offline'),
          ),
        ).probe(),
        const SpeechModelProbe(reachable: false),
      );
      expect(
        await build(
          MockClient((http.Request r) async => http.Response('', 500)),
        ).probe(),
        const SpeechModelProbe(reachable: false),
      );
      expect(
        await HttpSpeechModelStore(
          client: MockClient((http.Request r) async => http.Response('', 200)),
          url: 'not a url',
          directory: () async => dir,
        ).probe(),
        const SpeechModelProbe(reachable: false),
      );
    });
  });

  group('download', () {
    test('writes the model, reports progress and renames atomically', () async {
      final Uint8List bytes = body(600 * 1024);
      final HttpSpeechModelStore store = build(
        MockClient((http.Request request) async {
          return http.Response.bytes(
            bytes,
            200,
            headers: <String, String>{'content-length': '${bytes.length}'},
          );
        }),
      );

      final List<SpeechDownloadProgress> progress = await store
          .download()
          .toList();

      expect(progress.first.stage, SpeechModelStage.downloading);
      expect(progress.last.stage, SpeechModelStage.ready);
      expect(progress.last.total, bytes.length);
      expect(progress.last.received, bytes.length);
      // Progress is reported while the bytes flow, not only at the end.
      expect(
        progress
            .where(
              (SpeechDownloadProgress p) =>
                  p.stage == SpeechModelStage.downloading,
            )
            .length,
        greaterThan(1),
      );
      expect(await store.isInstalled(), isTrue);
      expect(await modelFile().length(), bytes.length);
      expect(await partFile().exists(), isFalse);
    });

    test('resumes a partial file with a Range request', () async {
      final Uint8List whole = body(64 * 1024);
      const int already = 32 * 1024;
      await partFile().writeAsBytes(whole.sublist(0, already));
      late http.Request captured;
      final HttpSpeechModelStore store = build(
        MockClient((http.Request request) async {
          captured = request;
          return http.Response.bytes(
            whole.sublist(already),
            206,
            headers: <String, String>{
              'content-range':
                  'bytes $already-${whole.length - 1}/${whole.length}',
              'content-length': '${whole.length - already}',
            },
          );
        }),
      );

      final List<SpeechDownloadProgress> progress = await store
          .download()
          .toList();

      expect(captured.headers['range'], 'bytes=$already-');
      expect(progress.first.received, already);
      expect(progress.first.total, whole.length);
      expect(progress.last.stage, SpeechModelStage.ready);
      expect(await modelFile().readAsBytes(), whole);
    });

    test('starts over when the server ignores the Range', () async {
      final Uint8List whole = body(48 * 1024);
      await partFile().writeAsBytes(whole.sublist(0, 1024));
      final HttpSpeechModelStore store = build(
        MockClient((http.Request request) async {
          return http.Response.bytes(
            whole,
            200, // no 206: the Range was ignored
            headers: <String, String>{'content-length': '${whole.length}'},
          );
        }),
      );

      await store.download().toList();

      expect(await modelFile().readAsBytes(), whole);
    });

    test('a truncated body fails and installs nothing', () async {
      final HttpSpeechModelStore store = build(
        MockClient((http.Request request) async {
          return http.Response.bytes(
            body(8 * 1024),
            200,
            headers: <String, String>{'content-length': '${64 * 1024}'},
          );
        }),
      );

      final List<SpeechDownloadProgress> progress = await store
          .download()
          .toList();

      expect(progress.last.stage, SpeechModelStage.failed);
      expect(progress.last.error, isNotNull);
      expect(await store.isInstalled(), isFalse);
      expect(
        await partFile().exists(),
        isTrue,
        reason: 'the partial is kept so the download can resume',
      );
    });

    test('an HTTP error is a typed failure', () async {
      final HttpSpeechModelStore store = build(
        MockClient((http.Request request) async => http.Response('nope', 403)),
      );

      final List<SpeechDownloadProgress> progress = await store
          .download()
          .toList();

      expect(progress.single.stage, SpeechModelStage.failed);
      expect('${progress.single.error}', contains('403'));
      expect(await store.isInstalled(), isFalse);
    });

    test('an offline client is a typed failure', () async {
      final HttpSpeechModelStore store = build(
        MockClient((http.Request request) async {
          throw http.ClientException('Connection refused');
        }),
      );

      final List<SpeechDownloadProgress> progress = await store
          .download()
          .toList();

      expect(progress.single.stage, SpeechModelStage.failed);
      expect(await store.isInstalled(), isFalse);
    });

    test('remove deletes the model and the partial', () async {
      final HttpSpeechModelStore store = build(
        MockClient((http.Request request) async => http.Response('', 500)),
      );
      await modelFile().writeAsBytes(body(4096));
      await partFile().writeAsBytes(body(2048));
      expect(await store.isInstalled(), isTrue);

      await store.remove();

      expect(await modelFile().exists(), isFalse);
      expect(await partFile().exists(), isFalse);
      expect(await store.isInstalled(), isFalse);
      expect(await store.partialBytes(), 0);
    });
  });

  test(
    'a resumed 206 without a Content-Range still totals correctly',
    () async {
      final Uint8List whole = body(20 * 1024);
      const int already = 8 * 1024;
      await partFile().writeAsBytes(whole.sublist(0, already));
      final HttpSpeechModelStore store = build(
        MockClient((http.Request request) async {
          return http.Response.bytes(
            whole.sublist(already),
            206,
            headers: <String, String>{
              'content-length': '${whole.length - already}',
            },
          );
        }),
      );

      final List<SpeechDownloadProgress> progress = await store
          .download()
          .toList();

      expect(progress.last.stage, SpeechModelStage.ready);
      expect(progress.last.total, whole.length);
      expect(await modelFile().length(), whole.length);
    },
  );
}
