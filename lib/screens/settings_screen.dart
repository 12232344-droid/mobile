import 'package:flutter/material.dart';
import '../models/gift_card.dart';
import '../state/store_state.dart';
import '../theme/app_theme.dart';
import '../widgets/store_helpers.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  Future<void> _editEmailDialog(BuildContext context, StoreState store) async {
    final controller = TextEditingController(text: store.defaultEmail);
    final updated = await showDialog<String>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          backgroundColor: AppTheme.cardDark,
          title: const Text(
            'Default Delivery Email',
            style: TextStyle(color: Colors.white, fontSize: 17),
          ),
          content: TextField(
            controller: controller,
            keyboardType: TextInputType.emailAddress,
            style: const TextStyle(color: Colors.white),
            decoration: const InputDecoration(
              hintText: 'you@example.com',
              hintStyle: TextStyle(color: AppTheme.textMuted),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(),
              child: const Text('Cancel'),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: AppTheme.purpleAccent,
                foregroundColor: Colors.white,
              ),
              onPressed: () =>
                  Navigator.of(dialogContext).pop(controller.text.trim()),
              child: const Text('Save'),
            ),
          ],
        );
      },
    );
    controller.dispose();
    if (updated != null && updated.contains('@')) {
      store.setDefaultEmail(updated);
    }
  }

  @override
  Widget build(BuildContext context) {
    final store = StoreScope.of(context);

    return SingleChildScrollView(
      physics: const BouncingScrollPhysics(),
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Settings',
            style: TextStyle(
              color: Colors.white,
              fontSize: 20,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 14),

          // Wallet Balance Card
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(16),
              gradient: const LinearGradient(
                colors: [AppTheme.heroBannerStart, AppTheme.heroBannerEnd],
              ),
              border: Border.all(color: AppTheme.borderSubtle),
            ),
            child: Row(
              children: [
                Container(
                  width: 44,
                  height: 44,
                  decoration: BoxDecoration(
                    color: AppTheme.greenBalance.withValues(alpha: 0.2),
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(
                    Icons.account_balance_wallet,
                    color: AppTheme.greenBalance,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Store Balance',
                        style: TextStyle(
                          color: AppTheme.textSecondary,
                          fontSize: 12,
                        ),
                      ),
                      Text(
                        '\$${store.balance.toStringAsFixed(2)}',
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 22,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                ),
                ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppTheme.greenBalance,
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(20),
                    ),
                  ),
                  onPressed: () => showTopUpSheet(context),
                  child: const Text(
                    '+ Top Up',
                    style: TextStyle(fontWeight: FontWeight.bold),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 18),

          // Region & Currency Preference
          const Text(
            'Default Store Region & Currency',
            style: TextStyle(
              color: AppTheme.textSecondary,
              fontSize: 13,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 8),
          Container(
            decoration: BoxDecoration(
              color: AppTheme.cardDark,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: AppTheme.borderSubtle),
            ),
            child: Column(
              children: RegionOption.defaults.map((region) {
                final selected = store.preferredRegion.name == region.name;
                return ListTile(
                  leading: Icon(
                    Icons.public,
                    color:
                        selected ? AppTheme.purpleAccent : AppTheme.textMuted,
                  ),
                  title: Text(
                    region.name,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  subtitle: Text(
                    'Currency: ${region.currency} (${region.currencySymbol})',
                    style: const TextStyle(
                      color: AppTheme.textMuted,
                      fontSize: 12,
                    ),
                  ),
                  trailing: Icon(
                    selected
                        ? Icons.radio_button_checked
                        : Icons.radio_button_unchecked,
                    color:
                        selected ? AppTheme.purpleAccent : AppTheme.textMuted,
                  ),
                  onTap: () => store.setPreferredRegion(region),
                );
              }).toList(),
            ),
          ),
          const SizedBox(height: 18),

          // Delivery & Account Preferences
          const Text(
            'Delivery & Notifications',
            style: TextStyle(
              color: AppTheme.textSecondary,
              fontSize: 13,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 8),
          Container(
            decoration: BoxDecoration(
              color: AppTheme.cardDark,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: AppTheme.borderSubtle),
            ),
            child: Column(
              children: [
                ListTile(
                  leading: const Icon(
                    Icons.email_outlined,
                    color: AppTheme.purpleAccent,
                  ),
                  title: const Text(
                    'Default Delivery Email',
                    style: TextStyle(color: Colors.white, fontSize: 14),
                  ),
                  subtitle: Text(
                    store.defaultEmail,
                    style: const TextStyle(
                      color: AppTheme.textMuted,
                      fontSize: 12,
                    ),
                  ),
                  trailing: const Icon(
                    Icons.edit_outlined,
                    color: AppTheme.textSecondary,
                    size: 18,
                  ),
                  onTap: () => _editEmailDialog(context, store),
                ),
                const Divider(color: AppTheme.borderSubtle, height: 1),
                SwitchListTile(
                  secondary: const Icon(
                    Icons.notifications_active_outlined,
                    color: AppTheme.purpleAccent,
                  ),
                  title: const Text(
                    'Instant Code Delivery Alerts',
                    style: TextStyle(color: Colors.white, fontSize: 14),
                  ),
                  subtitle: const Text(
                    'Receive immediate receipt & voucher emails',
                    style: TextStyle(
                      color: AppTheme.textMuted,
                      fontSize: 12,
                    ),
                  ),
                  activeThumbColor: AppTheme.purpleAccent,
                  value: store.instantEmailAlerts,
                  onChanged: store.setInstantEmailAlerts,
                ),
              ],
            ),
          ),
          const SizedBox(height: 18),

          // Quick Links
          Container(
            decoration: BoxDecoration(
              color: AppTheme.cardDark,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: AppTheme.borderSubtle),
            ),
            child: Column(
              children: [
                ListTile(
                  leading: const Icon(
                    Icons.receipt_long,
                    color: AppTheme.greenBalance,
                  ),
                  title: const Text(
                    'View Order History & Codes',
                    style: TextStyle(color: Colors.white, fontSize: 14),
                  ),
                  trailing: const Icon(
                    Icons.chevron_right,
                    color: AppTheme.textMuted,
                  ),
                  onTap: () => store.setActiveTab(2),
                ),
                const Divider(color: AppTheme.borderSubtle, height: 1),
                ListTile(
                  leading: const Icon(
                    Icons.local_offer,
                    color: AppTheme.dealAmber,
                  ),
                  title: const Text(
                    'Browse Active Deals & Discounts',
                    style: TextStyle(color: Colors.white, fontSize: 14),
                  ),
                  trailing: const Icon(
                    Icons.chevron_right,
                    color: AppTheme.textMuted,
                  ),
                  onTap: () => store.setActiveTab(1),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
