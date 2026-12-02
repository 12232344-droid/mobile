import 'package:flutter/material.dart';
import '../data/gift_card_catalog.dart';
import '../theme/app_theme.dart';
import 'brand_gift_card_section.dart';

class PSSection extends StatelessWidget {
  const PSSection({super.key});

  @override
  Widget build(BuildContext context) {
    return BrandGiftCardSection(
      title: 'PlayStation Store',
      subtitle: 'Gift Cards',
      badgeText: 'PS',
      badgeFontSize: 10,
      badgeColor: AppTheme.bluePSLight,
      cards: GiftCardCatalog.homePlayStationCards,
    );
  }
}
