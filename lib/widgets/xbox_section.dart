import 'package:flutter/material.dart';
import '../data/gift_card_catalog.dart';
import '../theme/app_theme.dart';
import 'brand_gift_card_section.dart';

class XboxSection extends StatelessWidget {
  const XboxSection({super.key});

  @override
  Widget build(BuildContext context) {
    return BrandGiftCardSection(
      title: 'Xbox Gift Cards',
      badgeText: 'X',
      badgeFontSize: 14,
      badgeColor: AppTheme.greenXbox,
      cards: GiftCardCatalog.homeXboxCards,
    );
  }
}
