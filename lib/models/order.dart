import 'gift_card.dart';

enum PaymentStatus {
  paid,
  pending,
  refunded;

  String get label {
    switch (this) {
      case PaymentStatus.paid:
        return 'Paid';
      case PaymentStatus.pending:
        return 'Pending';
      case PaymentStatus.refunded:
        return 'Refunded';
    }
  }
}

enum DeliveryStatus {
  delivered,
  processing,
  voided;

  String get label {
    switch (this) {
      case DeliveryStatus.delivered:
        return 'Delivered';
      case DeliveryStatus.processing:
        return 'Processing';
      case DeliveryStatus.voided:
        return 'Voided';
    }
  }
}

class DeliveredCode {
  final String code;
  final String cardTitle;
  final BrandType brand;
  final String region;
  final String currencySymbol;
  final double faceValue;

  const DeliveredCode({
    required this.code,
    required this.cardTitle,
    required this.brand,
    required this.region,
    required this.currencySymbol,
    required this.faceValue,
  });
}

class OrderItem {
  final String cardId;
  final String title;
  final BrandType brand;
  final String imageAsset;
  final String region;
  final String currency;
  final String currencySymbol;
  final double faceValue;
  final double paidUnitPrice;
  final int discountPercent;
  final int quantity;

  const OrderItem({
    required this.cardId,
    required this.title,
    required this.brand,
    required this.imageAsset,
    required this.region,
    required this.currency,
    required this.currencySymbol,
    required this.faceValue,
    required this.paidUnitPrice,
    required this.discountPercent,
    required this.quantity,
  });

  double get lineTotal =>
      double.parse((paidUnitPrice * quantity).toStringAsFixed(2));
}

class StoreOrder {
  final String id;
  final DateTime createdAt;
  final List<OrderItem> items;
  final List<DeliveredCode> deliveredCodes;
  final PaymentStatus paymentStatus;
  final DeliveryStatus deliveryStatus;
  final String paymentMethod;
  final String deliveryEmail;
  final double subtotal;
  final double discountTotal;
  final String? promoCode;
  final double totalPaid;

  const StoreOrder({
    required this.id,
    required this.createdAt,
    required this.items,
    required this.deliveredCodes,
    required this.paymentStatus,
    required this.deliveryStatus,
    required this.paymentMethod,
    required this.deliveryEmail,
    required this.subtotal,
    required this.discountTotal,
    this.promoCode,
    required this.totalPaid,
  });

  StoreOrder copyWith({
    PaymentStatus? paymentStatus,
    DeliveryStatus? deliveryStatus,
    List<DeliveredCode>? deliveredCodes,
  }) {
    return StoreOrder(
      id: id,
      createdAt: createdAt,
      items: items,
      deliveredCodes: deliveredCodes ?? this.deliveredCodes,
      paymentStatus: paymentStatus ?? this.paymentStatus,
      deliveryStatus: deliveryStatus ?? this.deliveryStatus,
      paymentMethod: paymentMethod,
      deliveryEmail: deliveryEmail,
      subtotal: subtotal,
      discountTotal: discountTotal,
      promoCode: promoCode,
      totalPaid: totalPaid,
    );
  }
}
