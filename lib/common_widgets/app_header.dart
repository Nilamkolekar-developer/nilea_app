import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:jewellery_app/common_widgets/nila_logo.dart';
import 'package:jewellery_app/common_widgets/search_box.dart';
import 'package:jewellery_app/logic/controller/auth/auth_controller.dart';
import 'package:jewellery_app/logic/controller/bag/bag_controller.dart';
import 'package:jewellery_app/logic/controller/order/order_controller.dart';
import 'package:jewellery_app/logic/controller/wishlist/wishlist_controller.dart';
import 'package:jewellery_app/routes/routes_string.dart';
import 'package:jewellery_app/themes/app_colors.dart';
import 'package:jewellery_app/utils/app_constants.dart';
import 'package:jewellery_app/utils/app_enums.dart';

class NavItem {
  const NavItem(this.label, this.route);

  final String label;
  final String route;
}

const navItems = [
  NavItem('Home', Routes.homeScreen),
  NavItem('About', Routes.aboutScreen),
  NavItem('Contact', Routes.contactScreen),
  NavItem('Shop', Routes.shopScreen),
];

void navigateTo(String route) {
  if (route == Get.currentRoute) return;

  if (route == Routes.homeScreen) {
    Get.offAllNamed(route);
  } else {
    Get.toNamed(route);
  }
}

void openLogin() {
  if (Get.currentRoute == Routes.loginScreen) return;
  Get.toNamed(Routes.loginScreen);
}

class AppHeader extends StatelessWidget {
  const AppHeader({super.key});

  /// From this width the search is in the same line, otherwise below it.
  static const _searchFrom = 1200;

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.of(context).size.width;
    final isWide = AppConstants.isDesktop(width);
    // Smaller where the links and icons need the space.
    final logoHeight = width >= _searchFrom ? 72.0 : (isWide ? 54.0 : 44.0);
    final current = Get.currentRoute;
    final auth = Get.find<AuthController>();

    return Container(
      color: AppColors.surface,
      padding: EdgeInsets.symmetric(horizontal: isWide ? 64 : 16, vertical: 8),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            children: [
              GestureDetector(
                onTap: () => navigateTo(Routes.homeScreen),
                child: NilaLogo(height: logoHeight),
              ),
              if (isWide) ...[
                const SizedBox(width: 48),
                for (final item in navItems)
                  _NavLink(item: item, active: current == item.route),
              ],
              if (width >= _searchFrom)
                Expanded(
                  child: Align(
                    alignment: Alignment.centerRight,
                    heightFactor: 1,
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 520),
                      child: const SearchBox(),
                    ),
                  ),
                )
              else
                const Spacer(),
              const SizedBox(width: 16),
              Obx(() {
                final isAdmin = auth.isAdmin;
                return Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    if (isAdmin) _OrdersButton(isWide: isWide),
                    if (auth.isDelivery)
                      IconButton(
                        tooltip: 'My Deliveries',
                        onPressed: () => navigateTo(Routes.deliveriesScreen),
                        icon: const Icon(
                          Icons.delivery_dining,
                          color: AppColors.primary,
                        ),
                      ),
                    // A phone has less space, so it shows fewer icons.
                    if (isAdmin && isWide) const SizedBox(width: 8),
                    if (isWide || !isAdmin) const _WishlistIcon(),
                  ],
                );
              }),
              Obx(
                () => auth.isLoggedIn
                    ? _AccountMenu(auth: auth)
                    : const IconButton(
                        tooltip: 'Sign in',
                        onPressed: openLogin,
                        icon: Icon(Icons.person_outline, color: AppColors.primary),
                      ),
              ),
              const SizedBox(width: 4),
              const _BagIcon(),
              if (!isWide) ...[
                const SizedBox(width: 4),
                GestureDetector(
                  onTap: () => _showMenu(context),
                  child: const Icon(Icons.menu, color: AppColors.primary),
                ),
              ],
            ],
          ),
          if (width < _searchFrom)
            Padding(
              padding: const EdgeInsets.only(top: 8, bottom: 4),
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 640),
                child: const SearchBox(),
              ),
            ),
        ],
      ),
    );
  }

  void _showMenu(BuildContext context) {
    showModalBottomSheet(
      context: context,
      builder: (sheetContext) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            for (final item in navItems)
              ListTile(
                title: Text(item.label),
                onTap: () {
                  Navigator.pop(sheetContext);
                  navigateTo(item.route);
                },
              ),
          ],
        ),
      ),
    );
  }
}

class _NavLink extends StatelessWidget {
  const _NavLink({required this.item, required this.active});

