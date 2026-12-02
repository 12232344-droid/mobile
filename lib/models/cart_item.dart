import 'gift_card.dart';

class CartItem {
  final GiftCard giftCard;
  final String region;
  final String currency;
  final String currencySymbol;
  final int quantity;

  const CartItem({
    required this.giftCard,
    required this.region,
    required this.currency,
    required this.currencySymbol,
    this.quantity = 1,
  });

  String get key => '${giftCard.id}|$region';

  double get unitOriginalPrice => giftCard.faceValue;
  double get unitPrice => giftCard.discountedPrice;
  double get lineOriginalTotal =>
      double.parse((unitOriginalPrice * quantity).toStringAsFixed(2));
  double get lineTotal =>
      double.parse((unitPrice * quantity).toStringAsFixed(2));
  double get lineSavings =>
      double.parse((lineOriginalTotal - lineTotal).toStringAsFixed(2));

  CartItem copyWith({int? quantity}) {
    return CartItem(
      giftCard: giftCard,
      region: region,
      currency: currency,
      currencySymbol: currencySymbol,
      quantity: quantity ?? this.quantity,
    );
  }
}
