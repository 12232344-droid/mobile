import 'dart:math';
import 'package:flutter/material.dart';
import '../data/gift_card_catalog.dart';
import '../models/cart_item.dart';
import '../models/gift_card.dart';
import '../models/order.dart';

class CheckoutResult {
  final StoreOrder? order;
  final String? errorMessage;

  const CheckoutResult({this.order, this.errorMessage});

  bool get isSuccess => order != null;
}

class StoreState extends ChangeNotifier {
  double _balance = 25.00;
  int _activeTabIndex = 0;
  RegionOption _preferredRegion = RegionOption.defaults.first;
  String _defaultEmail = 'gamer@giftstore.app';
  bool _instantEmailAlerts = true;
  final List<CartItem> _cartItems = [];
  String? _appliedPromoCode;
  final List<StoreOrder> _orders = List.of(GiftCardCatalog.initialOrders);
  int _orderCounter = 1043;
  final Random _random = Random();

  double get balance => _balance;
  int get activeTabIndex => _activeTabIndex;
  RegionOption get preferredRegion => _preferredRegion;
  String get defaultEmail => _defaultEmail;
  bool get instantEmailAlerts => _instantEmailAlerts;
  List<CartItem> get cartItems => List.unmodifiable(_cartItems);
  List<StoreOrder> get orders => List.unmodifiable(_orders);
  String? get appliedPromoCode => _appliedPromoCode;

  int get totalCartItems =>
      _cartItems.fold(0, (sum, item) => sum + item.quantity);

  bool get isCartEmpty => _cartItems.isEmpty;

  double get cartOriginalSubtotal => double.parse(
        _cartItems
            .fold(0.0, (sum, item) => sum + item.lineOriginalTotal)
            .toStringAsFixed(2),
      );

  double get cartDealSavings => double.parse(
        _cartItems
            .fold(0.0, (sum, item) => sum + item.lineSavings)
            .toStringAsFixed(2),
      );

  double get cartSubtotalAfterDeals => double.parse(
        _cartItems
            .fold(0.0, (sum, item) => sum + item.lineTotal)
            .toStringAsFixed(2),
      );

  double get promoDiscountAmount {
    if (_cartItems.isEmpty || _appliedPromoCode == null) return 0.0;
    if (_appliedPromoCode == 'GAMER10') {
      return double.parse((cartSubtotalAfterDeals * 0.10).toStringAsFixed(2));
    }
    if (_appliedPromoCode == 'SAVE5' && cartSubtotalAfterDeals >= 25.0) {
      return 5.0;
    }
    return 0.0;
  }

  double get totalSavings => double.parse(
        (cartDealSavings + promoDiscountAmount).toStringAsFixed(2),
      );

  double get cartTotal => double.parse(
        (cartSubtotalAfterDeals - promoDiscountAmount)
            .clamp(0.0, double.infinity)
            .toStringAsFixed(2),
      );

  String get cartCurrencySymbol => _cartItems.isNotEmpty
      ? _cartItems.first.currencySymbol
      : _preferredRegion.currencySymbol;

  void setActiveTab(int index) {
    if (_activeTabIndex == index) return;
    _activeTabIndex = index;
    notifyListeners();
  }

  void setPreferredRegion(RegionOption region) {
    _preferredRegion = region;
    notifyListeners();
  }

  void setDefaultEmail(String email) {
    final trimmed = email.trim();
    if (trimmed.isNotEmpty) {
      _defaultEmail = trimmed;
      notifyListeners();
    }
  }

  void setInstantEmailAlerts(bool value) {
    _instantEmailAlerts = value;
    notifyListeners();
  }

  void topUpBalance(double amount) {
    if (amount <= 0) return;
    _balance = double.parse((_balance + amount).toStringAsFixed(2));
    notifyListeners();
  }

  void addToCart(
    GiftCard card, {
    RegionOption? regionOption,
    int quantity = 1,
  }) {
    if (quantity <= 0) return;
    final region = regionOption ?? _preferredRegion;
    final key = '${card.id}|${region.name}';
    final existingIndex = _cartItems.indexWhere((item) => item.key == key);

    if (existingIndex >= 0) {
      final existing = _cartItems[existingIndex];
      _cartItems[existingIndex] =
          existing.copyWith(quantity: existing.quantity + quantity);
    } else {
      _cartItems.add(
        CartItem(
          giftCard: card,
          region: region.name,
          currency: region.currency,
          currencySymbol: region.currencySymbol,
          quantity: quantity,
        ),
      );
    }
    notifyListeners();
  }

  void updateCartQuantity(String itemKey, int delta) {
    final index = _cartItems.indexWhere((item) => item.key == itemKey);
    if (index < 0) return;

    final updatedQty = _cartItems[index].quantity + delta;
    if (updatedQty <= 0) {
      _cartItems.removeAt(index);
    } else {
      _cartItems[index] = _cartItems[index].copyWith(quantity: updatedQty);
    }

    if (_cartItems.isEmpty ||
        (_appliedPromoCode == 'SAVE5' && cartSubtotalAfterDeals < 25.0)) {
      _appliedPromoCode = null;
    }
    notifyListeners();
  }

  void removeFromCart(String itemKey) {
    _cartItems.removeWhere((item) => item.key == itemKey);
    if (_cartItems.isEmpty ||
        (_appliedPromoCode == 'SAVE5' && cartSubtotalAfterDeals < 25.0)) {
      _appliedPromoCode = null;
    }
    notifyListeners();
  }

  void clearCart() {
    _cartItems.clear();
    _appliedPromoCode = null;
    notifyListeners();
  }

