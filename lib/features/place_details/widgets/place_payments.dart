import 'package:flutter/widgets.dart';
import 'package:phosphor_icons/phosphor_icons.dart';

import '../../../core/theme/app_spacing.dart';
import '../../../core/utils/osm_payments.dart';
import '../../../l10n/l10n.dart';
import '../../common/entity_labels.dart';
import '../../design/play.dart';
import 'osm_payment_icons.dart';

/// A label describing an accepted payment method, including OSM's qualifiers
/// (`only`, or an `opening_hours` interval).
String osmPaymentTooltip(OsmPaymentMethod method, {AppLocalizations? l10n}) {
  final AppLocalizations strings =
      l10n ?? lookupAppLocalizations(const Locale('en'));
  final String label = paymentMethodLabel(strings, method);
  final String value = method.value.toLowerCase();
  if (value == 'yes' || value.isEmpty) {
    return label;
  }
  if (value == 'only') {
    return strings.paymentOnly(label);
  }
  return '$label · ${method.value}';
}

/// The Overview "Payment" section: accepted `payment:*` methods as icons, or a
/// note when OpenStreetMap has no accepted methods listed.
class OsmPaymentMethods extends StatelessWidget {
  const OsmPaymentMethods({
    super.key,
    required this.methods,
    required this.tags,
  });

  final List<OsmPaymentMethod> methods;
  final Map<String, String> tags;

  /// The `payment:*` card tags this section reports on.
  static const List<String> _cardMethodKeys = <String>[
    'payment:cards',
    'payment:credit_cards',
    'payment:debit_cards',
  ];

  /// Whether there is anything to show. Context-free (the place sheet reads it
  /// to decide whether to render the whole section), so it tests the tags
  /// rather than the localised labels.
  bool get hasContent =>
      methods.isNotEmpty ||
      _cardMethodKeys.any(
        (String key) =>
            tags.containsKey(key) && !OsmPaymentCatalog.isAccepted(tags[key]),
      );

  List<String> _notAcceptedCards(AppLocalizations l10n) {
    final Map<String, String> labels = <String, String>{
      'payment:cards': l10n.paymentCards,
      'payment:credit_cards': l10n.paymentCreditCards,
      'payment:debit_cards': l10n.paymentDebitCards,
    };
    return _cardMethodKeys
        .where(
          (String key) =>
              tags.containsKey(key) && !OsmPaymentCatalog.isAccepted(tags[key]),
        )
        .map((String key) => labels[key]!)
        .toList(growable: false);
  }

  @override
  Widget build(BuildContext context) {
    final List<String> notAcceptedCards = _notAcceptedCards(context.l10n);
    if (!hasContent) {
      return const SizedBox.shrink();
    }
    final PlayColors colors = PlayColors.of(context);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: AppSpacing.sm),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Row(
            children: <Widget>[
              Icon(
                PhosphorIconsRegular.money,
                size: 20,
                color: colors.inkMuted,
              ),
              const SizedBox(width: AppSpacing.md),
              Expanded(
                child: Text(
                  context.l10n.paymentSection,
                  style: PlayType.body.copyWith(color: colors.ink),
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.sm),
          if (methods.isNotEmpty)
            Padding(
              padding: const EdgeInsets.only(left: AppSpacing.md + 20),
              child: Wrap(
                spacing: AppSpacing.sm,
                runSpacing: AppSpacing.sm,
                children: <Widget>[
                  for (final OsmPaymentMethod method in methods)
                    _PaymentIcon(method: method),
                ],
              ),
            )
          else if (notAcceptedCards.isEmpty)
            Padding(
              padding: const EdgeInsets.only(left: AppSpacing.md + 20),
              child: Text(
                context.l10n.paymentNotListed,
                style: PlayType.body.copyWith(color: colors.inkMuted),
              ),
            ),
          if (notAcceptedCards.isNotEmpty)
            _NotAcceptedCardMethods(methods: notAcceptedCards),
        ],
      ),
    );
  }
}

class _NotAcceptedCardMethods extends StatelessWidget {
  const _NotAcceptedCardMethods({required this.methods});

  final List<String> methods;

  @override
  Widget build(BuildContext context) {
    final PlayColors colors = PlayColors.of(context);
    return Padding(
      padding: const EdgeInsets.only(
        left: AppSpacing.md + 20,
        top: AppSpacing.sm,
      ),
      child: Row(
        children: <Widget>[
          Icon(
            PhosphorIconsRegular.creditCard,
            size: 18,
            color: colors.inkMuted,
          ),
          const SizedBox(width: AppSpacing.sm),
          Expanded(
            child: Text(
              context.l10n.paymentNotAccepted(methods.join(', ')),
              style: PlayType.body.copyWith(color: colors.inkMuted),
            ),
          ),
        ],
      ),
    );
  }
}

/// A single accepted payment method: a bordered tile with its icon and a
/// semantic label naming the method.
class _PaymentIcon extends StatelessWidget {
  const _PaymentIcon({required this.method});

  final OsmPaymentMethod method;

  @override
  Widget build(BuildContext context) {
    final PlayColors colors = PlayColors.of(context);
    return Semantics(
      container: true,
      label: osmPaymentTooltip(method, l10n: context.l10n),
      child: Container(
        width: 42,
        height: 42,
        decoration: BoxDecoration(
          color: colors.surfaceSunken,
          borderRadius: BorderRadius.circular(PlayRadii.xs),
          border: Border.all(color: colors.line),
        ),
        alignment: Alignment.center,
        child: Icon(
          osmPaymentIcon(method.suffix),
          size: 22,
          color: colors.inkMuted,
        ),
      ),
    );
  }
}

/// The crypto payment badges the sheet promotes below the overall review:
/// Bitcoin Lightning (`payment:lightning`, `payment:lightning_contactless`) and
/// Chaumian ecash (`payment:cashu`, `payment:ecash`).
class OsmCryptoBadges extends StatelessWidget {
  const OsmCryptoBadges({super.key, required this.methods});

  final List<OsmPaymentMethod> methods;

  @override
  Widget build(BuildContext context) {
    if (methods.isEmpty) {
      return const SizedBox.shrink();
    }
    final PlayColors colors = PlayColors.of(context);
    return Padding(
      padding: const EdgeInsets.only(top: AppSpacing.xs),
      child: Wrap(
        spacing: AppSpacing.sm,
        runSpacing: AppSpacing.sm,
        crossAxisAlignment: WrapCrossAlignment.center,
        children: <Widget>[
          for (final OsmPaymentMethod method in methods)
            Semantics(
              container: true,
              label: osmPaymentTooltip(method, l10n: context.l10n),
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppSpacing.sm + 2,
                  vertical: AppSpacing.xs + 1,
                ),
                decoration: BoxDecoration(
                  color: colors.primarySoft,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: <Widget>[
                    Icon(
                      osmPaymentIcon(method.suffix),
                      size: 16,
                      color: colors.onPrimarySoft,
                    ),
                    const SizedBox(width: AppSpacing.xs + 2),
                    Text(
                      paymentMethodLabel(context.l10n, method),
                      style: TextStyle(
                        color: colors.onPrimarySoft,
                        fontWeight: FontWeight.w600,
                        fontSize: 12,
                      ),
                    ),
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }
}
