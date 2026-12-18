import 'package:flutter/widgets.dart';

/// Render [text] with the parts that match [query] emphasised.
///
/// The query is split into whitespace-separated tokens; every case-insensitive
/// occurrence of a token is drawn in [highlightStyle], the rest in [style]. Used
/// for search results so the text the user typed stands out. A query that
/// matches nothing (or is empty) falls back to a plain [Text], so rows are
/// byte-for-byte unchanged when there is nothing to highlight.
class HighlightedText extends StatelessWidget {
  const HighlightedText({
    super.key,
    required this.text,
    required this.query,
    required this.style,
    required this.highlightStyle,
    this.maxLines = 1,
    this.overflow = TextOverflow.ellipsis,
  });

  final String text;
  final String query;

  /// The style for the non-matching runs (and the base style overall).
  final TextStyle style;

  /// The style for the matched runs — usually [style] with a heavier weight.
  final TextStyle highlightStyle;

  final int maxLines;
  final TextOverflow overflow;

  @override
  Widget build(BuildContext context) {
    final List<InlineSpan> spans = highlightSpans(text, query, highlightStyle);
    // A whole-text match is a single span too, so detect "matched" by style,
    // not by span count.
    final bool matched = spans.any((InlineSpan span) => span.style != null);
    if (!matched) {
      return Text(text, maxLines: maxLines, overflow: overflow, style: style);
    }
    return Text.rich(
      TextSpan(style: style, children: spans),
      maxLines: maxLines,
      overflow: overflow,
    );
  }
}

/// Splits [text] into spans, emphasising each case-insensitive occurrence of any
/// whitespace-separated token of [query] with [highlight].
///
/// Returns a single unstyled span when nothing matches, so callers can detect
/// "no highlight" without re-parsing the query.
List<InlineSpan> highlightSpans(
  String text,
  String query,
  TextStyle highlight,
) {
  final List<String> tokens = <String>[
    for (final String token in query.split(RegExp(r'\s+')))
      if (token.isNotEmpty) token.toLowerCase(),
  ];
  if (tokens.isEmpty || text.isEmpty) {
    return <InlineSpan>[TextSpan(text: text)];
  }

  // Every occurrence of every token, as [start, end) index pairs.
  final List<(int, int)> hits = <(int, int)>[];
  final String lower = text.toLowerCase();
  for (final String token in tokens) {
    int from = 0;
    while (true) {
      final int index = lower.indexOf(token, from);
      if (index < 0) {
        break;
      }
      hits.add((index, index + token.length));
      from = index + token.length;
    }
  }
  if (hits.isEmpty) {
    return <InlineSpan>[TextSpan(text: text)];
  }
  hits.sort(((int, int) a, (int, int) b) => a.$1.compareTo(b.$1));

  // Merge overlaps so adjacent/duplicate matches never produce split spans.
  final List<(int, int)> ranges = <(int, int)>[];
  for (final (int, int) hit in hits) {
    if (ranges.isNotEmpty && hit.$1 <= ranges.last.$2) {
      final (int, int) last = ranges.removeLast();
      ranges.add((last.$1, hit.$2 > last.$2 ? hit.$2 : last.$2));
    } else {
      ranges.add(hit);
    }
  }

  final List<InlineSpan> spans = <InlineSpan>[];
  int cursor = 0;
  for (final (int, int) range in ranges) {
    if (range.$1 > cursor) {
      spans.add(TextSpan(text: text.substring(cursor, range.$1)));
    }
    spans.add(
      TextSpan(text: text.substring(range.$1, range.$2), style: highlight),
    );
    cursor = range.$2;
  }
  if (cursor < text.length) {
    spans.add(TextSpan(text: text.substring(cursor)));
  }
  return spans;
}