  String? applyPromoCode(String rawCode) {
    final code = rawCode.trim().toUpperCase();
    if (code.isEmpty) {
      return 'Enter a promo code first.';
    }
    if (code == 'GAMER10') {
      _appliedPromoCode = code;
      notifyListeners();
      return null;
    }
    if (code == 'SAVE5') {
      if (cartSubtotalAfterDeals < 25.0) {
        return 'SAVE5 requires at least \$25.00 in your cart.';
      }
      _appliedPromoCode = code;
      notifyListeners();
      return null;
    }
    return 'Invalid code. Try GAMER10 (10% off) or SAVE5 (\$5 off \$25+).';
  }

  void removePromoCode() {
    _appliedPromoCode = null;
    notifyListeners();
  }

  CheckoutResult placeOrder({
    required String paymentMethod,
    required String deliveryEmail,
  }) {
    if (_cartItems.isEmpty) {
      return const CheckoutResult(errorMessage: 'Your shopping cart is empty.');
    }
    final cleanEmail = deliveryEmail.trim();
    if (cleanEmail.isEmpty || !cleanEmail.contains('@')) {
      return const CheckoutResult(
        errorMessage: 'Please enter a valid delivery email address.',
      );
    }

    final total = cartTotal;
    if (paymentMethod == 'Store Balance' && _balance < total) {
      return CheckoutResult(
        errorMessage:
            'Insufficient Store Balance (\$${_balance.toStringAsFixed(2)}). Top up or pick another payment method.',
      );
    }

    if (paymentMethod == 'Store Balance') {
      _balance = double.parse((_balance - total).toStringAsFixed(2));
    }

    final orderItems = <OrderItem>[];
    final deliveredCodes = <DeliveredCode>[];

    for (final cartItem in _cartItems) {
      orderItems.add(
        OrderItem(
          cardId: cartItem.giftCard.id,
          title: cartItem.giftCard.title,
          brand: cartItem.giftCard.brand,
          imageAsset: cartItem.giftCard.imageAsset,
          region: cartItem.region,
          currency: cartItem.currency,
          currencySymbol: cartItem.currencySymbol,
          faceValue: cartItem.giftCard.faceValue,
          paidUnitPrice: cartItem.unitPrice,
          discountPercent: cartItem.giftCard.discountPercent,
          quantity: cartItem.quantity,
        ),
      );

      for (int i = 0; i < cartItem.quantity; i++) {
        deliveredCodes.add(
          DeliveredCode(
            code: _generateCode(cartItem.giftCard.brand),
            cardTitle: cartItem.giftCard.title,
            brand: cartItem.giftCard.brand,
            region: cartItem.region,
            currencySymbol: cartItem.currencySymbol,
            faceValue: cartItem.giftCard.faceValue,
          ),
        );
      }
    }

    final newOrder = StoreOrder(
      id: 'GS-2026-${_orderCounter++}',
      createdAt: DateTime.now(),
      items: orderItems,
      deliveredCodes: deliveredCodes,
      paymentStatus: PaymentStatus.paid,
      deliveryStatus: DeliveryStatus.delivered,
      paymentMethod: paymentMethod,
      deliveryEmail: cleanEmail,
      subtotal: cartOriginalSubtotal,
      discountTotal: totalSavings,
      promoCode: _appliedPromoCode,
      totalPaid: total,
    );

    _orders.insert(0, newOrder);
    _cartItems.clear();
    _appliedPromoCode = null;
    notifyListeners();

    return CheckoutResult(order: newOrder);
  }

  void completePendingOrder(String orderId) {
    final index = _orders.indexWhere((o) => o.id == orderId);
    if (index < 0) return;

    final order = _orders[index];
    if (order.paymentStatus != PaymentStatus.pending) return;

    final generatedCodes = <DeliveredCode>[];
    for (final item in order.items) {
      for (int i = 0; i < item.quantity; i++) {
        generatedCodes.add(
          DeliveredCode(
            code: _generateCode(item.brand),
            cardTitle: item.title,
            brand: item.brand,
            region: item.region,
            currencySymbol: item.currencySymbol,
            faceValue: item.faceValue,
          ),
        );
      }
    }

    _orders[index] = order.copyWith(
      paymentStatus: PaymentStatus.paid,
      deliveryStatus: DeliveryStatus.delivered,
      deliveredCodes: generatedCodes,
    );
    notifyListeners();
  }

  String _generateCode(BrandType brand) {
    String segment(int length) {
      const chars = 'ABCDEFGHJKLMNPQRSTUVWXYZ23456789';
      return List.generate(
        length,
        (_) => chars[_random.nextInt(chars.length)],
      ).join();
    }

    switch (brand) {
      case BrandType.playstation:
        return '${segment(4)}-${segment(4)}-${segment(4)}';
      case BrandType.xbox:
        return '${segment(5)}-${segment(5)}-${segment(5)}-${segment(5)}-${segment(5)}';
      case BrandType.steam:
        return '${segment(5)}-${segment(5)}-${segment(5)}';
      case BrandType.nintendo:
        return '${segment(4)}-${segment(4)}-${segment(4)}-${segment(4)}';
    }
  }
}

class StoreScope extends InheritedNotifier<StoreState> {
  const StoreScope({
    super.key,
    required StoreState storeState,
    required super.child,
  }) : super(notifier: storeState);

  static StoreState of(BuildContext context) {
    final scope = context.dependOnInheritedWidgetOfExactType<StoreScope>();
    assert(scope != null, 'StoreScope not found in widget tree');
    return scope!.notifier!;
  }
}
