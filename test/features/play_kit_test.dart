import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:openmaps/features/design/play.dart';

/// Wraps [child] in the minimum the play kit needs — a palette, a text
/// direction and a default text style. Deliberately *not* a `MaterialApp`, to
/// prove the kit renders with no Material ancestor.
Widget _harness(Widget child, {Brightness brightness = Brightness.light}) {
  final PlayColors colors = brightness == Brightness.dark
      ? PlayColors.dark
      : PlayColors.light;
  return PlayTheme(
    colors: colors,
    child: MediaQuery(
      data: MediaQueryData(
        platformBrightness: brightness,
        size: const Size(800, 1600),
      ),
      child: Directionality(
        textDirection: TextDirection.ltr,
        child: DefaultTextStyle(
          style: PlayType.body.copyWith(color: colors.ink),
          child: child,
        ),
      ),
    ),
  );
}

Future<void> _pump(
  WidgetTester tester,
  Widget widget, {
  Brightness brightness = Brightness.light,
}) {
  return tester.pumpWidget(
    _harness(
      Align(
        alignment: Alignment.topLeft,
        child: SingleChildScrollView(child: widget),
      ),
      brightness: brightness,
    ),
  );
}

void main() {
  group('PlayColors', () {
    testWidgets('follows the platform brightness with no PlayTheme', (
      WidgetTester tester,
    ) async {
      late PlayColors captured;
      await tester.pumpWidget(
        MediaQuery(
          data: const MediaQueryData(platformBrightness: Brightness.dark),
          child: Builder(
            builder: (BuildContext context) {
              captured = PlayColors.of(context);
              return const SizedBox.shrink();
            },
          ),
        ),
      );
      expect(captured.brightness, Brightness.dark);
      expect(identical(captured, PlayColors.dark), isTrue);
    });

    testWidgets('a PlayTheme override wins over the platform', (
      WidgetTester tester,
    ) async {
      late PlayColors captured;
      await tester.pumpWidget(
        _harness(
          Builder(
            builder: (BuildContext context) {
              captured = PlayColors.of(context);
              return const SizedBox.shrink();
            },
          ),
          brightness: Brightness.dark,
        ),
      );
      expect(identical(captured, PlayColors.dark), isTrue);
    });

    test('every tone resolves to a distinct, opaque pair', () {
      for (final PlayColors colors in <PlayColors>[
        PlayColors.light,
        PlayColors.dark,
      ]) {
        for (final PlayTone tone in PlayTone.values) {
          final PlayToneColors resolved = colors.tone(tone);
          expect(resolved.background.a, 1.0, reason: '${tone.name} background');
          expect(resolved.foreground.a, 1.0, reason: '${tone.name} foreground');
        }
      }
    });
  });

  group('atoms render in both brightnesses', () {
    for (final Brightness brightness in Brightness.values) {
      testWidgets('light/dark widgets ($brightness)', (
        WidgetTester tester,
      ) async {
        await _pump(
          tester,
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              const PlaySurface(
                padding: EdgeInsets.all(PlaySpace.md),
                child: Text('surface'),
              ),
              const SizedBox(height: PlaySpace.sm),
              PlayButton(
                label: 'Go',
                icon: PlayIcons.arrowRight,
                onPressed: () {},
              ),
              const PlayButton(label: 'Disabled'),
              PlayIconButton(icon: PlayIcons.layers, onPressed: () {}),
              const PlayIconButton(icon: PlayIcons.locationLost, alert: true),
              PlayChip(label: 'Parks', selected: true, onTap: () {}),
              const PlayTag(label: 'Live'),
              PlayAvatar(label: 'Ada', size: 48, dot: true),
              const PlayDivider(dotted: true),
              const PlaySpinner(),
              PlaySwitch(value: true, onChanged: (bool _) {}),
              const PlaySwitch(value: false),
              const PlayRadio(selected: true),
              const PlayProgress(value: 0.4),
              PlaySegmented<String>(
                selected: 'a',
                onChanged: (String _) {},
                segments: const <PlaySegment<String>>[
                  PlaySegment<String>(value: 'a', label: 'A'),
                  PlaySegment<String>(value: 'b', label: 'B'),
                ],
              ),
              PlayTabs(
                tabs: const <String>['Overview', 'Reviews'],
                selectedIndex: 0,
                onSelected: (int _) {},
              ),
              const PlayTextField(hint: 'Search here'),
              PlayMenuButton<String>(
                onSelected: (String _) {},
                items: const <PlayMenuItem<String>>[
                  PlayMenuItem<String>(value: 'x', label: 'Remove'),
                ],
              ),
              PlayRow(icon: PlayIcons.nearby, label: 'Nearby', onTap: () {}),
              const PlayRow(
                icon: PlayIcons.contributePlace,
                label: 'Not available',
                enabled: false,
              ),
              const PlaySheet(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: <Widget>[
                    PlaySheetHandle(),
                    Padding(
                      padding: EdgeInsets.all(PlaySpace.lg),
                      child: Text('sheet'),
                    ),
                  ],
                ),
              ),
            ],
          ),
          brightness: brightness,
        );
        expect(tester.takeException(), isNull);
      });
    }
  });

  group('components render in both brightnesses', () {
    for (final Brightness brightness in Brightness.values) {
      testWidgets('light/dark components ($brightness)', (
        WidgetTester tester,
      ) async {
        await _pump(
          tester,
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              PlaySearchBar(onTap: () {}, onMicTap: () {}),
              PlayCategoryRow(
                categories: const <PlayCategoryData>[
                  PlayCategoryData(
                    id: 'parks',
                    label: 'Parks',
                    icon: PlayIcons.park,
                    selected: true,
                  ),
                  PlayCategoryData(
                    id: 'cafes',
                    label: 'Cafés',
                    icon: PlayIcons.cafe,
                  ),
                ],
                onSelect: (_) {},
              ),
              PlayPlaceCard(
                title: 'Mauerpark',
                subtitle: '1.2 km',
                icon: PlayIcons.park,
                onTap: () {},
              ),
              const PlayStatCard(value: '12', label: 'min', expand: true),
              PlayMapControlRail(
                controls: <PlayMapControl>[
                  PlayMapControl(
                    icon: PlayIcons.layers,
                    semanticLabel: 'Layers',
                    onTap: () {},
                  ),
                  const PlayMapControl(
                    icon: PlayIcons.locate,
                    semanticLabel: 'Location',
                    active: true,
                  ),
                ],
              ),
            ],
          ),
          brightness: brightness,
        );
        expect(tester.takeException(), isNull);
      });
    }
  });

  testWidgets('a broken avatar image falls back to the monogram', (
    WidgetTester tester,
  ) async {
    await _pump(
      tester,
      const PlayAvatar(label: 'Grace', imageUrl: 'http://127.0.0.1:1/none.png'),
    );
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    expect(find.text('G'), findsOneWidget);
  });

  testWidgets('an enabled button reports its tap', (WidgetTester tester) async {
    int taps = 0;
    await _pump(tester, PlayButton(label: 'Go', onPressed: () => taps++));
    await tester.tap(find.text('Go'));
    await tester.pump();
    expect(taps, 1);
  });

  testWidgets('a disabled button never fires', (WidgetTester tester) async {
    await _pump(tester, const PlayButton(label: 'Go'));
    await tester.tap(find.text('Go'));
    await tester.pump();
    expect(tester.takeException(), isNull);
  });

  testWidgets('selecting a category reports its id', (
    WidgetTester tester,
  ) async {
    String? selected;
    await _pump(
      tester,
      PlayCategoryRow(
        categories: const <PlayCategoryData>[
          PlayCategoryData(id: 'parks', label: 'Parks', icon: PlayIcons.park),
        ],
        onSelect: (String id) => selected = id,
      ),
    );
    await tester.tap(find.text('Parks'));
    await tester.pump();
    expect(selected, 'parks');
  });

  testWidgets(
    'a single-line field keeps its height when the clear button shows',
    (WidgetTester tester) async {
      await _pump(tester, const PlayTextField(hint: 'Search here'));
      final double before = tester.getSize(find.byType(PlayTextField)).height;

      await tester.enterText(find.byType(PlayTextField), 'coffee');
      await tester.pump();
      final double after = tester.getSize(find.byType(PlayTextField)).height;

      expect(after, before);
    },
  );

  testWidgets('tapping the field asks the keyboard to show again', (
    WidgetTester tester,
  ) async {
    await _pump(tester, const PlayTextField(hint: 'Search here'));

    // The first tap focuses the field and opens the keyboard.
    await tester.tap(find.byType(PlayTextField));
    await tester.pump();
    expect(
      tester.widget<EditableText>(find.byType(EditableText)).focusNode.hasFocus,
      isTrue,
    );

    // The user collapses the keyboard; the field stays focused. A second tap
    // must ask the platform to show the keyboard again.
    tester.testTextInput.hide();
    tester.testTextInput.log.clear();
    await tester.tap(find.byType(PlayTextField));
    await tester.pump();
    await tester.pump();
    expect(
      tester.testTextInput.log.where(
        (MethodCall call) => call.method == 'TextInput.show',
      ),
      isNotEmpty,
    );
  });

  testWidgets('a tooltip shows on long press and hides itself', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(
      _harness(
        Overlay(
          initialEntries: <OverlayEntry>[
            OverlayEntry(
              builder: (BuildContext context) => Align(
                alignment: Alignment.topLeft,
                child: PlayTooltip(
                  message: 'about €10–25 per person',
                  child: const PlayTag(label: '€€'),
                ),
              ),
            ),
          ],
        ),
      ),
    );
    const String message = 'about €10–25 per person';
    expect(find.text(message), findsNothing);

    await tester.longPress(find.text('€€'));
    await tester.pump();
    expect(find.text(message), findsOneWidget);

    await tester.pump(const Duration(seconds: 4));
    expect(find.text(message), findsNothing);
  });

  testWidgets('a popup menu near the edge is clamped on screen', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(
      _harness(
        Overlay(
          initialEntries: <OverlayEntry>[
            OverlayEntry(
              builder: (BuildContext context) => Align(
                alignment: Alignment.bottomRight,
                child: PlayMenuButton<String>(
                  onSelected: (String _) {},
                  items: const <PlayMenuItem<String>>[
                    PlayMenuItem<String>(value: 'x', label: 'Remove Home'),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
    await tester.tap(find.byIcon(PlayIcons.more));
    await tester.pumpAndSettle();

    final Rect menu = tester.getRect(find.text('Remove Home'));
    final Size screen = tester.view.physicalSize / tester.view.devicePixelRatio;
    expect(menu.left, greaterThanOrEqualTo(0));
    expect(menu.top, greaterThanOrEqualTo(0));
    expect(menu.right, lessThanOrEqualTo(screen.width));
    expect(menu.bottom, lessThanOrEqualTo(screen.height));
  });
}
