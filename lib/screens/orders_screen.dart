import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../models/order.dart';
import '../state/store_state.dart';
import '../theme/app_theme.dart';
import '../widgets/store_helpers.dart';

class OrdersScreen extends StatefulWidget {
  const OrdersScreen({super.key});

  @override
  State<OrdersScreen> createState() => _OrdersScreenState();
}

class _OrdersScreenState extends State<OrdersScreen> {
  PaymentStatus? _statusFilter;
  final Set<String> _hiddenOrderCodes = {};

  @override
  Widget build(BuildContext context) {
    final store = StoreScope.of(context);
    final allOrders = store.orders;
    final filteredOrders = _statusFilter == null
        ? allOrders
        : allOrders.where((o) => o.paymentStatus == _statusFilter).toList();

    return SingleChildScrollView(
      physics: const BouncingScrollPhysics(),
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Order History',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  SizedBox(height: 2),
                  Text(
                    'Previous purchases, payment status & gift card codes',
                    style: TextStyle(
                      color: AppTheme.textMuted,
                      fontSize: 12,
                    ),
                  ),
                ],
              ),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 5,
                ),
                decoration: BoxDecoration(
                  color: AppTheme.cardDark,
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: AppTheme.borderSubtle),
                ),
                child: Text(
                  '${allOrders.length} orders',
                  style: const TextStyle(
                    color: AppTheme.textSecondary,
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),

          // Status filter chips
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: [
                _OrderFilterChip(
                  label: 'All (${allOrders.length})',
                  isSelected: _statusFilter == null,
                  onTap: () => setState(() => _statusFilter = null),
                ),
                const SizedBox(width: 8),
                ...PaymentStatus.values.map((status) {
                  final count =
                      allOrders.where((o) => o.paymentStatus == status).length;
                  return Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: _OrderFilterChip(
                      label: '${status.label} ($count)',
                      isSelected: _statusFilter == status,
                      onTap: () => setState(() => _statusFilter = status),
                    ),
                  );
                }),
              ],
            ),
          ),
          const SizedBox(height: 16),

          if (filteredOrders.isEmpty)
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(28),
              decoration: BoxDecoration(
                color: AppTheme.cardDark,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: AppTheme.borderSubtle),
              ),
              child: const Column(
                children: [
                  Icon(
                    Icons.receipt_long_outlined,
                    color: AppTheme.textMuted,
                    size: 40,
                  ),
                  SizedBox(height: 10),
                  Text(
                    'No matching orders',
                    style: TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                      fontSize: 15,
                    ),
                  ),
                  SizedBox(height: 4),
                  Text(
                    'Try selecting another payment status filter.',
                    style: TextStyle(
                      color: AppTheme.textMuted,
                      fontSize: 12,
                    ),
                  ),
                ],
              ),
            )
          else
            ...filteredOrders.map(
              (order) => _OrderHistoryCard(
                order: order,
                codesHidden: _hiddenOrderCodes.contains(order.id),
                onToggleCodeVisibility: () {
                  setState(() {
                    if (_hiddenOrderCodes.contains(order.id)) {
                      _hiddenOrderCodes.remove(order.id);
                    } else {
                      _hiddenOrderCodes.add(order.id);
                    }
                  });
                },
                onCompletePending: () {
                  store.completePendingOrder(order.id);
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      behavior: SnackBarBehavior.floating,
                      backgroundColor: AppTheme.cardDark,
                      content: Text(
                        'Order ${order.id} paid & gift card code delivered!',
                        style: const TextStyle(color: Colors.white),
                      ),
                    ),
                  );
                },
              ),
            ),
        ],
      ),
    );
  }
}

class _OrderFilterChip extends StatelessWidget {
  final String label;
  final bool isSelected;
  final VoidCallback onTap;

  const _OrderFilterChip({
    required this.label,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return ChoiceChip(
      label: Text(label),
      selected: isSelected,
      selectedColor: AppTheme.purpleAccent,
      backgroundColor: AppTheme.cardDark,
      labelStyle: TextStyle(
        color: isSelected ? Colors.white : AppTheme.textSecondary,
        fontSize: 12,
        fontWeight: FontWeight.w600,
      ),
      side: BorderSide(
        color: isSelected ? AppTheme.purpleAccent : AppTheme.borderSubtle,
      ),
      onSelected: (_) => onTap(),
    );
  }
}

class _OrderHistoryCard extends StatelessWidget {
  final StoreOrder order;
  final bool codesHidden;
  final VoidCallback onToggleCodeVisibility;
  final VoidCallback onCompletePending;

  const _OrderHistoryCard({
    required this.order,
    required this.codesHidden,
    required this.onToggleCodeVisibility,
    required this.onCompletePending,
  });

  String _maskCode(String code) {
    final parts = code.split('-');
    if (parts.length <= 1) return '••••-••••';
    final maskedPrefix =
        parts.sublist(0, parts.length - 1).map((p) => '•' * p.length).join('-');
    return '$maskedPrefix-${parts.last}';
  }

