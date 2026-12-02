import 'package:flutter/material.dart';
import '../models/gift_card.dart';
import '../models/order.dart';
import '../screens/cart_screen.dart';
import '../state/store_state.dart';
import '../theme/app_theme.dart';

void showAddedToCartSnackBar(BuildContext context, GiftCard card, {int qty = 1}) {
  final messenger = ScaffoldMessenger.of(context);
  messenger.hideCurrentSnackBar();
  messenger.showSnackBar(
    SnackBar(
      behavior: SnackBarBehavior.floating,
      backgroundColor: AppTheme.cardDark,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: const BorderSide(color: AppTheme.purpleAccent),
      ),
      content: Row(
        children: [
          const Icon(Icons.check_circle, color: AppTheme.greenBalance, size: 18),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              'Added ${qty > 1 ? '${qty}x ' : ''}${card.title} to cart',
              style: const TextStyle(color: Colors.white, fontSize: 12),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ],
      ),
      action: SnackBarAction(
        label: 'View Cart',
        textColor: AppTheme.purpleAccent,
        onPressed: () {
          Navigator.of(context).push(
            MaterialPageRoute(builder: (_) => const CartScreen()),
          );
        },
      ),
      duration: const Duration(seconds: 2),
    ),
  );
}

Future<void> showTopUpSheet(BuildContext context) {
  final store = StoreScope.of(context);
  const amounts = [10.0, 25.0, 50.0, 100.0];

  return showModalBottomSheet<void>(
    context: context,
    backgroundColor: AppTheme.cardDark,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
    ),
    builder: (sheetContext) {
      return Padding(
        padding: const EdgeInsets.fromLTRB(20, 16, 20, 28),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(
              child: Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: AppTheme.textMuted.withValues(alpha: 0.4),
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),
            const SizedBox(height: 16),
            const Text(
              'Top Up Store Balance',
              style: TextStyle(
                color: Colors.white,
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              'Current Balance: \$${store.balance.toStringAsFixed(2)}',
              style: const TextStyle(
                color: AppTheme.greenBalance,
                fontWeight: FontWeight.w600,
                fontSize: 13,
              ),
            ),
            const SizedBox(height: 16),
            Row(
              children: amounts.map((amount) {
                return Expanded(
                  child: Padding(
                    padding: EdgeInsets.only(
                      right: amount == amounts.last ? 0 : 8,
                    ),
                    child: InkWell(
                      borderRadius: BorderRadius.circular(12),
                      onTap: () {
                        store.topUpBalance(amount);
                        Navigator.of(sheetContext).pop();
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            behavior: SnackBarBehavior.floating,
                            backgroundColor: AppTheme.cardDark,
                            content: Text(
                              'Added \$${amount.toStringAsFixed(2)} to Store Balance',
                              style: const TextStyle(color: Colors.white),
                            ),
                          ),
                        );
                      },
                      child: Container(
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        decoration: BoxDecoration(
                          color: AppTheme.darkNavy,
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(color: AppTheme.greenBalance),
                        ),
                        child: Center(
                          child: Text(
                            '+\$${amount.toInt()}',
                            style: const TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.bold,
                              fontSize: 14,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                );
              }).toList(),
            ),
          ],
        ),
      );
    },
  );
}

class StatusPill extends StatelessWidget {
  final String label;
  final Color color;
  final IconData? icon;

  const StatusPill({
    super.key,
    required this.label,
    required this.color,
    this.icon,
  });

  factory StatusPill.payment(PaymentStatus status) {
    switch (status) {
      case PaymentStatus.paid:
        return const StatusPill(
          label: 'Paid',
          color: AppTheme.statusPaid,
          icon: Icons.check_circle_outline,
        );
      case PaymentStatus.pending:
        return const StatusPill(
          label: 'Pending',
          color: AppTheme.statusPending,
          icon: Icons.schedule,
        );
      case PaymentStatus.refunded:
        return const StatusPill(
          label: 'Refunded',
          color: AppTheme.statusRefunded,
          icon: Icons.replay,
        );
    }
  }

  factory StatusPill.delivery(DeliveryStatus status) {
    switch (status) {
      case DeliveryStatus.delivered:
        return const StatusPill(
          label: 'Delivered',
          color: AppTheme.purpleAccent,
          icon: Icons.mark_email_read_outlined,
        );
      case DeliveryStatus.processing:
        return const StatusPill(
          label: 'Processing',
          color: AppTheme.statusPending,
          icon: Icons.hourglass_top,
        );
      case DeliveryStatus.voided:
        return const StatusPill(
          label: 'Voided',
          color: AppTheme.statusRefunded,
          icon: Icons.block,
        );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.16),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: color.withValues(alpha: 0.55)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (icon != null) ...[
            Icon(icon, size: 12, color: color),
            const SizedBox(width: 4),
          ],
          Text(
            label,
            style: TextStyle(
              color: color,
              fontSize: 11,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}

String formatOrderDate(DateTime date) {
  const months = [
    'Jan',
    'Feb',
    'Mar',
    'Apr',
    'May',
    'Jun',
    'Jul',
    'Aug',
    'Sep',
    'Oct',
    'Nov',
    'Dec',
  ];
  final month = months[date.month - 1];
  final hour = date.hour.toString().padLeft(2, '0');
  final minute = date.minute.toString().padLeft(2, '0');
  return '$month ${date.day}, ${date.year} • $hour:$minute';
}
