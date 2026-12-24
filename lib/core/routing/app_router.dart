import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../features/authentication/providers/auth_provider.dart';
import '../../features/authentication/screens/login_screen.dart';
import '../../features/cart/screens/cart_screen.dart';
import '../../features/favourites/screens/favourites_screen.dart';
import '../../features/home/screens/home_shell.dart';
import '../../features/products/providers/product_details_provider.dart';
import '../../features/products/screens/product_details_screen.dart';
import '../../features/products/screens/product_list_screen.dart';
import '../../features/profile/screens/profile_screen.dart';
import '../../features/settings/screens/settings_screen.dart';
import '../../features/splash/screens/splash_screen.dart';
import '../constants/app_strings.dart';
import '../widgets/message_view.dart';

abstract final class AppRouter {
  static const String _products = 'products';
  static const String _productDetails = 'product-details';
  static const String _productId = 'productId';

  static const String _cart = 'cart';
  static const String _favourites = 'favourites';
  static const String _profile = 'profile';
  static const String _settings = 'settings';

  static const String _homePath = '/';
  static const String _splashPath = '/splash';
  static const String _loginPath = '/login';
  static const String _from = 'from';

  static GoRouter create({
    required AuthProvider auth,
    String initialLocation = _homePath,
  }) {
    final rootKey = GlobalKey<NavigatorState>();
    return GoRouter(
      navigatorKey: rootKey,
      initialLocation: initialLocation,
      refreshListenable: auth,
      redirect: (context, state) => _guard(auth.status, state),
      routes: [
        GoRoute(
          path: _splashPath,
          builder: (context, state) => const SplashScreen(),
        ),
        GoRoute(
          path: _loginPath,
          builder: (context, state) => const LoginScreen(),
        ),
        // Same order as the bottom navigation.
        StatefulShellRoute.indexedStack(
          builder: (context, state, shell) => HomeShell(shell: shell),
          branches: [
            StatefulShellBranch(
              routes: [
                GoRoute(
                  path: _homePath,
                  name: _products,
                  builder: (context, state) => const ProductListScreen(),
                  routes: [_productDetailsRoute(rootKey)],
                ),
              ],
            ),
            StatefulShellBranch(
              routes: [
                GoRoute(
                  path: '/$_favourites',
                  name: _favourites,
                  builder: (context, state) => const FavouritesScreen(),
                ),
              ],
            ),
            StatefulShellBranch(
              routes: [
                GoRoute(
                  path: '/$_cart',
                  name: _cart,
                  builder: (context, state) => const CartScreen(),
                ),
              ],
            ),
            StatefulShellBranch(
              routes: [
                GoRoute(
                  path: '/$_profile',
                  name: _profile,
                  builder: (context, state) => const ProfileScreen(),
                  routes: [
                    GoRoute(
                      path: _settings,
                      name: _settings,
                      builder: (context, state) => const SettingsScreen(),
                    ),
                  ],
                ),
              ],
            ),
          ],
        ),
      ],
      errorBuilder: (context, state) => const _RouteErrorScreen(),
    );
  }

  static GoRoute _productDetailsRoute(GlobalKey<NavigatorState> rootKey) =>
      GoRoute(
        path: 'products/:$_productId',
        name: _productDetails,
        parentNavigatorKey: rootKey,
        builder: (context, state) {
          final id = int.tryParse(state.pathParameters[_productId] ?? '');
          if (id == null) return const _RouteErrorScreen();
          return ChangeNotifierProvider(
            key: ValueKey(id),
            create: (context) => ProductDetailsProvider(
              repository: context.read(),
              productId: id,
            )..load(),
            child: const ProductDetailsScreen(),
          );
        },
      );

  /// Decides where to send the user based on login status.
  static String? _guard(AuthStatus status, GoRouterState state) {
    final path = state.uri.path;
    final from = state.uri.queryParameters[_from];
    switch (status) {
      case AuthStatus.checking:
        return path == _splashPath
            ? null
            : _withFrom(_splashPath, state.uri.toString());
      case AuthStatus.signedOut:
        if (path == _loginPath) return null;
        // Keep the deep link after login, but not after a logout.
        return _withFrom(_loginPath, path == _splashPath ? from : null);
      case AuthStatus.guest || AuthStatus.signedIn:
        final isEntrance = path == _splashPath || path == _loginPath;
        return isEntrance ? from ?? _homePath : null;
    }
  }

  static String _withFrom(String path, String? from) => Uri(
    path: path,
    queryParameters: from == null ? null : {_from: from},
  ).toString();

  static void goToSettings(BuildContext context) => context.goNamed(_settings);

  static void goToProducts(BuildContext context) => context.goNamed(_products);

  static void goToProductDetails(BuildContext context, int id) =>
      context.goNamed(_productDetails, pathParameters: {_productId: '$id'});

  static void goToCart(BuildContext context) => context.goNamed(_cart);

  static void openProductDetails(BuildContext context, int id) =>
      context.pushNamed(_productDetails, pathParameters: {_productId: '$id'});
}

class _RouteErrorScreen extends StatelessWidget {
  const _RouteErrorScreen();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(),
      body: MessageView.error(
        message: AppStrings.pageNotFound,
        actionLabel: AppStrings.backToProducts,
        onAction: () => AppRouter.goToProducts(context),
      ),
    );
  }
}