  final NavItem item;
  final bool active;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(right: 28),
      child: InkWell(
        onTap: () => navigateTo(item.route),
        child: Container(
          padding: const EdgeInsets.only(bottom: 4),
          decoration: BoxDecoration(
            border: Border(
              bottom: BorderSide(
                color: active ? AppColors.gold : Colors.transparent,
                width: 2,
              ),
            ),
          ),
          child: Text(
            item.label,
            style: TextStyle(
              fontSize: 14,
              fontWeight: active ? FontWeight.w600 : FontWeight.w400,
              color: AppColors.primary,
            ),
          ),
        ),
      ),
    );
  }
}

class _AccountMenu extends StatelessWidget {
  const _AccountMenu({required this.auth});

  final AuthController auth;

  @override
  Widget build(BuildContext context) {
    final user = auth.currentUser.value!;

    return PopupMenuButton<String>(
      tooltip: 'Account',
      icon: CircleAvatar(
        radius: 15,
        backgroundColor: AppColors.primary,
        child: Text(
          user.name.characters.first.toUpperCase(),
          style: const TextStyle(
            color: Colors.white,
            fontSize: 14,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
      onSelected: (value) {
        if (value == 'orders') {
          navigateTo(
            auth.isAdmin ? Routes.ordersScreen : Routes.myOrdersScreen,
          );
        } else if (value == 'deliveries') {
          navigateTo(Routes.deliveriesScreen);
        } else if (value == 'stock') {
          navigateTo(Routes.stockScreen);
        } else if (value == 'team') {
          navigateTo(Routes.teamScreen);
        } else if (value == 'switch') {
          auth.logout();
          openLogin();
        } else if (value == 'logout') {
          auth.logout();
        }
      },
      itemBuilder: (_) => [
        PopupMenuItem<String>(
          enabled: false,
          child: Text(
            auth.isAdmin || auth.isDelivery
                ? '${user.name} · ${user.role.label}'
                : user.name,
          ),
        ),
        const PopupMenuDivider(),
        PopupMenuItem<String>(
          value: 'orders',
          child: Text(auth.isAdmin ? 'Orders' : 'My Orders'),
        ),
        if (auth.isDelivery)
          const PopupMenuItem<String>(
            value: 'deliveries',
            child: Text('My Deliveries'),
          ),
        if (auth.isAdmin)
          const PopupMenuItem<String>(value: 'stock', child: Text('Stock')),
        // A manager must not see this.
        if (auth.isOwner)
          const PopupMenuItem<String>(value: 'team', child: Text('Team')),
        if (auth.isAdmin)
          const PopupMenuItem<String>(
            value: 'switch',
            child: Text('Switch account'),
          ),
        const PopupMenuItem<String>(
          value: 'logout',
          child: Text('Logout'),
        ),
      ],
    );
  }
}

/// Opens the orders page and shows how many orders are new. Admin only.
class _OrdersButton extends StatelessWidget {
  const _OrdersButton({required this.isWide});

  final bool isWide;

  @override
  Widget build(BuildContext context) {
    final store = Get.find<OrderController>();
    void open() => navigateTo(Routes.ordersScreen);

    final icon = Obx(() {
      final count = store.newCount;
      return Badge.count(
        count: count,
        isLabelVisible: count > 0,
        child: const Icon(
          Icons.receipt_long_outlined,
          color: AppColors.primary,
        ),
      );
    });

    if (!isWide) {
      return IconButton(tooltip: 'Orders', onPressed: open, icon: icon);
    }
    return OutlinedButton.icon(
      onPressed: open,
      icon: icon,
      label: const Text('Orders'),
    );
  }
}

class _WishlistIcon extends StatelessWidget {
  const _WishlistIcon();

  @override
  Widget build(BuildContext context) {
    final wishlist = Get.find<WishlistController>();

    return IconButton(
      tooltip: 'Wishlist',
      onPressed: () => navigateTo(Routes.wishlistScreen),
      icon: Obx(() {
        final count = wishlist.products.length;
        return Badge.count(
          count: count,
          isLabelVisible: count > 0,
          backgroundColor: AppColors.gold,
          textColor: AppColors.primary,
          child: const Icon(Icons.favorite_border, color: AppColors.primary),
        );
      }),
    );
  }
}

class _BagIcon extends StatelessWidget {
  const _BagIcon();

  @override
  Widget build(BuildContext context) {
    final bag = Get.find<BagController>();

    return IconButton(
      tooltip: 'Bag',
      onPressed: () => navigateTo(Routes.bagScreen),
      icon: Obx(
        () => Badge.count(
          count: bag.count,
          isLabelVisible: bag.count > 0,
          backgroundColor: AppColors.gold,
          textColor: AppColors.primary,
          child: const Icon(
            Icons.shopping_bag_outlined,
            color: AppColors.primary,
          ),
        ),
      ),
    );
  }
}