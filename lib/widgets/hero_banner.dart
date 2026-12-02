import 'package:flutter/material.dart';
import '../state/store_state.dart';
import '../theme/app_theme.dart';

class _BannerSlide {
  final String line1;
  final String line2;
  final String subtitle;
  final String ctaLabel;
  final List<Color> gradient;
  final int targetTab;

  const _BannerSlide({
    required this.line1,
    required this.line2,
    required this.subtitle,
    required this.ctaLabel,
    required this.gradient,
    required this.targetTab,
  });
}

class HeroBanner extends StatefulWidget {
  const HeroBanner({super.key});

  @override
  State<HeroBanner> createState() => _HeroBannerState();
}

class _HeroBannerState extends State<HeroBanner> {
  final PageController _pageController = PageController();
  int _currentDot = 0;

  static const List<_BannerSlide> _slides = [
    _BannerSlide(
      line1: 'Get Your',
      line2: 'Gift Cards Today',
      subtitle: 'Play More. Spend Less.',
      ctaLabel: 'Shop Deals →',
      gradient: [AppTheme.heroBannerStart, AppTheme.heroBannerEnd],
      targetTab: 1,
    ),
    _BannerSlide(
      line1: 'Flash Offers',
      line2: 'Save Up to 20% Off',
      subtitle: 'PS, Xbox, Steam & Nintendo Deals',
      ctaLabel: 'View Deals →',
      gradient: [Color(0xFF3E1278), Color(0xFF6B21A8)],
      targetTab: 1,
    ),
    _BannerSlide(
      line1: 'Instant Delivery',
      line2: 'Codes In Seconds',
      subtitle: 'Track orders & view codes anytime',
      ctaLabel: 'Order History →',
      gradient: [Color(0xFF0B3B49), Color(0xFF155E75)],
      targetTab: 2,
    ),
  ];

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final store = StoreScope.of(context);

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: SizedBox(
        height: 168,
        child: Stack(
          children: [
            PageView.builder(
              controller: _pageController,
              itemCount: _slides.length,
              onPageChanged: (index) => setState(() => _currentDot = index),
              itemBuilder: (context, index) {
                final slide = _slides[index];
                return Container(
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(16),
                    gradient: LinearGradient(
                      colors: slide.gradient,
                      begin: Alignment.centerLeft,
                      end: Alignment.centerRight,
                    ),
                  ),
                  padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
                  child: Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Text(
                              slide.line1,
                              style: const TextStyle(
                                color: Colors.white,
                                fontWeight: FontWeight.bold,
                                fontSize: 19,
                              ),
                            ),
                            Text(
                              slide.line2,
                              style: const TextStyle(
                                color: Colors.white,
                                fontWeight: FontWeight.bold,
                                fontSize: 19,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              slide.subtitle,
                              style: const TextStyle(
                                color: Color(0xFFB0B0D0),
                                fontSize: 11,
                              ),
                            ),
                            const SizedBox(height: 10),
                            GestureDetector(
                              onTap: () => store.setActiveTab(slide.targetTab),
                              child: Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 16,
                                  vertical: 8,
                                ),
                                decoration: BoxDecoration(
                                  color: AppTheme.purpleAccent,
                                  borderRadius: BorderRadius.circular(20),
                                ),
                                child: Text(
                                  slide.ctaLabel,
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontSize: 12,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 8),
                      _HeroSlideGraphic(index: index),
                    ],
                  ),
                );
              },
            ),
            // Page dots
            Positioned(
              bottom: 10,
              left: 0,
              right: 0,
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: List.generate(_slides.length, (index) {
                  return GestureDetector(
                    onTap: () {
                      _pageController.animateToPage(
                        index,
                        duration: const Duration(milliseconds: 250),
                        curve: Curves.easeOut,
                      );
                    },
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 200),
                      margin: const EdgeInsets.symmetric(horizontal: 3),
                      width: index == _currentDot ? 20 : 6,
                      height: 6,
                      decoration: BoxDecoration(
                        color: index == _currentDot
                            ? Colors.white
                            : Colors.white.withValues(alpha: 0.4),
                        borderRadius: BorderRadius.circular(3),
                      ),
                    ),
                  );
                }),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _HeroSlideGraphic extends StatelessWidget {
  final int index;

  const _HeroSlideGraphic({required this.index});

  @override
  Widget build(BuildContext context) {
    if (index == 1) {
      return Container(
        width: 86,
        height: 98,
        decoration: BoxDecoration(
          color: Colors.white.withValues(alpha: 0.12),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: Colors.white.withValues(alpha: 0.2)),
        ),
        child: const Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.local_offer, color: AppTheme.dealAmber, size: 32),
            SizedBox(height: 6),
            Text(
              '-20%',
              style: TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.bold,
                fontSize: 18,
              ),
            ),
          ],
        ),
      );
    }
    if (index == 2) {
      return Container(
        width: 86,
        height: 98,
        decoration: BoxDecoration(
          color: Colors.white.withValues(alpha: 0.12),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: Colors.white.withValues(alpha: 0.2)),
        ),
        child: const Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.bolt, color: AppTheme.greenBalance, size: 34),
            SizedBox(height: 4),
            Text(
              'INSTANT',
              style: TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.bold,
                fontSize: 12,
              ),
            ),
          ],
        ),
      );
    }
    // Original PS5-style visual
    return SizedBox(
      width: 90,
      height: 110,
      child: Stack(
        alignment: Alignment.center,
        children: [
          Positioned(
            top: 10,
            child: Container(
              width: 55,
              height: 80,
              decoration: BoxDecoration(
                color: const Color(0xFFE8E8F0),
                borderRadius: const BorderRadius.only(
                  topLeft: Radius.circular(28),
                  topRight: Radius.circular(8),
                  bottomLeft: Radius.circular(8),
                  bottomRight: Radius.circular(28),
                ),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.3),
                    blurRadius: 8,
                    offset: const Offset(2, 4),
                  ),
                ],
              ),
            ),
          ),
          Positioned(
            bottom: 2,
            child: Container(
              width: 36,
              height: 8,
              decoration: BoxDecoration(
                color: const Color(0xFF333355),
                borderRadius: BorderRadius.circular(4),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
