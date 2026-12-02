import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../data/gift_card_catalog.dart';
import '../models/gift_card.dart';
import '../state/store_state.dart';
import '../theme/app_theme.dart';
import '../widgets/gift_card_artwork.dart';
import '../widgets/store_helpers.dart';
import 'gift_card_detail_screen.dart';

class DealsScreen extends StatefulWidget {
  const DealsScreen({super.key});

  @override
  State<DealsScreen> createState() => _DealsScreenState();
}

class _DealsScreenState extends State<DealsScreen> {
  BrandType? _selectedBrand;

  @override
  Widget build(BuildContext context) {
    final store = StoreScope.of(context);
    final region = store.preferredRegion;
    final allDeals = GiftCardCatalog.dealCards;
    final filteredDeals = _selectedBrand == null
        ? allDeals
        : allDeals.where((c) => c.brand == _selectedBrand).toList();

    return SingleChildScrollView(
      physics: const BouncingScrollPhysics(),
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Special Offer Spotlight Banner
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(16),
              gradient: const LinearGradient(
                colors: [Color(0xFF4A148C), Color(0xFF7B2FFF)],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              boxShadow: [
                BoxShadow(
                  color: AppTheme.purpleAccent.withValues(alpha: 0.35),
                  blurRadius: 14,
                  offset: const Offset(0, 6),
                ),
              ],
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: AppTheme.dealAmber,
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: const Text(
                        'SPECIAL OFFERS',
                        style: TextStyle(
                          color: Colors.black,
                          fontSize: 10,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    const Text(
                      'Up to 20% OFF',
                      style: TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                        fontSize: 12,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                const Text(
                  'Weekend Gaming Flash Sale',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 19,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 4),
                const Text(
                  'Stack deal discounts with promo code GAMER10 for an extra 10% off at checkout.',
                  style: TextStyle(
                    color: Color(0xFFE0D7FF),
                    fontSize: 12,
                    height: 1.4,
                  ),
                ),
                const SizedBox(height: 12),
                InkWell(
                  borderRadius: BorderRadius.circular(20),
                  onTap: () {
                    Clipboard.setData(const ClipboardData(text: 'GAMER10'));
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        behavior: SnackBarBehavior.floating,
                        content: Text('Promo code GAMER10 copied!'),
                        duration: Duration(seconds: 2),
                      ),
                    );
                  },
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 6,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.16),
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(
                        color: Colors.white.withValues(alpha: 0.4),
                      ),
                    ),
                    child: const Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(Icons.copy, color: Colors.white, size: 14),
                        SizedBox(width: 6),
                        Text(
                          'Code: GAMER10 (Tap to copy)',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 11,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),

          // Brand Filter Chips
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: [
                _FilterChipItem(
                  label: 'All Deals (${allDeals.length})',
                  isSelected: _selectedBrand == null,
                  onTap: () => setState(() => _selectedBrand = null),
                ),
                const SizedBox(width: 8),
                ...BrandType.values.map((brand) {
                  return Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: _FilterChipItem(
                      label: brand.displayName,
                      isSelected: _selectedBrand == brand,
                      onTap: () => setState(() => _selectedBrand = brand),
                    ),
                  );
                }),
              ],
            ),
          ),
          const SizedBox(height: 16),

          Text(
            'Discounted Gift Cards (${filteredDeals.length})',
            style: const TextStyle(
              color: Colors.white,
              fontSize: 16,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 12),

          ...filteredDeals.map(
            (card) => _DealOfferCard(
              card: card,
              region: region,
              onTapDetails: () {
                Navigator.of(context).push(
                  MaterialPageRoute(
                    builder: (_) => GiftCardDetailScreen(initialCard: card),
                  ),
                );
              },
              onAddToCart: () {
                store.addToCart(card, regionOption: region);
                showAddedToCartSnackBar(context, card);
              },
            ),
          ),
        ],
      ),
    );
  }
}

class _FilterChipItem extends StatelessWidget {
  final String label;
  final bool isSelected;
  final VoidCallback onTap;

  const _FilterChipItem({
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

class _DealOfferCard extends StatelessWidget {
  final GiftCard card;
  final RegionOption region;
  final VoidCallback onTapDetails;
  final VoidCallback onAddToCart;

  const _DealOfferCard({
    required this.card,
    required this.region,
    required this.onTapDetails,
    required this.onAddToCart,
  });

  @override
  Widget build(BuildContext context) {
    final symbol = region.currencySymbol;
    return InkWell(
      borderRadius: BorderRadius.circular(16),
      onTap: onTapDetails,
      child: Container(
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: AppTheme.cardDark,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: AppTheme.borderSubtle),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            GiftCardArtwork(
              card: card,
              width: 102,
              height: 82,
              borderRadius: BorderRadius.circular(12),
              showDiscountBadge: true,
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      if (card.offerLabel != null)
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 7,
                            vertical: 2,
                          ),
                          decoration: BoxDecoration(
                            color: AppTheme.dealAmber.withValues(alpha: 0.18),
                            borderRadius: BorderRadius.circular(6),
                          ),
                          child: Text(
                            card.offerLabel!,
                            style: const TextStyle(
                              color: AppTheme.dealAmber,
                              fontSize: 10,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      const Spacer(),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 7,
                          vertical: 2,
                        ),
                        decoration: BoxDecoration(
                          color: AppTheme.dealCoral.withValues(alpha: 0.2),
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: Text(
                          '${card.discountPercent}% OFF',
                          style: const TextStyle(
                            color: AppTheme.dealCoral,
                            fontSize: 10,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  Text(
                    card.title,
                    style: const TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                      fontSize: 14,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 2),
                  Text(
                    '${region.shortCode} • ${region.currency} • Instant Delivery',
                    style: const TextStyle(
                      color: AppTheme.textMuted,
                      fontSize: 11,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      Text(
                        card.formatAmountFull(
                          card.discountedPrice,
                          symbolOverride: symbol,
                        ),
                        style: const TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                          fontSize: 17,
                        ),
                      ),
                      const SizedBox(width: 6),
                      Text(
                        card.formatAmountFull(
                          card.faceValue,
                          symbolOverride: symbol,
                        ),
                        style: const TextStyle(
                          color: AppTheme.textMuted,
                          fontSize: 12,
                          decoration: TextDecoration.lineThrough,
                        ),
                      ),
                      const Spacer(),
                      ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: card.buttonColor,
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 8,
                          ),
                          minimumSize: Size.zero,
                          tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(10),
                          ),
                        ),
                        onPressed: onAddToCart,
                        child: const Text(
                          'Add to Cart',
                          style: TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
