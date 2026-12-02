import 'package:flutter/material.dart';
import '../data/gift_card_catalog.dart';
import '../models/gift_card.dart';
import '../state/store_state.dart';
import '../theme/app_theme.dart';
import '../widgets/gift_card_artwork.dart';
import '../widgets/store_helpers.dart';
import 'cart_screen.dart';

class GiftCardDetailScreen extends StatefulWidget {
  final GiftCard initialCard;

  const GiftCardDetailScreen({super.key, required this.initialCard});

  @override
  State<GiftCardDetailScreen> createState() => _GiftCardDetailScreenState();
}

class _GiftCardDetailScreenState extends State<GiftCardDetailScreen> {
  late GiftCard _selectedCard;
  RegionOption? _selectedRegion;
  int _quantity = 1;

  @override
  void initState() {
    super.initState();
    _selectedCard = widget.initialCard;
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _selectedRegion ??= StoreScope.of(context).preferredRegion;
  }

  @override
  Widget build(BuildContext context) {
    final store = StoreScope.of(context);
    final region = _selectedRegion ?? store.preferredRegion;
    final brandVariants = GiftCardCatalog.cardsForBrand(_selectedCard.brand);
    final unitOriginal = _selectedCard.faceValue;
    final unitFinal = _selectedCard.discountedPrice;
    final totalFinal = unitFinal * _quantity;

    return Scaffold(
      backgroundColor: AppTheme.darkNavy,
      appBar: AppBar(
        backgroundColor: AppTheme.topBarStart,
        foregroundColor: Colors.white,
        elevation: 0,
        title: Text(
          _selectedCard.brandName,
          style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
        ),
        actions: [
          _DetailCartButton(count: store.totalCartItems),
          const SizedBox(width: 8),
        ],
      ),
      body: Column(
        children: [
          Expanded(
            child: SingleChildScrollView(
              physics: const BouncingScrollPhysics(),
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Product Image Hero
                  AspectRatio(
                    aspectRatio: 16 / 10,
                    child: GiftCardArtwork(
                      card: _selectedCard,
                      showDiscountBadge: true,
                      showBrandBadge: true,
                      borderRadius: BorderRadius.circular(18),
                    ),
                  ),
                  const SizedBox(height: 18),

                  // Title & Offer Tag
                  if (_selectedCard.isSpecialOffer &&
                      _selectedCard.offerLabel != null)
                    Container(
                      margin: const EdgeInsets.only(bottom: 8),
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: AppTheme.dealCoral.withValues(alpha: 0.16),
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(
                          color: AppTheme.dealCoral.withValues(alpha: 0.6),
                        ),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(
                            Icons.local_fire_department,
                            size: 14,
                            color: AppTheme.dealCoral,
                          ),
                          const SizedBox(width: 4),
                          Text(
                            'Special Offer • ${_selectedCard.offerLabel}',
                            style: const TextStyle(
                              color: AppTheme.dealCoral,
                              fontSize: 11,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),
                    ),

                  Text(
                    '${_selectedCard.brandName} ${_selectedCard.formatAmount(_selectedCard.faceValue, symbolOverride: region.currencySymbol)} Gift Card',
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 22,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 10),

                  // Price Row
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      Text(
                        _selectedCard.formatAmountFull(
                          unitFinal,
                          symbolOverride: region.currencySymbol,
                        ),
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 26,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      if (_selectedCard.hasDiscount) ...[
                        const SizedBox(width: 10),
                        Text(
                          _selectedCard.formatAmountFull(
                            unitOriginal,
                            symbolOverride: region.currencySymbol,
                          ),
                          style: const TextStyle(
                            color: AppTheme.textMuted,
                            fontSize: 16,
                            decoration: TextDecoration.lineThrough,
                          ),
                        ),
                        const SizedBox(width: 8),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 4,
                          ),
                          decoration: BoxDecoration(
                            color: AppTheme.greenBalance.withValues(alpha: 0.18),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Text(
                            '${_selectedCard.discountPercent}% OFF • Save ${region.currencySymbol}${_selectedCard.savingsAmount.toStringAsFixed(2)}',
                            style: const TextStyle(
                              color: AppTheme.greenBalance,
                              fontWeight: FontWeight.bold,
                              fontSize: 12,
                            ),
                          ),
                        ),
                      ],
                    ],
                  ),
                  const SizedBox(height: 18),

                  // Denomination Picker
                  if (brandVariants.length > 1) ...[
                    const Text(
                      'Select Value',
                      style: TextStyle(
                        color: AppTheme.textSecondary,
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: brandVariants.map((variant) {
                        final isSelected = variant.id == _selectedCard.id;
                        return InkWell(
                          borderRadius: BorderRadius.circular(10),
                          onTap: () => setState(() => _selectedCard = variant),
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 14,
                              vertical: 8,
                            ),
                            decoration: BoxDecoration(
                              color: isSelected
                                  ? AppTheme.purpleAccent
                                  : AppTheme.cardDark,
                              borderRadius: BorderRadius.circular(10),
                              border: Border.all(
                                color: isSelected
                                    ? AppTheme.purpleAccent
                                    : AppTheme.borderSubtle,
                              ),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Text(
                                  variant.formatAmount(
                                    variant.faceValue,
                                    symbolOverride: region.currencySymbol,
                                  ),
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontWeight: FontWeight.bold,
                                    fontSize: 13,
                                  ),
                                ),
                                if (variant.hasDiscount) ...[
                                  const SizedBox(width: 6),
                                  Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 5,
                                      vertical: 1,
                                    ),
                                    decoration: BoxDecoration(
                                      color: isSelected
                                          ? Colors.white.withValues(alpha: 0.22)
                                          : AppTheme.dealCoral
                                              .withValues(alpha: 0.25),
                                      borderRadius: BorderRadius.circular(6),
                                    ),
                                    child: Text(
                                      '-${variant.discountPercent}%',
                                      style: TextStyle(
                                        color: isSelected
                                            ? Colors.white
                                            : AppTheme.dealCoral,
                                        fontSize: 10,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                  ),
                                ],
                              ],
                            ),
                          ),
                        );
                      }).toList(),
                    ),
                    const SizedBox(height: 18),
                  ],

                  // Region Picker
                  const Text(
                    'Select Region',
                    style: TextStyle(
                      color: AppTheme.textSecondary,
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: RegionOption.defaults.map((opt) {
                      final isSelected = opt.name == region.name;
                      return ChoiceChip(
                        label: Text('${opt.shortCode} • ${opt.currency}'),
                        selected: isSelected,
                        selectedColor: AppTheme.purpleAccent,
                        backgroundColor: AppTheme.cardDark,
                        labelStyle: TextStyle(
                          color:
                              isSelected ? Colors.white : AppTheme.textSecondary,
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                        ),
                        side: BorderSide(
                          color: isSelected
                              ? AppTheme.purpleAccent
                              : AppTheme.borderSubtle,
                        ),
                        onSelected: (_) => setState(() => _selectedRegion = opt),
                      );
                    }).toList(),
                  ),
                  const SizedBox(height: 18),

                  // Key Specifications Card (Price, Region, Currency, Delivery)
                  Container(
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: AppTheme.cardDark,
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(color: AppTheme.borderSubtle),
                    ),
                    child: Column(
                      children: [
                        _SpecRow(
                          icon: Icons.sell_outlined,
                          label: 'Price',
                          value: _selectedCard.hasDiscount
                              ? '${_selectedCard.formatAmountFull(unitFinal, symbolOverride: region.currencySymbol)} (Was ${_selectedCard.formatAmountFull(unitOriginal, symbolOverride: region.currencySymbol)})'
                              : _selectedCard.formatAmountFull(
                                  unitFinal,
                                  symbolOverride: region.currencySymbol,
                                ),
                          valueColor: _selectedCard.hasDiscount
                              ? AppTheme.greenBalance
                              : Colors.white,
                        ),
                        const Divider(color: AppTheme.borderSubtle, height: 18),
                        _SpecRow(
                          icon: Icons.public,
                          label: 'Region',
                          value: region.name,
                        ),
                        const Divider(color: AppTheme.borderSubtle, height: 18),
                        _SpecRow(
                          icon: Icons.attach_money,
                          label: 'Currency',
                          value: '${region.currency} (${region.currencySymbol})',
                        ),
                        const Divider(color: AppTheme.borderSubtle, height: 18),
                        const _SpecRow(
                          icon: Icons.bolt,
                          label: 'Delivery',
                          value: 'Instant Digital Code',
                          valueColor: AppTheme.greenBalance,
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 18),

                  // Description
                  _InfoSectionCard(
                    title: 'Description',
                    icon: Icons.description_outlined,
                    child: Text(
                      _selectedCard.description,
                      style: const TextStyle(
                        color: AppTheme.textSecondary,
                        fontSize: 13,
                        height: 1.5,
                      ),
                    ),
                  ),
                  const SizedBox(height: 14),

                  // Delivery Information
                  _InfoSectionCard(
                    title: 'Delivery Information',
                    icon: Icons.local_shipping_outlined,
                    accentColor: AppTheme.greenBalance,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          _selectedCard.deliveryInfo,
                          style: const TextStyle(
                            color: AppTheme.textSecondary,
                            fontSize: 13,
                            height: 1.5,
                          ),
                        ),
                        const SizedBox(height: 10),
                        const Row(
                          children: [
                            Icon(
                              Icons.verified_user_outlined,
                              size: 15,
                              color: AppTheme.greenBalance,
                            ),
                            SizedBox(width: 6),
                            Expanded(
                              child: Text(
                                'Region-locked to selected account store • No expiration date',
                                style: TextStyle(
                                  color: AppTheme.greenBalance,
                                  fontSize: 12,
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 14),

                  // How to Redeem
                  _InfoSectionCard(
                    title: 'How to Redeem',
                    icon: Icons.redeem,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: List.generate(
                        _selectedCard.redemptionSteps.length,
                        (index) => Padding(
                          padding: EdgeInsets.only(
                            bottom: index ==
                                    _selectedCard.redemptionSteps.length - 1
                                ? 0
                                : 8,
                          ),
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Container(
                                width: 20,
                                height: 20,
                                decoration: const BoxDecoration(
                                  color: AppTheme.purpleAccent,
                                  shape: BoxShape.circle,
                                ),
                                child: Center(
                                  child: Text(
                                    '${index + 1}',
                                    style: const TextStyle(
                                      color: Colors.white,
                                      fontSize: 11,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                ),
                              ),
                              const SizedBox(width: 10),
                              Expanded(
                                child: Text(
                                  _selectedCard.redemptionSteps[index],
                                  style: const TextStyle(
                                    color: AppTheme.textSecondary,
                                    fontSize: 12,
                                    height: 1.4,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 24),
                ],
              ),
            ),
          ),

          // Sticky Bottom Bar (Quantity + Add to Cart + Buy Now)
          Container(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
            decoration: const BoxDecoration(
              color: AppTheme.navBarBg,
              border: Border(top: BorderSide(color: AppTheme.borderSubtle)),
            ),
            child: SafeArea(
              top: false,
              child: Row(
                children: [
                  Container(
                    decoration: BoxDecoration(
                      color: AppTheme.cardDark,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: AppTheme.borderSubtle),
                    ),
                    child: Row(
                      children: [
                        IconButton(
                          constraints: const BoxConstraints(
                            minWidth: 34,
                            minHeight: 38,
                          ),
                          padding: EdgeInsets.zero,
                          icon: const Icon(Icons.remove,
                              color: Colors.white, size: 18),
                          onPressed: _quantity > 1
                              ? () => setState(() => _quantity--)
                              : null,
                        ),
                        Text(
                          '$_quantity',
                          style: const TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.bold,
                            fontSize: 14,
                          ),
                        ),
                        IconButton(
                          constraints: const BoxConstraints(
                            minWidth: 34,
                            minHeight: 38,
                          ),
                          padding: EdgeInsets.zero,
                          icon: const Icon(Icons.add,
                              color: Colors.white, size: 18),
                          onPressed: () => setState(() => _quantity++),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: ElevatedButton.icon(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppTheme.purpleAccent,
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(vertical: 13),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      onPressed: () {
                        store.addToCart(
                          _selectedCard,
                          regionOption: region,
                          quantity: _quantity,
                        );
                        showAddedToCartSnackBar(
                          context,
                          _selectedCard,
                          qty: _quantity,
                        );
                      },
                      icon: const Icon(Icons.add_shopping_cart, size: 18),
                      label: Text(
                        'Add • ${region.currencySymbol}${totalFinal.toStringAsFixed(2)}',
                        style: const TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 13,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppTheme.greenBalance,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 13,
                      ),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    onPressed: () {
                      store.addToCart(
                        _selectedCard,
                        regionOption: region,
                        quantity: _quantity,
                      );
                      Navigator.of(context).push(
                        MaterialPageRoute(builder: (_) => const CartScreen()),
                      );
                    },
                    child: const Text(
                      'Buy Now',
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 13,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _DetailCartButton extends StatelessWidget {
  final int count;

  const _DetailCartButton({required this.count});

  @override
  Widget build(BuildContext context) {
    return IconButton(
      tooltip: 'Shopping Cart',
      onPressed: () {
        Navigator.of(context).push(
          MaterialPageRoute(builder: (_) => const CartScreen()),
        );
      },
      icon: Badge(
        label: Text(
          '$count',
          style: const TextStyle(
            color: Colors.white,
            fontSize: 10,
            fontWeight: FontWeight.bold,
          ),
        ),
        backgroundColor:
            count > 0 ? AppTheme.dealCoral : AppTheme.borderSubtle,
        child: const Icon(Icons.shopping_cart_outlined, color: Colors.white),
      ),
    );
  }
}

class _SpecRow extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;
  final Color? valueColor;

  const _SpecRow({
    required this.icon,
    required this.label,
    required this.value,
    this.valueColor,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(icon, color: AppTheme.purpleAccent, size: 18),
        const SizedBox(width: 10),
        Text(
          label,
          style: const TextStyle(
            color: AppTheme.textMuted,
            fontSize: 13,
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Text(
            value,
            textAlign: TextAlign.right,
            style: TextStyle(
              color: valueColor ?? Colors.white,
              fontSize: 13,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
      ],
    );
  }
}

class _InfoSectionCard extends StatelessWidget {
  final String title;
  final IconData icon;
  final Widget child;
  final Color? accentColor;

  const _InfoSectionCard({
    required this.title,
    required this.icon,
    required this.child,
    this.accentColor,
  });

  @override
  Widget build(BuildContext context) {
    final color = accentColor ?? AppTheme.purpleAccent;
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppTheme.cardDark,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppTheme.borderSubtle),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, color: color, size: 18),
              const SizedBox(width: 8),
              Text(
                title,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 15,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          child,
        ],
      ),
    );
  }
}
