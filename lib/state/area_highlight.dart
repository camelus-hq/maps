import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../core/errors/app_exception.dart';
import '../domain/entities/area_outline.dart';
import '../domain/entities/lat_lon_bounds.dart';
import '../domain/entities/place.dart';
import 'ports.dart';

/// Draws the outline of a selected **area** result (a region, city or street).
///
/// The geocoder reports an area's extent but not its exact shape, so [show]
/// paints the coarse rectangle at once and then replaces it with the boundary
/// fetched from OpenStreetMap. The replacement is dropped if another area was
/// selected in the meantime, and a fetch failure simply leaves the rectangle —
/// the map never blanks and nothing here can throw into the UI.
class AreaHighlightController extends Notifier<AreaOutline?> {
  /// Set when the provider is disposed, so a boundary fetch that resolves after
  /// teardown does not touch a dead `ref`.
  bool _disposed = false;

  @override
  AreaOutline? build() {
    ref.onDispose(() => _disposed = true);
    return null;
  }

  /// Highlights [place]. A place without a reported extent clears the highlight
  /// (there is nothing to outline).
  ///
  /// Returns as soon as the coarse rectangle is drawn; the exact boundary is
  /// fetched in the background and swapped in when it arrives, so the caller can
  /// fit the camera without waiting on the network.
  Future<void> show(Place place) async {
    final LatLonBounds? bounds = place.bounds;
    if (bounds == null) {
      clear();
      return;
    }
    final AreaOutline rough = AreaOutline.rectangle(bounds);
    state = rough;
    await ref.read(mapServiceProvider).setAreaHighlight(rough);
    if (_disposed) {
      return;
    }
    unawaited(_refine(place, rough));
  }

  /// Fetches the exact boundary and replaces [rough] with it, unless another
  /// selection (or a clear) superseded this one while it was in flight.
  Future<void> _refine(Place place, AreaOutline rough) async {
    final AreaOutline? precise;
    try {
      precise = await ref.read(areaOutlineSourceProvider).outlineFor(place);
    } on AppException {
      return;
    } catch (_) {
      // A boundary is a nicety; the coarse rectangle stays. Never propagate an
      // unexpected transport error into the selection flow.
      return;
    }
    if (_disposed || !identical(state, rough)) {
      return; // torn down, or a later selection superseded this one
    }
    if (precise != null && precise.isNotEmpty) {
      state = precise;
      await ref.read(mapServiceProvider).setAreaHighlight(precise);
    }
  }

  /// Removes the highlight.
  void clear() {
    if (state == null && ref.read(mapServiceProvider).areaHighlight == null) {
      return;
    }
    state = null;
    unawaited(ref.read(mapServiceProvider).setAreaHighlight(null));
  }
}

/// The area outline currently drawn (the selected region/city/street), or
/// `null`.
final NotifierProvider<AreaHighlightController, AreaOutline?>
areaHighlightProvider = NotifierProvider<AreaHighlightController, AreaOutline?>(
  AreaHighlightController.new,
);
