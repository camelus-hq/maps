import 'package:flutter/widgets.dart';

import '../../core/theme/play/play_tokens.dart';
import 'shimmer.dart';

/// One row of a results-list loading skeleton, matching a play results row: a
/// round icon slot, a title line, an optional subtitle line and the trailing
/// chevron.
///
/// Wrap several in a [Shimmer] so they animate as one piece (see the category
/// results sheet and the search screen).
class ResultRowSkeleton extends StatelessWidget {
  const ResultRowSkeleton({super.key});

  @override
  Widget build(BuildContext context) {
    return const Padding(
      padding: EdgeInsets.symmetric(
        horizontal: PlaySpace.xs,
        vertical: PlaySpace.md,
      ),
      child: Row(
        children: <Widget>[
          ShimmerBox(height: 22, circle: true),
          SizedBox(width: PlaySpace.lg),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: <Widget>[
                ShimmerBox(width: 160, height: 14),
                SizedBox(height: PlaySpace.sm),
                ShimmerBox(width: 90, height: 12),
              ],
            ),
          ),
          SizedBox(width: PlaySpace.sm),
          ShimmerBox(width: 16, height: 16, radius: PlayRadii.xs),
        ],
      ),
    );
  }
}
