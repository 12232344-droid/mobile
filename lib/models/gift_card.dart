import 'package:flutter/material.dart';
import '../theme/app_theme.dart';

enum BrandType {
  playstation,
  xbox,
  steam,
  nintendo;

  String get displayName {
    switch (this) {
      case BrandType.playstation:
        return 'PlayStation Store';
      case BrandType.xbox:
        return 'Xbox';
      case BrandType.steam:
        return 'Steam';
      case BrandType.nintendo:
        return 'Nintendo eShop';
    }
  }

  String get shortCode {
    switch (this) {
      case BrandType.playstation:
        return 'PS';
      case BrandType.xbox:
        return 'X';
      case BrandType.steam:
        return 'STM';
      case BrandType.nintendo:
        return 'NIN';
    }
  }

  Color get accentColor {
    switch (this) {
      case BrandType.playstation:
        return AppTheme.bluePSLight;
      case BrandType.xbox:
        return AppTheme.greenXboxLight;
      case BrandType.steam:
        return const Color(0xFF5599CC);
      case BrandType.nintendo:
        return AppTheme.nintendoRed;
    }
  }

  List<Color> get gradientColors {
    switch (this) {
      case BrandType.playstation:
        return [AppTheme.bluePS, AppTheme.bluePSLight];
      case BrandType.xbox:
        return [AppTheme.xboxDark, AppTheme.greenXbox];
      case BrandType.steam:
        return [AppTheme.steamDark, AppTheme.steamLight];
      case BrandType.nintendo:
        return [const Color(0xFFB0000A), AppTheme.nintendoRed];
    }
  }
}

class RegionOption {
  final String name;
  final String shortCode;
  final String currency;
  final String currencySymbol;

  const RegionOption({
    required this.name,
    required this.shortCode,
    required this.currency,
    required this.currencySymbol,
  });

  static const List<RegionOption> defaults = [
    RegionOption(
      name: 'United States (US)',
      shortCode: 'US',
      currency: 'USD',
      currencySymbol: '\$',
    ),
    RegionOption(
      name: 'Europe (EU)',
      shortCode: 'EU',
      currency: 'EUR',
      currencySymbol: '€',
    ),
    RegionOption(
      name: 'United Kingdom (UK)',
      shortCode: 'UK',
      currency: 'GBP',
      currencySymbol: '£',
    ),
    RegionOption(
      name: 'Global',
      shortCode: 'GLB',
      currency: 'USD',
      currencySymbol: '\$',
    ),
  ];
}

class GiftCard {
  final String id;
  final String title;
  final BrandType brand;
  final String brandName;
  final String logoText;
  final String imageAsset;
  final double faceValue;
  final int discountPercent;
  final String region;
  final String currency;
  final String currencySymbol;
  final String description;
  final String deliveryInfo;
  final List<String> redemptionSteps;
  final bool showOnHomeRow;
  final bool isSpecialOffer;
  final String? offerLabel;
  final List<Color> cardGradient;
  final Color logoColor;
  final Color buttonColor;

  const GiftCard({
    required this.id,
    required this.title,
    required this.brand,
    required this.brandName,
    required this.logoText,
    required this.imageAsset,
    required this.faceValue,
    this.discountPercent = 0,
    required this.region,
    required this.currency,
    required this.currencySymbol,
    required this.description,
    required this.deliveryInfo,
    required this.redemptionSteps,
    this.showOnHomeRow = false,
    this.isSpecialOffer = false,
    this.offerLabel,
    required this.cardGradient,
    required this.logoColor,
    required this.buttonColor,
  });

  bool get hasDiscount => discountPercent > 0;

  double get discountedPrice {
    if (!hasDiscount) return faceValue;
    return double.parse(
      (faceValue * (1 - discountPercent / 100)).toStringAsFixed(2),
    );
  }

  double get savingsAmount =>
      double.parse((faceValue - discountedPrice).toStringAsFixed(2));

  String formatAmount(double amount, {String? symbolOverride}) {
    final symbol = symbolOverride ?? currencySymbol;
    if (amount % 1 == 0) {
      return '$symbol${amount.toInt()}';
    }
    return '$symbol${amount.toStringAsFixed(2)}';
  }

  String formatAmountFull(double amount, {String? symbolOverride}) {
    final symbol = symbolOverride ?? currencySymbol;
    return '$symbol${amount.toStringAsFixed(2)}';
  }

  String get formattedOriginalPrice => formatAmount(faceValue);
  String get formattedDiscountedPrice => formatAmount(discountedPrice);
}
