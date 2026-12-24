import 'package:flutter/material.dart';

import '../../../../core/localization/app_localizations.dart';
import '../../../../core/payments/insta_pay_destination.dart';
import '../../../orders/presentation/tracking_surface.dart';

class CheckoutPaymentSection extends StatelessWidget {
  const CheckoutPaymentSection({
    required this.destination,
    required this.selected,
    required this.onSelected,
    super.key,
  });

  final InstaPayDestination? destination, selected;
  final ValueChanged<InstaPayDestination?>? onSelected;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final copy = l10n.orders;
    final scheme = Theme.of(context).colorScheme;
    final payee = destination;

    // The chosen method is filled solid and ticked, so it reads at a glance.
    Widget option({
      required Key key,
      required IconData icon,
      required String title,
      required String subtitle,
      required bool active,
      required VoidCallback? onTap,
      Key? iconKey,
    }) =>
        Padding(
          padding: const EdgeInsets.only(top: 10),
          child: ListTile(
            key: key,
            enabled: onTap != null,
            selected: active,
            selectedColor: scheme.onPrimary,
            selectedTileColor: scheme.primary,
            contentPadding:
                const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(14),
              side: BorderSide(
                color: active ? scheme.primary : scheme.outlineVariant,
                width: active ? 2 : 1,
              ),
            ),
            leading: Icon(icon, key: iconKey, size: 28),
            title: Text(title,
                style: const TextStyle(fontWeight: FontWeight.w700)),
            subtitle: Text(subtitle),
            trailing: Icon(
                active ? Icons.check_circle : Icons.circle_outlined,
                size: 28),
            onTap: onTap,
          ),
        );

    final chosen = selected == null
        ? copy.cash
        : selected == payee
            ? copy.instaPay
            : null;

    return TrackingSurface(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(l10n.cart.payment,
              style: Theme.of(context).textTheme.titleMedium),
          option(
            key: const Key('checkout_payment_cash'),
            icon: Icons.payments_outlined,
            title: copy.cash,
            subtitle: copy.cashHint,
            active: selected == null,
            onTap: onSelected == null ? null : () => onSelected!(null),
          ),
          option(
            key: const Key('checkout_payment_instapay'),
            iconKey: const Key('checkout_instapay_mark'),
            icon: Icons.account_balance_wallet_outlined,
            title: copy.instaPay,
            subtitle:
                payee == null ? copy.instaPayNotOffered : copy.instaPayHint,
            active: payee != null && selected == payee,
            onTap: payee == null || onSelected == null
                ? null
                : () => onSelected!(payee),
          ),
          if (chosen != null)
            Padding(
              padding: const EdgeInsets.only(top: 10),
              child: Text(
                copy.chosenPayment(chosen),
                key: const Key('checkout_payment_chosen'),
                textAlign: TextAlign.center,
                style: Theme.of(context)
                    .textTheme
                    .titleSmall
                    ?.copyWith(fontWeight: FontWeight.w700),
              ),
            ),
          if (selected != null && selected != payee)
            Padding(
              padding: const EdgeInsets.only(top: 8),
              child: Text(copy.instaPayUnavailable),
            ),
        ],
      ),
    );
  }
}
