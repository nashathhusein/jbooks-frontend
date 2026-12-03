import 'package:material_ui/material_ui.dart';

import '../components/three_d_menu_icon.dart';
import '../config/app_colors.dart';
import '../screens/chart_of_accounts_screen.dart';
import '../screens/contacts_screen.dart';
import '../screens/login_screen.dart';
import '../screens/new_category_screen.dart';

/// Menu items available in [AppDrawer].
enum DrawerItem {
  chartOfAccounts,
  productAndServices,
  contacts,
}

/// Clean mobile navigation drawer for Jbooks.
class AppDrawer extends StatelessWidget {
  const AppDrawer({
    super.key,
    this.currentItem = DrawerItem.chartOfAccounts,
  });

  final DrawerItem currentItem;

  void _navigateTo(BuildContext context, DrawerItem item) {
    Navigator.of(context).pop();
    if (item == currentItem) return;

    final Widget destination = switch (item) {
      DrawerItem.chartOfAccounts => const ChartOfAccountsScreen(),
      DrawerItem.productAndServices => const NewCategoryScreen(),
      DrawerItem.contacts => const ContactsScreen(),
    };

    Navigator.of(context).pushReplacement(
      MaterialPageRoute<void>(builder: (_) => destination),
    );
  }

  void _logout(BuildContext context) {
    Navigator.of(context).pop();
    Navigator.of(context).pushAndRemoveUntil(
      MaterialPageRoute<void>(builder: (_) => const LoginScreen()),
      (route) => false,
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final topPadding = MediaQuery.paddingOf(context).top;

    return Drawer(
      backgroundColor: AppColors.white,
      child: Column(
        children: [
          Container(
            width: double.infinity,
            padding: EdgeInsets.fromLTRB(20, topPadding + 24, 20, 24),
            color: AppColors.brandPrimary,
            child: Row(
              children: [
                Container(
                  width: 42,
                  height: 42,
                  decoration: BoxDecoration(
                    color: AppColors.white.withValues(alpha: 0.16),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                      color: AppColors.white.withValues(alpha: 0.24),
                    ),
                  ),
                  child: const Icon(
                    Icons.account_balance_rounded,
                    color: AppColors.white,
                    size: 22,
                  ),
                ),
                const SizedBox(width: 12),
                Text(
                  'Jbooks',
                  style: theme.textTheme.titleLarge?.copyWith(
                    color: AppColors.white,
                    fontWeight: FontWeight.w700,
                    letterSpacing: -0.3,
                  ),
                ),
              ],
            ),
          ),
          Expanded(
            child: ListView(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
              children: [
                _DrawerMenuTile(
                  title: 'Chart of Accounts',
                  iconType: ThreeDIconType.chartOfAccounts,
                  isSelected: currentItem == DrawerItem.chartOfAccounts,
                  onTap: () => _navigateTo(context, DrawerItem.chartOfAccounts),
                ),
                const SizedBox(height: 6),
                _DrawerMenuTile(
                  title: 'Product and Services',
                  iconType: ThreeDIconType.productAndServices,
                  isSelected: currentItem == DrawerItem.productAndServices,
                  onTap: () =>
                      _navigateTo(context, DrawerItem.productAndServices),
                ),
                const SizedBox(height: 6),
                _DrawerMenuTile(
                  title: 'Contacts',
                  iconType: ThreeDIconType.contacts,
                  isSelected: currentItem == DrawerItem.contacts,
                  onTap: () => _navigateTo(context, DrawerItem.contacts),
                ),
              ],
            ),
          ),
          const Divider(height: 1),
          Padding(
            padding: const EdgeInsets.fromLTRB(12, 8, 12, 16),
            child: SafeArea(
              top: false,
              child: Material(
                color: Colors.transparent,
                borderRadius: BorderRadius.circular(12),
                child: InkWell(
                  borderRadius: BorderRadius.circular(12),
                  onTap: () => _logout(context),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 12,
                    ),
                    child: Row(
                      children: [
                        const Icon(
                          Icons.logout_rounded,
                          size: 22,
                          color: AppColors.danger,
                        ),
                        const SizedBox(width: 14),
                        Expanded(
                          child: Text(
                            'Logout',
                            style: theme.textTheme.bodyMedium?.copyWith(
                              fontWeight: FontWeight.w600,
                              color: AppColors.danger,
                            ),
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _DrawerMenuTile extends StatelessWidget {
  const _DrawerMenuTile({
    required this.title,
    required this.iconType,
    required this.isSelected,
    required this.onTap,
  });

  final String title;
  final ThreeDIconType iconType;
  final bool isSelected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Material(
      color: isSelected ? AppColors.brandPrimaryLight : Colors.transparent,
      borderRadius: BorderRadius.circular(12),
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: 12,
            vertical: 10,
          ),
          child: Row(
            children: [
              ThreeDMenuIcon(
                type: iconType,
                isActive: isSelected,
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  title,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
                    color: isSelected
                        ? AppColors.brandPrimary
                        : AppColors.slate700,
                  ),
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
