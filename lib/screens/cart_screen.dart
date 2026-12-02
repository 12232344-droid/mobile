import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../models/cart_item.dart';
import '../models/order.dart';
import '../state/store_state.dart';
import '../theme/app_theme.dart';
import '../widgets/gift_card_artwork.dart';
import '../widgets/store_helpers.dart';
import 'gift_card_detail_screen.dart';

class CartScreen extends StatefulWidget {
  const CartScreen({super.key});

  @override
  State<CartScreen> createState() => _CartScreenState();
}

class _CartScreenState extends State<CartScreen> {
  final TextEditingController _promoController = TextEditingController();
  late TextEditingController _emailController;
  String _selectedPaymentMethod = 'Store Balance';
  String? _promoFeedback;
  bool _promoSuccess = false;
  bool _initializedEmail = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_initializedEmail) {
      _emailController = TextEditingController(
        text: StoreScope.of(context).defaultEmail,
      );
      _initializedEmail = true;
    }
  }

  @override
  void dispose() {
    _promoController.dispose();
    _emailController.dispose();
    super.dispose();
  }

  void _applyPromo(StoreState store, [String? presetCode]) {
    final code = presetCode ?? _promoController.text;
    if (presetCode != null) {
      _promoController.text = presetCode;
    }
    final error = store.applyPromoCode(code);
    setState(() {
      if (error == null) {
        _promoFeedback = 'Promo code ${store.appliedPromoCode} applied!';
        _promoSuccess = true;
      } else {
        _promoFeedback = error;
        _promoSuccess = false;
      }
    });
  }

  Future<void> _handleCheckout(StoreState store) async {
    final result = store.placeOrder(
      paymentMethod: _selectedPaymentMethod,
      deliveryEmail: _emailController.text,
    );

    if (!result.isSuccess) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          behavior: SnackBarBehavior.floating,
          backgroundColor: const Color(0xFFB00020),
          content: Text(
            result.errorMessage ?? 'Unable to complete checkout.',
            style: const TextStyle(color: Colors.white),
          ),
        ),
      );
      return;
    }

    final order = result.order!;
    if (!mounted) return;
    await showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (dialogContext) => _OrderConfirmedDialog(
        order: order,
        onViewOrderHistory: () {
          Navigator.of(dialogContext).pop();
          store.setActiveTab(2);
          Navigator.of(context).popUntil((route) => route.isFirst);
        },
        onContinueShopping: () {
          Navigator.of(dialogContext).pop();
          Navigator.of(context).pop();
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final store = StoreScope.of(context);
    final items = store.cartItems;
    final symbol = store.cartCurrencySymbol;

    return Scaffold(
      backgroundColor: AppTheme.darkNavy,
      appBar: AppBar(
        backgroundColor: AppTheme.topBarStart,
        foregroundColor: Colors.white,
        elevation: 0,
        title: Text(
          'Shopping Cart (${store.totalCartItems})',
          style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
        ),
        actions: [
          if (items.isNotEmpty)
            TextButton(
              onPressed: store.clearCart,
              child: const Text(
                'Clear',
                style: TextStyle(color: AppTheme.dealCoral),
              ),
            ),
        ],
      ),
      body: items.isEmpty
          ? _EmptyCartView(
              onBrowseDeals: () {
                store.setActiveTab(1);
                Navigator.of(context).popUntil((route) => route.isFirst);
              },
              onBackHome: () => Navigator.of(context).pop(),
            )
          : Column(
              children: [
                Expanded(
                  child: SingleChildScrollView(
                    physics: const BouncingScrollPhysics(),
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Cart Items List
                        ...items.map(
                          (item) => _CartItemCard(
                            item: item,
                            onIncrement: () =>
                                store.updateCartQuantity(item.key, 1),
                            onDecrement: () =>
                                store.updateCartQuantity(item.key, -1),
                            onRemove: () => store.removeFromCart(item.key),
                            onOpenDetails: () {
                              Navigator.of(context).push(
                                MaterialPageRoute(
                                  builder: (_) => GiftCardDetailScreen(
                                    initialCard: item.giftCard,
                                  ),
                                ),
                              );
                            },
                          ),
                        ),
                        const SizedBox(height: 12),

                        // Promo Code Card
                        Container(
                          padding: const EdgeInsets.all(14),
                          decoration: BoxDecoration(
                            color: AppTheme.cardDark,
                            borderRadius: BorderRadius.circular(14),
                            border: Border.all(color: AppTheme.borderSubtle),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Row(
                                children: [
                                  Icon(
                                    Icons.confirmation_number_outlined,
                                    color: AppTheme.purpleAccent,
                                    size: 18,
                                  ),
                                  SizedBox(width: 8),
                                  Text(
                                    'Promo Code',
                                    style: TextStyle(
                                      color: Colors.white,
                                      fontWeight: FontWeight.bold,
                                      fontSize: 14,
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 10),
                              Row(
                                children: [
                                  Expanded(
                                    child: TextField(
                                      controller: _promoController,
                                      style: const TextStyle(
                                        color: Colors.white,
                                        fontSize: 13,
                                      ),
                                      textCapitalization:
                                          TextCapitalization.characters,
                                      decoration: InputDecoration(
                                        hintText: 'Enter code (e.g. GAMER10)',
                                        hintStyle: const TextStyle(
                                          color: AppTheme.textMuted,
                                          fontSize: 12,
                                        ),
                                        filled: true,
                                        fillColor: AppTheme.darkNavy,
                                        contentPadding:
                                            const EdgeInsets.symmetric(
                                          horizontal: 12,
                                          vertical: 10,
                                        ),
                                        border: OutlineInputBorder(
                                          borderRadius:
                                              BorderRadius.circular(10),
                                          borderSide: const BorderSide(
                                            color: AppTheme.borderSubtle,
                                          ),
                                        ),
                                        enabledBorder: OutlineInputBorder(
                                          borderRadius:
                                              BorderRadius.circular(10),
                                          borderSide: const BorderSide(
                                            color: AppTheme.borderSubtle,
                                          ),
                                        ),
                                      ),
                                    ),
                                  ),
                                  const SizedBox(width: 8),
                                  ElevatedButton(
                                    style: ElevatedButton.styleFrom(
                                      backgroundColor: AppTheme.purpleAccent,
                                      foregroundColor: Colors.white,
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 16,
                                        vertical: 13,
                                      ),
                                      shape: RoundedRectangleBorder(
                                        borderRadius: BorderRadius.circular(10),
                                      ),
                                    ),
                                    onPressed: () => _applyPromo(store),
                                    child: const Text(
                                      'Apply',
                                      style: TextStyle(
                                        fontWeight: FontWeight.bold,
                                        fontSize: 12,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 8),
                              Wrap(
                                spacing: 8,
                                children: [
                                  _PromoChip(
                                    code: 'GAMER10',
                                    label: 'GAMER10 (10% off)',
                                    isApplied:
                                        store.appliedPromoCode == 'GAMER10',
                                    onTap: () => _applyPromo(store, 'GAMER10'),
                                  ),
                                  _PromoChip(
                                    code: 'SAVE5',
                                    label: 'SAVE5 (\$5 off \$25+)',
                                    isApplied:
                                        store.appliedPromoCode == 'SAVE5',
                                    onTap: () => _applyPromo(store, 'SAVE5'),
                                  ),
                                  if (store.appliedPromoCode != null)
                                    ActionChip(
                                      label: const Text(
                                        'Remove',
                                        style: TextStyle(
                                          color: AppTheme.dealCoral,
                                          fontSize: 11,
                                        ),
                                      ),
                                      backgroundColor: AppTheme.darkNavy,
                                      side: const BorderSide(
                                        color: AppTheme.dealCoral,
                                      ),
                                      onPressed: () {
                                        store.removePromoCode();
                                        _promoController.clear();
                                        setState(() => _promoFeedback = null);
                                      },
                                    ),
                                ],
                              ),
                              if (_promoFeedback != null) ...[
                                const SizedBox(height: 6),
                                Text(
                                  _promoFeedback!,
                                  style: TextStyle(
                                    color: _promoSuccess
                                        ? AppTheme.greenBalance
                                        : AppTheme.dealCoral,
                                    fontSize: 12,
                                  ),
                                ),
                              ],
                            ],
                          ),
                        ),
                        const SizedBox(height: 14),

                        // Delivery Email
                        Container(
                          padding: const EdgeInsets.all(14),
                          decoration: BoxDecoration(
                            color: AppTheme.cardDark,
                            borderRadius: BorderRadius.circular(14),
                            border: Border.all(color: AppTheme.borderSubtle),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Row(
                                children: [
                                  Icon(
                                    Icons.mark_email_read_outlined,
                                    color: AppTheme.greenBalance,
                                    size: 18,
                                  ),
                                  SizedBox(width: 8),
                                  Text(
                                    'Instant Digital Delivery',
                                    style: TextStyle(
                                      color: Colors.white,
                                      fontWeight: FontWeight.bold,
                                      fontSize: 14,
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 10),
                              TextField(
                                controller: _emailController,
                                keyboardType: TextInputType.emailAddress,
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 13,
                                ),
                                decoration: InputDecoration(
                                  labelText: 'Delivery Email',
                                  labelStyle: const TextStyle(
                                    color: AppTheme.textMuted,
                                    fontSize: 12,
                                  ),
                                  filled: true,
                                  fillColor: AppTheme.darkNavy,
                                  contentPadding: const EdgeInsets.symmetric(
                                    horizontal: 12,
                                    vertical: 10,
                                  ),
                                  border: OutlineInputBorder(
                                    borderRadius: BorderRadius.circular(10),
                                    borderSide: const BorderSide(
                                      color: AppTheme.borderSubtle,
                                    ),
                                  ),
                                  enabledBorder: OutlineInputBorder(
                                    borderRadius: BorderRadius.circular(10),
                                    borderSide: const BorderSide(
                                      color: AppTheme.borderSubtle,
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 14),

                        // Payment Method
                        Container(
                          padding: const EdgeInsets.all(14),
                          decoration: BoxDecoration(
                            color: AppTheme.cardDark,
                            borderRadius: BorderRadius.circular(14),
                            border: Border.all(color: AppTheme.borderSubtle),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  const Row(
                                    children: [
                                      Icon(
                                        Icons.payment,
                                        color: AppTheme.purpleAccent,
                                        size: 18,
                                      ),
                                      SizedBox(width: 8),
                                      Text(
                                        'Payment Method',
                                        style: TextStyle(
                                          color: Colors.white,
                                          fontWeight: FontWeight.bold,
                                          fontSize: 14,
                                        ),
                                      ),
                                    ],
                                  ),
                                  TextButton(
                                    onPressed: () => showTopUpSheet(context),
                                    child: const Text(
                                      '+ Top Up',
                                      style: TextStyle(
                                        color: AppTheme.greenBalance,
                                        fontWeight: FontWeight.bold,
                                        fontSize: 12,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                              _PaymentMethodTile(
                                title: 'Store Balance',
                                subtitle:
                                    'Available: \$${store.balance.toStringAsFixed(2)}',
                                icon: Icons.account_balance_wallet_outlined,
                                isSelected:
                                    _selectedPaymentMethod == 'Store Balance',
                                onTap: () => setState(
                                  () =>
                                      _selectedPaymentMethod = 'Store Balance',
                                ),
                              ),
                              _PaymentMethodTile(
                                title: 'Visa •••• 4242',
                                subtitle: 'Instant card checkout',
                                icon: Icons.credit_card,
                                isSelected:
                                    _selectedPaymentMethod == 'Visa •••• 4242',
                                onTap: () => setState(
                                  () =>
                                      _selectedPaymentMethod = 'Visa •••• 4242',
                                ),
                              ),
                              _PaymentMethodTile(
                                title: 'Digital Wallet Pay',
                                subtitle: 'Express one-tap payment',
                                icon: Icons.smartphone,
                                isSelected: _selectedPaymentMethod ==
                                    'Digital Wallet Pay',
                                onTap: () => setState(
                                  () => _selectedPaymentMethod =
                                      'Digital Wallet Pay',
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 14),

                        // Price Summary
                        Container(
                          padding: const EdgeInsets.all(14),
                          decoration: BoxDecoration(
                            color: AppTheme.cardDark,
                            borderRadius: BorderRadius.circular(14),
                            border: Border.all(color: AppTheme.borderSubtle),
                          ),
                          child: Column(
                            children: [
                              _SummaryRow(
                                label: 'Subtotal (${store.totalCartItems} items)',
                                value:
                                    '$symbol${store.cartOriginalSubtotal.toStringAsFixed(2)}',
                              ),
                              if (store.totalSavings > 0) ...[
                                const SizedBox(height: 8),
                                _SummaryRow(
                                  label: 'Deals & Promo Savings',
                                  value:
                                      '-$symbol${store.totalSavings.toStringAsFixed(2)}',
                                  valueColor: AppTheme.greenBalance,
                                ),
                              ],
                              const SizedBox(height: 8),
                              const _SummaryRow(
                                label: 'Digital Delivery',
                                value: 'FREE',
                                valueColor: AppTheme.greenBalance,
                              ),
                              const Divider(
                                  color: AppTheme.borderSubtle, height: 20),
                              _SummaryRow(
                                label: 'Total',
                                value:
                                    '$symbol${store.cartTotal.toStringAsFixed(2)}',
                                isTotal: true,
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 20),
                      ],
                    ),
                  ),
                ),

                // Sticky Checkout Button Footer
                Container(
                  padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
                  decoration: const BoxDecoration(
                    color: AppTheme.navBarBg,
                    border: Border(
                      top: BorderSide(color: AppTheme.borderSubtle),
                    ),
                  ),
                  child: SafeArea(
                    top: false,
                    child: SizedBox(
                      width: double.infinity,
                      child: ElevatedButton.icon(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppTheme.purpleAccent,
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(vertical: 15),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(14),
                          ),
                        ),
                        onPressed: () => _handleCheckout(store),
                        icon: const Icon(Icons.lock_outline, size: 18),
                        label: Text(
                          'Checkout • $symbol${store.cartTotal.toStringAsFixed(2)}',
                          style: const TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
    );
  }
}

class _CartItemCard extends StatelessWidget {
  final CartItem item;
  final VoidCallback onIncrement;
  final VoidCallback onDecrement;
  final VoidCallback onRemove;
  final VoidCallback onOpenDetails;

  const _CartItemCard({
    required this.item,
    required this.onIncrement,
    required this.onDecrement,
    required this.onRemove,
    required this.onOpenDetails,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppTheme.cardDark,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppTheme.borderSubtle),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          GestureDetector(
            onTap: onOpenDetails,
            child: GiftCardArtwork(
              card: item.giftCard,
              width: 78,
              height: 58,
              borderRadius: BorderRadius.circular(10),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: GestureDetector(
                        onTap: onOpenDetails,
                        child: Text(
                          item.giftCard.title,
                          style: const TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.bold,
                            fontSize: 13,
                          ),
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ),
                    IconButton(
                      constraints: const BoxConstraints(),
                      padding: EdgeInsets.zero,
                      icon: const Icon(
                        Icons.delete_outline,
                        color: AppTheme.textMuted,
                        size: 18,
                      ),
                      onPressed: onRemove,
                    ),
                  ],
                ),
                const SizedBox(height: 4),
                Text(
                  '${item.region} • ${item.currency}',
                  style: const TextStyle(
                    color: AppTheme.textMuted,
                    fontSize: 11,
                  ),
                ),
                const SizedBox(height: 8),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Row(
                      children: [
                        Text(
                          '${item.currencySymbol}${item.lineTotal.toStringAsFixed(2)}',
                          style: const TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.bold,
                            fontSize: 15,
                          ),
                        ),
                        if (item.giftCard.hasDiscount) ...[
                          const SizedBox(width: 6),
                          Text(
                            '${item.currencySymbol}${item.lineOriginalTotal.toStringAsFixed(2)}',
                            style: const TextStyle(
                              color: AppTheme.textMuted,
                              fontSize: 11,
                              decoration: TextDecoration.lineThrough,
                            ),
                          ),
                        ],
                      ],
                    ),
                    Container(
                      decoration: BoxDecoration(
                        color: AppTheme.darkNavy,
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(color: AppTheme.borderSubtle),
                      ),
                      child: Row(
                        children: [
                          InkWell(
                            onTap: onDecrement,
                            child: const Padding(
                              padding: EdgeInsets.symmetric(
                                horizontal: 8,
                                vertical: 4,
                              ),
                              child: Icon(
                                Icons.remove,
                                color: Colors.white,
                                size: 15,
                              ),
                            ),
                          ),
                          Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 6),
                            child: Text(
                              '${item.quantity}',
                              style: const TextStyle(
                                color: Colors.white,
                                fontWeight: FontWeight.bold,
                                fontSize: 12,
                              ),
                            ),
                          ),
                          InkWell(
                            onTap: onIncrement,
                            child: const Padding(
                              padding: EdgeInsets.symmetric(
                                horizontal: 8,
                                vertical: 4,
                              ),
                              child: Icon(
                                Icons.add,
                                color: Colors.white,
                                size: 15,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _PromoChip extends StatelessWidget {
  final String code;
  final String label;
  final bool isApplied;
  final VoidCallback onTap;

  const _PromoChip({
    required this.code,
    required this.label,
    required this.isApplied,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return ActionChip(
      label: Text(
        label,
        style: TextStyle(
          color: isApplied ? Colors.white : AppTheme.textSecondary,
          fontSize: 11,
          fontWeight: FontWeight.w600,
        ),
      ),
      backgroundColor: isApplied ? AppTheme.purpleAccent : AppTheme.darkNavy,
      side: BorderSide(
        color: isApplied ? AppTheme.purpleAccent : AppTheme.borderSubtle,
      ),
      onPressed: onTap,
    );
  }
}

class _PaymentMethodTile extends StatelessWidget {
  final String title;
  final String subtitle;
  final IconData icon;
  final bool isSelected;
  final VoidCallback onTap;

  const _PaymentMethodTile({
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      borderRadius: BorderRadius.circular(10),
      onTap: onTap,
      child: Container(
        margin: const EdgeInsets.only(top: 8),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
        decoration: BoxDecoration(
          color: AppTheme.darkNavy,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(
            color: isSelected ? AppTheme.purpleAccent : AppTheme.borderSubtle,
          ),
        ),
        child: Row(
          children: [
            Icon(
              icon,
              color: isSelected ? AppTheme.purpleAccent : AppTheme.textMuted,
              size: 20,
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: const TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.w600,
                      fontSize: 13,
                    ),
                  ),
                  Text(
                    subtitle,
                    style: const TextStyle(
                      color: AppTheme.textMuted,
                      fontSize: 11,
                    ),
                  ),
                ],
              ),
            ),
            Icon(
              isSelected
                  ? Icons.radio_button_checked
                  : Icons.radio_button_unchecked,
              color: isSelected ? AppTheme.purpleAccent : AppTheme.textMuted,
              size: 20,
            ),
          ],
        ),
      ),
    );
  }
}

class _SummaryRow extends StatelessWidget {
  final String label;
  final String value;
  final Color? valueColor;
  final bool isTotal;

  const _SummaryRow({
    required this.label,
    required this.value,
    this.valueColor,
    this.isTotal = false,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: TextStyle(
            color: isTotal ? Colors.white : AppTheme.textSecondary,
            fontSize: isTotal ? 15 : 13,
            fontWeight: isTotal ? FontWeight.bold : FontWeight.normal,
          ),
        ),
        Text(
          value,
          style: TextStyle(
            color: valueColor ?? Colors.white,
            fontSize: isTotal ? 18 : 13,
            fontWeight: FontWeight.bold,
          ),
        ),
      ],
    );
  }
}

class _EmptyCartView extends StatelessWidget {
  final VoidCallback onBrowseDeals;
  final VoidCallback onBackHome;

  const _EmptyCartView({
    required this.onBrowseDeals,
    required this.onBackHome,
  });

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(28),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 78,
              height: 78,
              decoration: BoxDecoration(
                color: AppTheme.cardDark,
                shape: BoxShape.circle,
                border: Border.all(color: AppTheme.borderSubtle),
              ),
              child: const Icon(
                Icons.shopping_cart_outlined,
                color: AppTheme.purpleAccent,
                size: 36,
              ),
            ),
            const SizedBox(height: 16),
            const Text(
              'Your cart is empty',
              style: TextStyle(
                color: Colors.white,
                fontSize: 19,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 8),
            const Text(
              'Add PlayStation, Xbox, Steam, or Nintendo gift cards to check out with instant digital delivery.',
              textAlign: TextAlign.center,
              style: TextStyle(
                color: AppTheme.textSecondary,
                fontSize: 13,
                height: 1.4,
              ),
            ),
            const SizedBox(height: 20),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                OutlinedButton(
                  style: OutlinedButton.styleFrom(
                    foregroundColor: Colors.white,
                    side: const BorderSide(color: AppTheme.borderSubtle),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 18,
                      vertical: 12,
                    ),
                  ),
                  onPressed: onBackHome,
                  child: const Text('Back to Store'),
                ),
                const SizedBox(width: 10),
                ElevatedButton.icon(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppTheme.purpleAccent,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 18,
                      vertical: 12,
                    ),
                  ),
                  onPressed: onBrowseDeals,
                  icon: const Icon(Icons.local_offer, size: 16),
                  label: const Text('Explore Deals'),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _OrderConfirmedDialog extends StatelessWidget {
  final StoreOrder order;
  final VoidCallback onViewOrderHistory;
  final VoidCallback onContinueShopping;

  const _OrderConfirmedDialog({
    required this.order,
    required this.onViewOrderHistory,
    required this.onContinueShopping,
  });

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      backgroundColor: AppTheme.cardDark,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(18),
        side: const BorderSide(color: AppTheme.purpleAccent),
      ),
      title: const Row(
        children: [
          Icon(Icons.check_circle, color: AppTheme.greenBalance, size: 24),
          SizedBox(width: 8),
          Expanded(
            child: Text(
              'Order Confirmed!',
              style: TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.bold,
                fontSize: 18,
              ),
            ),
          ),
        ],
      ),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Order ${order.id} • Paid via ${order.paymentMethod}',
              style: const TextStyle(
                color: AppTheme.textSecondary,
                fontSize: 12,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              'Delivered to ${order.deliveryEmail}',
              style: const TextStyle(
                color: AppTheme.greenBalance,
                fontSize: 12,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 14),
            const Text(
              'Your Delivered Gift Card Codes:',
              style: TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.bold,
                fontSize: 13,
              ),
            ),
            const SizedBox(height: 8),
            ...order.deliveredCodes.map(
              (delivered) => Container(
                margin: const EdgeInsets.only(bottom: 8),
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: AppTheme.darkNavy,
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(color: AppTheme.borderSubtle),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      delivered.cardTitle,
                      style: const TextStyle(
                        color: AppTheme.textSecondary,
                        fontSize: 11,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Row(
                      children: [
                        Expanded(
                          child: SelectableText(
                            delivered.code,
                            style: const TextStyle(
                              color: Colors.white,
                              fontFamily: 'monospace',
                              fontWeight: FontWeight.bold,
                              fontSize: 13,
                            ),
                          ),
                        ),
                        IconButton(
                          constraints: const BoxConstraints(),
                          padding: EdgeInsets.zero,
                          icon: const Icon(
                            Icons.copy,
                            color: AppTheme.purpleAccent,
                            size: 16,
                          ),
                          onPressed: () {
                            Clipboard.setData(
                                ClipboardData(text: delivered.code));
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(
                                behavior: SnackBarBehavior.floating,
                                content: Text('Code copied to clipboard'),
                                duration: Duration(seconds: 1),
                              ),
                            );
                          },
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: onContinueShopping,
          child: const Text(
            'Done',
            style: TextStyle(color: AppTheme.textSecondary),
          ),
        ),
        ElevatedButton(
          style: ElevatedButton.styleFrom(
            backgroundColor: AppTheme.purpleAccent,
            foregroundColor: Colors.white,
          ),
          onPressed: onViewOrderHistory,
          child: const Text('View Order History'),
        ),
      ],
    );
  }
}
