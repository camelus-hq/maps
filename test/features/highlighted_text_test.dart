import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:openmaps/features/common/highlighted_text.dart';

/// The search-result highlighter: it bolds every case-insensitive occurrence of
/// the query's words and leaves everything else alone.
void main() {
  const TextStyle highlight = TextStyle(fontWeight: FontWeight.w700);

  List<(String, TextStyle?)> runs(String text, String query) =>
      <(String, TextStyle?)>[
        for (final InlineSpan span in highlightSpans(text, query, highlight))
          ((span as TextSpan).text ?? '', span.style),
      ];

  test('an empty or unmatched query leaves the text as one plain run', () {
    expect(runs('Harbour Coffee', ''), <(String, TextStyle?)>[
      ('Harbour Coffee', null),
    ]);
    expect(runs('Harbour Coffee', 'zzz'), <(String, TextStyle?)>[
      ('Harbour Coffee', null),
    ]);
    expect(runs('', 'coffee'), <(String, TextStyle?)>[('', null)]);
  });

  test('a match is split out and emphasised, case-insensitively', () {
    expect(runs('Harbour Coffee', 'coffee'), <(String, TextStyle?)>[
      ('Harbour ', null),
      ('Coffee', highlight),
    ]);
    expect(runs('Harbour Coffee', 'COFFEE'), <(String, TextStyle?)>[
      ('Harbour ', null),
      ('Coffee', highlight),
    ]);
  });

  test('every occurrence is emphasised', () {
    expect(runs('Cafe and cafe', 'cafe'), <(String, TextStyle?)>[
      ('Cafe', highlight),
      (' and ', null),
      ('cafe', highlight),
    ]);
  });

  test('query words are matched independently', () {
    expect(runs('Harbour Coffee', 'harbour coffee'), <(String, TextStyle?)>[
      ('Harbour', highlight),
      (' ', null),
      ('Coffee', highlight),
    ]);
  });

  test('overlapping matches merge into a single emphasised run', () {
    expect(runs('abcde', 'abc cde'), <(String, TextStyle?)>[
      ('abcde', highlight),
    ]);
  });

  test('term results end in a plain tail', () {
    expect(runs('Green Market', 'green'), <(String, TextStyle?)>[
      ('Green', highlight),
      (' Market', null),
    ]);
  });

  test('a full-text match is still emphasised', () {
    expect(runs('Briefkasten', 'Briefkasten'), <(String, TextStyle?)>[
      ('Briefkasten', highlight),
    ]);
  });

  testWidgets('the widget renders a rich span only when something matches', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(
      const Directionality(
        textDirection: TextDirection.ltr,
        child: Column(
          children: <Widget>[
            HighlightedText(
              text: 'Harbour Coffee',
              query: 'coffee',
              style: TextStyle(fontSize: 15),
              highlightStyle: highlight,
            ),
            HighlightedText(
              text: 'Harbour Coffee',
              query: 'zzz',
              style: TextStyle(fontSize: 15),
              highlightStyle: highlight,
            ),
          ],
        ),
      ),
    );

    final List<Text> texts = tester
        .widgetList<Text>(find.byType(Text))
        .toList();
    expect(texts, hasLength(2));
    // Matched: a rich span whose bold run is the query.
    expect(texts.first.textSpan, isNotNull);
    expect(texts.first.textSpan!.toPlainText(), 'Harbour Coffee');
    // Unmatched: a plain Text, byte-for-byte as before.
    expect(texts.last.textSpan, isNull);
    expect(texts.last.data, 'Harbour Coffee');
  });

  testWidgets('a whole-text match renders rich (the bold must not drop out)', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(
      const Directionality(
        textDirection: TextDirection.ltr,
        child: HighlightedText(
          text: 'Briefkasten',
          query: 'briefkasten',
          style: TextStyle(fontSize: 15),
          highlightStyle: highlight,
        ),
      ),
    );

    final Text text = tester.widget<Text>(find.byType(Text));
    expect(text.textSpan, isNotNull);
    expect(text.textSpan!.toPlainText(), 'Briefkasten');
    expect(
      (text.textSpan! as TextSpan).children!.single.style?.fontWeight,
      FontWeight.w700,
    );
  });
}
