import 'package:flutter_test/flutter_test.dart';
import 'package:openmaps/features/assistant/widgets/assistant_edge_glow.dart';
import 'package:openmaps/state/assistant.dart';

/// The "each state pulsates differently" contract: every assistant phase maps to
/// a distinct edge treatment.
void main() {
  test('every phase has a style, and the active ones differ', () {
    final Set<String> signatures = <String>{};
    for (final AssistantPhase phase in AssistantPhase.values) {
      final AssistantEdgeStyle style = AssistantEdgeStyle.forPhase(phase);
      signatures.add(
        '${style.tone}|${style.period.inMilliseconds}|${style.sweep}|'
        '${style.minAlpha}|${style.maxAlpha}',
      );
    }
    // No two phases look the same.
    expect(signatures.length, AssistantPhase.values.length);
  });

  test('thinking sweeps while listening and speaking breathe in place', () {
    expect(AssistantEdgeStyle.forPhase(AssistantPhase.thinking).sweep, isTrue);
    expect(
      AssistantEdgeStyle.forPhase(AssistantPhase.listening).sweep,
      isFalse,
    );
    expect(AssistantEdgeStyle.forPhase(AssistantPhase.speaking).sweep, isFalse);
  });

  test(
    'a breathing style is at its floor at the start and its peak mid-cycle',
    () {
      final AssistantEdgeStyle style = AssistantEdgeStyle.forPhase(
        AssistantPhase.listening,
      );
      expect(style.alphaAt(0), closeTo(style.minAlpha, 1e-9));
      expect(style.alphaAt(0.5), closeTo(style.maxAlpha, 1e-9));
      expect(style.alphaAt(1), closeTo(style.minAlpha, 1e-9));
    },
  );

  test('the error style is steady and fully opaque', () {
    final AssistantEdgeStyle style = AssistantEdgeStyle.forPhase(
      AssistantPhase.error,
    );
    expect(style.alphaAt(0), style.alphaAt(0.5));
    expect(style.alphaAt(0), style.maxAlpha);
  });

  test('a closed phase paints nothing', () {
    final AssistantEdgeStyle style = AssistantEdgeStyle.forPhase(
      AssistantPhase.closed,
    );
    expect(style.width, 0);
    expect(style.alphaAt(0.5), 0);
  });
}