  @override
  Widget build(BuildContext context) {
    final symbol =
        order.items.isNotEmpty ? order.items.first.currencySymbol : '\$';

    return Container(
      margin: const EdgeInsets.only(bottom: 14),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppTheme.cardDark,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppTheme.borderSubtle),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Order ID + Date + Statuses
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      order.id,
                      style: const TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                        fontSize: 15,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      formatOrderDate(order.createdAt),
                      style: const TextStyle(
                        color: AppTheme.textMuted,
                        fontSize: 11,
                      ),
                    ),
                  ],
                ),
              ),
              Wrap(
                spacing: 6,
                children: [
                  StatusPill.payment(order.paymentStatus),
                  StatusPill.delivery(order.deliveryStatus),
                ],
              ),
            ],
          ),
          const Divider(color: AppTheme.borderSubtle, height: 22),

          // Purchased Items
          ...order.items.map(
            (item) => Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: Row(
                children: [
                  Container(
                    width: 34,
                    height: 34,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      gradient: LinearGradient(colors: item.brand.gradientColors),
                    ),
                    child: Center(
                      child: Text(
                        item.brand.shortCode,
                        style: const TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                          fontSize: 10,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          '${item.quantity}x ${item.title}',
                          style: const TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.w600,
                            fontSize: 13,
                          ),
                        ),
                        Text(
                          '${item.region} • ${item.currency}${item.discountPercent > 0 ? ' • ${item.discountPercent}% OFF' : ''}',
                          style: const TextStyle(
                            color: AppTheme.textMuted,
                            fontSize: 11,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Text(
                    '${item.currencySymbol}${item.lineTotal.toStringAsFixed(2)}',
                    style: const TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                      fontSize: 13,
                    ),
                  ),
                ],
              ),
            ),
          ),
          const Divider(color: AppTheme.borderSubtle, height: 18),

          // Payment info & total
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Text(
                  'Paid via ${order.paymentMethod} • ${order.deliveryEmail}',
                  style: const TextStyle(
                    color: AppTheme.textMuted,
                    fontSize: 11,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              const SizedBox(width: 8),
              Text(
                'Total: $symbol${order.totalPaid.toStringAsFixed(2)}',
                style: const TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                  fontSize: 14,
                ),
              ),
            ],
          ),

          if (order.discountTotal > 0) ...[
            const SizedBox(height: 4),
            Text(
              'You saved $symbol${order.discountTotal.toStringAsFixed(2)}${order.promoCode != null ? ' (Promo: ${order.promoCode})' : ''}',
              style: const TextStyle(
                color: AppTheme.greenBalance,
                fontSize: 11,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],

          const SizedBox(height: 12),

          // Delivered Gift Card Codes
          if (order.deliveredCodes.isNotEmpty) ...[
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Row(
                  children: [
                    Icon(
                      Icons.vpn_key_outlined,
                      color: AppTheme.purpleAccent,
                      size: 16,
                    ),
                    SizedBox(width: 6),
                    Text(
                      'Delivered Gift Card Codes',
                      style: TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                        fontSize: 13,
                      ),
                    ),
                  ],
                ),
                InkWell(
                  onTap: onToggleCodeVisibility,
                  child: Row(
                    children: [
                      Icon(
                        codesHidden
                            ? Icons.visibility_outlined
                            : Icons.visibility_off_outlined,
                        color: AppTheme.textSecondary,
                        size: 15,
                      ),
                      const SizedBox(width: 4),
                      Text(
                        codesHidden ? 'Show' : 'Hide',
                        style: const TextStyle(
                          color: AppTheme.textSecondary,
                          fontSize: 11,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            ...order.deliveredCodes.map(
              (delivered) => Container(
                margin: const EdgeInsets.only(bottom: 6),
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 9,
                ),
                decoration: BoxDecoration(
                  color: AppTheme.darkNavy,
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(
                    color: delivered.brand.accentColor.withValues(alpha: 0.45),
                  ),
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            '${delivered.cardTitle} • ${delivered.region}',
                            style: const TextStyle(
                              color: AppTheme.textMuted,
                              fontSize: 10,
                            ),
                          ),
                          const SizedBox(height: 3),
                          SelectableText(
                            codesHidden
                                ? _maskCode(delivered.code)
                                : delivered.code,
                            style: const TextStyle(
                              color: Colors.white,
                              fontFamily: 'monospace',
                              fontWeight: FontWeight.bold,
                              fontSize: 13,
                              letterSpacing: 0.6,
                            ),
                          ),
                        ],
                      ),
                    ),
                    IconButton(
                      tooltip: 'Copy code',
                      constraints: const BoxConstraints(),
                      padding: const EdgeInsets.all(6),
                      icon: const Icon(
                        Icons.copy_rounded,
                        color: AppTheme.purpleAccent,
                        size: 18,
                      ),
                      onPressed: () {
                        Clipboard.setData(ClipboardData(text: delivered.code));
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            behavior: SnackBarBehavior.floating,
                            backgroundColor: AppTheme.cardDark,
                            content: Text(
                              'Copied ${delivered.code}',
                              style: const TextStyle(color: Colors.white),
                            ),
                            duration: const Duration(seconds: 2),
                          ),
                        );
                      },
                    ),
                  ],
                ),
              ),
            ),
          ] else if (order.paymentStatus == PaymentStatus.pending) ...[
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: AppTheme.statusPending.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(10),
                border: Border.all(
                  color: AppTheme.statusPending.withValues(alpha: 0.4),
                ),
              ),
              child: Row(
                children: [
                  const Expanded(
                    child: Text(
                      'Payment pending confirmation. Complete payment to unlock your gift card code immediately.',
                      style: TextStyle(
                        color: AppTheme.textSecondary,
                        fontSize: 12,
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppTheme.statusPending,
                      foregroundColor: Colors.black,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 8,
                      ),
                      minimumSize: Size.zero,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                    ),
                    onPressed: onCompletePending,
                    child: const Text(
                      'Pay Now',
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 11,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }
}
