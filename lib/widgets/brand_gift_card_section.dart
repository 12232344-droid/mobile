import 'package:flutter/material.dart';
import '../models/gift_card.dart';
import '../screens/gift_card_detail_screen.dart';
import '../state/store_state.dart';
import 'gift_card_tile.dart';
import 'store_helpers.dart';

class BrandGiftCardSection extends StatelessWidget {
  final String title;
  final String? subtitle;
  final String badgeText;
  final double badgeFontSize;
  final Color badgeColor;
  final List<GiftCard> cards;

  const BrandGiftCardSection({
    super.key,
    required this.title,
    this.subtitle,
    required this.badgeText,
    this.badgeFontSize = 11,
    required this.badgeColor,
    required this.cards,
  });

  @override
  Widget build(BuildContext context) {
    final store = StoreScope.of(context);
    final region = store.preferredRegion;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 32,
                height: 32,
                decoration: BoxDecoration(
                  color: badgeColor,
                  shape: BoxShape.circle,
                ),
                child: Center(
                  child: Text(
                    badgeText,
                    style: TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                      fontSize: badgeFontSize,
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: const TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                        fontSize: 16,
                      ),
                    ),
                    if (subtitle != null)
                      Text(
                        subtitle!,
                        style: const TextStyle(
                          color: Color(0xFF8888AA),
                          fontSize: 12,
                        ),
                      ),
                  ],
                ),
              ),
              if (cards.isNotEmpty)
                TextButton(
                  onPressed: () {
                    Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (_) =>
                            GiftCardDetailScreen(initialCard: cards.last),
                      ),
                    );
                  },
                  child: const Text(
                    'More →',
                    style: TextStyle(
                      color: Color(0xFFB0B0D0),
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              for (int i = 0; i < cards.length; i++) ...[
                if (i > 0) const SizedBox(width: 8),
                Expanded(
                  child: GiftCardTile(
                    card: cards[i],
                    region: region,
                    quantityInCart: store.cartItems
                        .where((c) => c.giftCard.id == cards[i].id)
                        .fold(0, (sum, c) => sum + c.quantity),
                    onTap: () {
                      Navigator.of(context).push(
                        MaterialPageRoute(
                          builder: (_) =>
                              GiftCardDetailScreen(initialCard: cards[i]),
                        ),
                      );
                    },
                    onAddToCart: () {
                      store.addToCart(cards[i], regionOption: region);
                      showAddedToCartSnackBar(context, cards[i]);
                    },
                  ),
                ),
              ],
            ],
          ),
        ],
      ),
    );
  }
}
