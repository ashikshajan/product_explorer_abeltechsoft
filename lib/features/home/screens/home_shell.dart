import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../../core/constants/app_strings.dart';
import '../../cart/providers/cart_provider.dart';
import '../../cart/widgets/cart_badge.dart';
import '../widgets/floating_nav_bar.dart';

class HomeShell extends StatelessWidget {
  const HomeShell({super.key, required this.shell});

  final StatefulNavigationShell shell;

  void _open(int index) =>
      shell.goBranch(index, initialLocation: index == shell.currentIndex);

  @override
  Widget build(BuildContext context) {
    final cartCount = context.select<CartProvider, int>((cart) => cart.count);
    return PopScope(
      // Back goes to the home tab first.
      canPop: shell.currentIndex == 0,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) shell.goBranch(0);
      },
      child: Scaffold(
        body: shell,
        // Lets the content scroll behind the floating bar.
        extendBody: true,
        bottomNavigationBar: FloatingNavBar(
          selectedIndex: shell.currentIndex,
          onSelected: _open,
          destinations: [
            const NavigationDestination(
              icon: Icon(Icons.storefront_outlined),
              selectedIcon: Icon(Icons.storefront),
              label: AppStrings.homeTab,
            ),
            const NavigationDestination(
              icon: Icon(Icons.favorite_border),
              selectedIcon: Icon(Icons.favorite),
              label: AppStrings.favouritesTitle,
            ),
            NavigationDestination(
              icon: CartBadge(
                count: cartCount,
                child: const Icon(Icons.shopping_cart_outlined),
              ),
              selectedIcon: CartBadge(
                count: cartCount,
                child: const Icon(Icons.shopping_cart),
              ),
              label: AppStrings.cartTitle,
            ),
            const NavigationDestination(
              icon: Icon(Icons.person_outline),
              selectedIcon: Icon(Icons.person),
              label: AppStrings.profileTitle,
            ),
          ],
        ),
      ),
    );
  }
}
