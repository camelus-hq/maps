/// Screen-space hit-testing for the pins the map draws itself.
///
/// The Mapbox annotation plugin's own click events do not fire for our point
/// annotation managers on Android, so a tap on a pin was resolving to the map
/// POI underneath instead of the pin. The adapter therefore matches taps in the
/// map's own pixel space: a tap selects the nearest pin whose drawn body
/// contains it.
///
/// All coordinates are logical map pixels, the same space `MapboxMap`'s
/// `pixelForCoordinate` returns and `MapContentGestureContext.touchPosition`
/// uses.
library;

/// True when a tap at ([touchX], [touchY]) is inside the drawn body of a pin
/// whose tip sits on ([anchorX], [anchorY]).
///
/// The result pin hangs *above* its coordinate: [halfWidth] either side, up to
/// [height] above the tip, and [bottomSlop] below it (the tip itself plus a
/// little slack for a fat finger).
bool tipPinContains(
  double touchX,
  double touchY,
  double anchorX,
  double anchorY, {
  double halfWidth = 20,
  double height = 50,
  double bottomSlop = 8,
}) =>
    (touchX - anchorX).abs() <= halfWidth &&
    touchY - anchorY <= bottomSlop &&
    touchY - anchorY >= -height;

/// True when a tap at ([touchX], [touchY]) is inside a badge centred on
/// ([anchorX], [anchorY]) — the friend avatar and its name pill.
bool centredPinContains(
  double touchX,
  double touchY,
  double anchorX,
  double anchorY, {
  double halfWidth = 34,
  double halfHeight = 46,
}) =>
    (touchX - anchorX).abs() <= halfWidth &&
    (touchY - anchorY).abs() <= halfHeight;
