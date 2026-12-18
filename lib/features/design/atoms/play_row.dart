import 'package:flutter/widgets.dart';

import '../../../core/theme/play/play_colors.dart';
import '../../../core/theme/play/play_tokens.dart';
import '../play_icons.dart';
import '../play_previews.dart';
import 'play_pressable.dart';
import 'play_tag.dart';

/// A flat, tappable list row — the play replacement for `ListTile` in feed
/// lists, sheets and settings.
///
/// An optional leading glyph, a title with an optional subtitle, and a trailing
/// widget (a chevron is added automatically for a navigation row).
class PlayRow extends StatelessWidget {
  const PlayRow({
    super.key,
    required this.label,
    this.icon,
    this.iconCaption,
    this.leading,
    this.labelWidget,
    this.subtitle,
    this.subtitleWidget,
    this.trailing,
    this.labelTrailing,
    this.onTap,
    this.enabled = true,
    this.showChevron = true,
    this.subtitleMaxLines = 1,
  });

  final String label;
  final IconData? icon;
  final String? iconCaption;

  /// A custom leading widget (e.g. a [PlayRadio]); takes precedence over [icon].
  final Widget? leading;

  /// A rich title, used instead of [label] when the title needs per-run styling
  /// (a search result bolding the part that matched). [label] still drives the
  /// plain case.
  final Widget? labelWidget;
  final String? subtitle;

  /// A rich subtitle, used instead of [subtitle].
  final Widget? subtitleWidget;
  final Widget? trailing;

  /// A small widget shown just after the [label] (e.g. a tooltip "?" affordance).
  final Widget? labelTrailing;
  final VoidCallback? onTap;
  final bool enabled;

  /// Shows a trailing chevron when there is no explicit [trailing] and the row
  /// is tappable.
  final bool showChevron;

  /// How many lines the [subtitle] may wrap to before it is ellipsised. Rows
  /// that carry a status message (not just a hint) can raise this.
  final int subtitleMaxLines;

  @override
  Widget build(BuildContext context) {
    final PlayColors colors = PlayColors.of(context);
    final String? sub = subtitle;
    final String? iconCap = iconCaption;
    final Widget? trailingWidget = trailing;
    final Widget? leadingWidget = leading;
    final Widget? labelTrailingWidget = labelTrailing;
    final Widget title =
        labelWidget ??
        Text(
          label,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: PlayType.bodyStrong.copyWith(color: colors.ink),
        );
    final bool tappable = enabled && onTap != null;
    final Widget? end =
        trailingWidget ??
        (tappable && showChevron
            ? Icon(PlayIcons.next, size: 18, color: colors.inkFaint)
            : null);

    return Opacity(
      opacity: enabled ? 1 : 0.5,
      child: PlayPressable(
        enabled: tappable,
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: PlaySpace.xs,
            vertical: PlaySpace.md,
          ),
          child: Row(
            children: <Widget>[
              if (leadingWidget != null) ...<Widget>[
                leadingWidget,
                const SizedBox(width: PlaySpace.lg),
              ] else if (icon != null) ...<Widget>[
                Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: <Widget>[
                    Icon(
                      icon,
                      size: 22,
                      color: tappable ? colors.ink : colors.inkMuted,
                    ),
                    if (iconCap != null) ...<Widget>[
                      const SizedBox(height: 2),
                      Text(
                        iconCap,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: PlayType.caption.copyWith(
                          color: colors.inkMuted,
                        ),
                      ),
                    ],
                  ],
                ),
                const SizedBox(width: PlaySpace.lg),
              ],
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: <Widget>[
                    // Without a trailing widget the label stays a bare Text so
                    // existing layouts (and goldens) are byte-for-byte unchanged;
                    // a tooltip affordance wraps it in a Row.
                    if (labelTrailingWidget == null)
                      title
                    else
                      Row(
                        children: <Widget>[
                          Flexible(child: title),
                          const SizedBox(width: 4),
                          labelTrailingWidget,
                        ],
                      ),
                    if (sub != null || subtitleWidget != null) ...<Widget>[
                      const SizedBox(height: 2),
                      subtitleWidget ??
                          Text(
                            sub ?? '',
                            maxLines: subtitleMaxLines,
                            overflow: TextOverflow.ellipsis,
                            style: PlayType.caption.copyWith(
                              color: colors.inkMuted,
                            ),
                          ),
                    ],
                  ],
                ),
              ),
              if (end != null) ...<Widget>[
                const SizedBox(width: PlaySpace.sm),
                end,
              ],
            ],
          ),
        ),
      ),
    );
  }
}

@PlayPreview(name: 'PlayRow', size: Size(420, 300))
Widget playRowPreview() {
  return PlayPreviewFrame(
    child: Column(
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        const PlayRow(icon: PlayIcons.nearby, label: 'Nearby'),
        PlayRow(
          icon: PlayIcons.friends,
          label: 'Friends',
          subtitle: '3 sharing live',
          onTap: () {},
        ),
        const PlayRow(
          icon: PlayIcons.saved,
          label: 'Saved',
          trailing: PlayTag(label: '12'),
        ),
        const PlayRow(
          icon: PlayIcons.contributePlace,
          label: 'Contributions are not available yet',
          subtitle: 'Place suggestions and edits come later',
          enabled: false,
        ),
      ],
    ),
  );
}
