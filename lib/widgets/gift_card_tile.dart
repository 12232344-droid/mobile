import 'package:flutter/material.dart';
import '../models/gift_card.dart';
import '../theme/app_theme.dart';

class GiftCardTile extends StatelessWidget {
  final GiftCard card;
  final RegionOption region;
  final int quantityInCart;
  final VoidCallback onTap;
  final VoidCallback onAddToCart;

  const GiftCardTile({
    super.key,
    required this.card,
    required this.region,
    this.quantityInCart = 0,
    required this.onTap,
    required this.onAddToCart,
  });

  @override
  Widget build(BuildContext context) {
    final symbol = region.currencySymbol;
    final displayPrice = card.formatAmount(
      card.discountedPrice,
      symbolOverride: symbol,
    );
    final originalPrice = card.formatAmount(
      card.faceValue,
      symbolOverride: symbol,
    );

    return InkWell(
      key: Key('card_tile_${card.id}'),
      borderRadius: BorderRadius.circular(12),
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(8),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(12),
          gradient: LinearGradient(
            colors: card.cardGradient,
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
          ),
        ),
        child: Stack(
          clipBehavior: Clip.none,
          children: [
            Column(
              children: [
                const SizedBox(height: 2),
                Container(
                  width: 36,
                  height: 36,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: card.logoColor.withValues(alpha: 0.3),
                    border: Border.all(color: card.logoColor, width: 2),
                  ),
                  child: Center(
                    child: Text(
                      card.logoText,
                      style: const TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                        fontSize: 11,
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 8),
                SizedBox(
                  height: 38,
                  child: Center(
                    child: card.hasDiscount
                        ? Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text(
                                displayPrice,
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontWeight: FontWeight.bold,
                                  fontSize: 16,
                                  height: 1.1,
                                ),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                originalPrice,
                                style: const TextStyle(
                                  color: Colors.white70,
                                  fontSize: 10,
                                  height: 1.1,
                                  decoration: TextDecoration.lineThrough,
                                ),
                              ),
                            ],
                          )
                        : Text(
                            displayPrice,
                            style: const TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.bold,
                              fontSize: 18,
                            ),
                          ),
                  ),
                ),
                const SizedBox(height: 8),
                GestureDetector(
                  key: Key('add_to_cart_${card.id}'),
                  onTap: onAddToCart,
                  child: Container(
                    width: double.infinity,
                    padding: const EdgeInsets.symmetric(vertical: 6),
                    decoration: BoxDecoration(
                      color: card.buttonColor,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: const Center(
                      child: Text(
                        'Add to Cart',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 10,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
            if (card.hasDiscount)
              Positioned(
                top: -2,
                right: -2,
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 5,
                    vertical: 2,
                  ),
                  decoration: BoxDecoration(
                    color: AppTheme.dealCoral,
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: Text(
                    '-${card.discountPercent}%',
                    style: const TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                      fontSize: 9,
                    ),
                  ),
                ),
              ),
            if (quantityInCart > 0)
              Positioned(
                top: -2,
                left: -2,
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 5,
                    vertical: 2,
                  ),
                  decoration: BoxDecoration(
                    color: AppTheme.purpleAccent,
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: Text(
                    '×$quantityInCart',
                    style: const TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                      fontSize: 9,
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
