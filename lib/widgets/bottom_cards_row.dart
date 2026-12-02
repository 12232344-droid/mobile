import 'package:flutter/material.dart';
import '../data/gift_card_catalog.dart';
import '../models/gift_card.dart';
import '../screens/gift_card_detail_screen.dart';
import '../theme/app_theme.dart';

class BottomCardsRow extends StatelessWidget {
  const BottomCardsRow({super.key});

  void _openBrandDetails(BuildContext context, BrandType brand) {
    final cards = GiftCardCatalog.cardsForBrand(brand);
    if (cards.isEmpty) return;
    final featured = cards.firstWhere(
      (c) => c.hasDiscount,
      orElse: () => cards.first,
    );
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => GiftCardDetailScreen(initialCard: featured),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Row(
        children: [
          // Steam Card
          Expanded(
            child: _BrandPromoCard(
              title: 'Steam',
              subtitle: 'Gift Cards',
              tag: 'Up to 20% OFF',
              tagColor: const Color(0xFF5599CC),
              gradientColors: const [AppTheme.steamDark, AppTheme.steamLight],
              subtitleColor: const Color(0xFF8899AA),
              onTap: () => _openBrandDetails(context, BrandType.steam),
            ),
          ),

          const SizedBox(width: 12),

          // Nintendo Card
          Expanded(
            child: _BrandPromoCard(
              title: 'Nintendo',
              subtitle: 'eShop Cards',
              tag: 'Up to 15% OFF',
              tagColor: const Color(0xFFFFD6D6),
              gradientColors: const [
                Color(0xFFB0000A),
                AppTheme.nintendoRed,
              ],
              subtitleColor: const Color(0xFFFFBBBB),
              onTap: () => _openBrandDetails(context, BrandType.nintendo),
            ),
          ),
        ],
      ),
    );
  }
}

class _BrandPromoCard extends StatelessWidget {
  final String title;
  final String subtitle;
  final String tag;
  final Color tagColor;
  final List<Color> gradientColors;
  final Color subtitleColor;
  final VoidCallback onTap;

  const _BrandPromoCard({
    required this.title,
    required this.subtitle,
    required this.tag,
    required this.tagColor,
    required this.gradientColors,
    required this.subtitleColor,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      borderRadius: BorderRadius.circular(12),
      onTap: onTap,
      child: Container(
        height: 94,
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(12),
          gradient: LinearGradient(
            colors: gradientColors,
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
          ),
        ),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    title,
                    style: const TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                      fontSize: 16,
                    ),
                  ),
                  Text(
                    subtitle,
                    style: TextStyle(
                      color: subtitleColor,
                      fontSize: 11,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    tag,
                    style: TextStyle(
                      color: tagColor,
                      fontSize: 10,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
            ),
            Icon(
              Icons.arrow_forward_ios,
              color: Colors.white.withValues(alpha: 0.7),
              size: 14,
            ),
          ],
        ),
      ),
    );
  }
}
