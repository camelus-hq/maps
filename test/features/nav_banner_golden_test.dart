import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:openmaps/domain/entities/route.dart';
import 'package:openmaps/domain/entities/travel_mode.dart';
import 'package:openmaps/features/design/play.dart';
import 'package:openmaps/features/navigation/nav_style.dart';
import 'package:openmaps/features/navigation/widgets/nav_widgets.dart';
import 'package:openmaps/state/navigation.dart';

/// Golden for the car instruction banner: the turn glyph, distance, street name
/// and the lane-guidance strip (which the public Valhalla instance does not
/// always return, so it is guarded here).
void main() {
  testWidgets('car instruction banner with lane guidance', (
    WidgetTester tester,
  ) async {
    tester.view.physicalSize = const Size(420, 320);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    const NavState nav = NavState(
      status: NavStatus.navigating,
      mode: TravelMode.drive,
      totalMeters: 1700,
      traveledMeters: 1480,
      remaining: Duration(minutes: 6),
      distanceToNextManeuver: 220,
      nextManeuver: Maneuver(
        instruction: 'Turn left onto Messedamm',
        type: ManeuverType.turnLeft,
        streetName: 'Messedamm',
        // Real Messedamm lane guidance (left|left|through|through|right) with
        // the second (left) lane preferred for the turn.
        lanes: <LaneGuidance>[
          LaneGuidance(indications: <LaneIndication>[LaneIndication.left]),
          LaneGuidance(
            active: true,
            valid: true,
            indications: <LaneIndication>[LaneIndication.left],
          ),
          LaneGuidance(indications: <LaneIndication>[LaneIndication.straight]),
          LaneGuidance(indications: <LaneIndication>[LaneIndication.straight]),
          LaneGuidance(indications: <LaneIndication>[LaneIndication.right]),
        ],
      ),
    );

    await tester.pumpWidget(
      PlayTheme(
        colors: PlayColors.light,
        child: MediaQuery(
          data: const MediaQueryData(size: Size(420, 320)),
          child: ColoredBox(
            color: const Color(0xFFDDE3E0),
            child: Directionality(
              textDirection: TextDirection.ltr,
              child: Center(
                child: Padding(
                  padding: const EdgeInsets.all(12),
                  child: NavBanner(
                    nav: nav,
                    style: NavStyle.forMode(TravelMode.drive),
                    imperial: false,
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    await expectLater(
      find.byType(NavBanner),
      matchesGoldenFile('goldens/nav_banner_drive.png'),
    );
  });

  testWidgets('car instruction banner close to the turn', (
    WidgetTester tester,
  ) async {
    tester.view.physicalSize = const Size(420, 260);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    // Inside the 300 m approach span, past the 150/75/50 m dots: the bar is
    // part-filled and the milestone dots behind it flip to the banner colour.
    const NavState nav = NavState(
      status: NavStatus.navigating,
      mode: TravelMode.drive,
      totalMeters: 1700,
      traveledMeters: 1660,
      remaining: Duration(minutes: 1),
      distanceToNextManeuver: 40,
      nextManeuver: Maneuver(
        instruction: 'Turn left onto Messedamm',
        type: ManeuverType.turnLeft,
        streetName: 'Messedamm',
      ),
    );

    await tester.pumpWidget(
      PlayTheme(
        colors: PlayColors.light,
        child: MediaQuery(
          data: const MediaQueryData(size: Size(420, 260)),
          child: ColoredBox(
            color: const Color(0xFFDDE3E0),
            child: Directionality(
              textDirection: TextDirection.ltr,
              child: Center(
                child: Padding(
                  padding: const EdgeInsets.all(12),
                  child: NavBanner(
                    nav: nav,
                    style: NavStyle.forMode(TravelMode.drive),
                    imperial: false,
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    await expectLater(
      find.byType(NavBanner),
      matchesGoldenFile('goldens/nav_banner_drive_near.png'),
    );
  });
}
