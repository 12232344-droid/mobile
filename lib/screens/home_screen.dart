import 'package:flutter/material.dart';
import '../state/store_state.dart';
import '../theme/app_theme.dart';
import '../widgets/bottom_cards_row.dart';
import '../widgets/gift_store_top_bar.dart';
import '../widgets/hero_banner.dart';
import '../widgets/ps_section.dart';
import '../widgets/xbox_section.dart';
import 'cart_screen.dart';
import 'deals_screen.dart';
import 'orders_screen.dart';
import 'settings_screen.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final store = StoreScope.of(context);
    final selectedIndex = store.activeTabIndex;
    final showMiniCartBar =
        store.totalCartItems > 0 && (selectedIndex == 0 || selectedIndex == 1);

    return Scaffold(
      backgroundColor: AppTheme.darkNavy,
      body: SafeArea(
        child: Column(
          children: [
            const GiftStoreTopBar(),
            Expanded(
              child: IndexedStack(
                index: selectedIndex,
                children: const [
                  _HomeCatalogTab(),
                  DealsScreen(),
                  OrdersScreen(),
                  SettingsScreen(),
                ],
              ),
            ),
            if (showMiniCartBar) const _MiniCartCheckoutBar(),
          ],
        ),
      ),
      bottomNavigationBar: _buildBottomNav(store, selectedIndex),
    );
  }

  Widget _buildBottomNav(StoreState store, int selectedIndex) {
    return NavigationBar(
      backgroundColor: AppTheme.navBarBg,
      indicatorColor: const Color(0xFF1A1A4A),
      selectedIndex: selectedIndex,
      onDestinationSelected: store.setActiveTab,
      destinations: [
        NavigationDestination(
          icon: Icon(
            Icons.home_outlined,
            color: selectedIndex == 0
                ? AppTheme.purpleAccent
                : const Color(0xFF6666AA),
          ),
          selectedIcon: const Icon(Icons.home, color: AppTheme.purpleAccent),
          label: 'Home',
        ),
        NavigationDestination(
          icon: Icon(
            Icons.local_offer_outlined,
            color: selectedIndex == 1
                ? AppTheme.purpleAccent
                : const Color(0xFF6666AA),
          ),
          selectedIcon:
              const Icon(Icons.local_offer, color: AppTheme.purpleAccent),
          label: 'Deals',
        ),
        NavigationDestination(
          icon: Icon(
            Icons.receipt_long_outlined,
            color: selectedIndex == 2
                ? AppTheme.purpleAccent
                : const Color(0xFF6666AA),
          ),
          selectedIcon:
              const Icon(Icons.receipt_long, color: AppTheme.purpleAccent),
          label: 'Orders',
        ),
        NavigationDestination(
          icon: Icon(
            Icons.settings_outlined,
            color: selectedIndex == 3
                ? AppTheme.purpleAccent
                : const Color(0xFF6666AA),
          ),
          selectedIcon:
              const Icon(Icons.settings, color: AppTheme.purpleAccent),
          label: 'Settings',
        ),
      ],
      labelBehavior: NavigationDestinationLabelBehavior.alwaysShow,
    );
  }
}

class _HomeCatalogTab extends StatelessWidget {
  const _HomeCatalogTab();

  @override
  Widget build(BuildContext context) {
    return const SingleChildScrollView(
      physics: BouncingScrollPhysics(),
      child: Column(
        children: [
          SizedBox(height: 16),
          HeroBanner(),
          SizedBox(height: 20),
          PSSection(),
          SizedBox(height: 20),
          XboxSection(),
          SizedBox(height: 20),
          BottomCardsRow(),
          SizedBox(height: 20),
        ],
      ),
    );
  }
}

class _MiniCartCheckoutBar extends StatelessWidget {
  const _MiniCartCheckoutBar();

  @override
  Widget build(BuildContext context) {
    final store = StoreScope.of(context);
    final symbol = store.cartCurrencySymbol;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
      decoration: const BoxDecoration(
        color: AppTheme.cardDark,
        border: Border(
          top: BorderSide(color: AppTheme.borderSubtle),
        ),
      ),
      child: Row(
        children: [
          const Icon(
            Icons.shopping_bag_outlined,
            color: AppTheme.purpleAccent,
            size: 20,
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  '${store.totalCartItems} ${store.totalCartItems == 1 ? 'item' : 'items'} in cart • $symbol${store.cartTotal.toStringAsFixed(2)}',
                  style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                    fontSize: 13,
                  ),
                ),
                if (store.totalSavings > 0)
                  Text(
                    'Saving $symbol${store.totalSavings.toStringAsFixed(2)}',
                    style: const TextStyle(
                      color: AppTheme.greenBalance,
                      fontSize: 11,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
              ],
            ),
          ),
          ElevatedButton(
            key: const Key('mini_cart_checkout_button'),
            style: ElevatedButton.styleFrom(
              backgroundColor: AppTheme.purpleAccent,
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(20),
              ),
            ),
            onPressed: () {
              Navigator.of(context).push(
                MaterialPageRoute(builder: (_) => const CartScreen()),
              );
            },
            child: const Text(
              'Checkout',
              style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12),
            ),
          ),
        ],
      ),
    );
  }
}
