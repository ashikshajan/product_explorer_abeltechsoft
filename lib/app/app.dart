import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../core/routing/app_router.dart';
import '../core/services/owned_list_provider.dart';
import '../core/theme/app_theme.dart';
import '../features/authentication/providers/auth_provider.dart';
import '../features/authentication/services/auth_repository.dart';
import '../features/cart/providers/cart_provider.dart';
import '../features/favourites/providers/favourites_provider.dart';
import '../features/products/providers/product_list_provider.dart';
import '../features/products/services/product_repository.dart';
import '../features/settings/providers/settings_provider.dart';
import 'app_config.dart';

class ProductExplorerApp extends StatefulWidget {
  const ProductExplorerApp({
    super.key,
    required this.appConfiguration,
    required this.productRepository,
    required this.authRepository,
    required this.cart,
    required this.favourites,
    required this.settings,
    this.initialLocation = '/',
    this.splashDuration = const Duration(seconds: 1),
  });

  final AppConfiguration appConfiguration;
  final ProductRepository productRepository;
  final AuthRepository authRepository;
  final CartProvider cart;
  final FavouritesProvider favourites;
  final SettingsProvider settings;
  final String initialLocation;
  final Duration splashDuration;

  @override
  State<ProductExplorerApp> createState() => _ProductExplorerAppState();
}

class _ProductExplorerAppState extends State<ProductExplorerApp> {
  late final AuthProvider _auth = AuthProvider(
    repository: widget.authRepository,
  );

  // Kept in state so a rebuild doesn't reset navigation.
  late final GoRouter _router = AppRouter.create(
    auth: _auth,
    initialLocation: widget.initialLocation,
  );

  @override
  void initState() {
    super.initState();
    _auth.addListener(_updateListOwner);
    _auth.restoreSession(splashDuration: widget.splashDuration);
  }

  /// Each user has their own cart and favourites.
  void _updateListOwner() {
    final owner = switch (_auth.status) {
      AuthStatus.checking || AuthStatus.signedOut => null,
      AuthStatus.guest => OwnedListProvider.guestOwner,
      AuthStatus.signedIn => OwnedListProvider.userOwner(_auth.user!.username),
    };
    widget.cart.setOwner(owner);
    widget.favourites.setOwner(owner);
  }

  @override
  void dispose() {
    _router.dispose();
    _auth.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider.value(value: _auth),
        ChangeNotifierProvider.value(value: widget.cart),
        ChangeNotifierProvider.value(value: widget.favourites),
        ChangeNotifierProvider.value(value: widget.settings),
        Provider.value(value: widget.productRepository),
        ChangeNotifierProvider(
          create: (context) =>
              ProductListProvider(repository: context.read())..load(),
        ),
      ],
      child: Consumer<SettingsProvider>(
        builder: (context, settings, _) => MaterialApp.router(
          title: widget.appConfiguration.appName,
          debugShowCheckedModeBanner: false,
          theme: AppTheme.light,
          darkTheme: AppTheme.dark,
          themeMode: settings.themeMode,
          routerConfig: _router,
          builder: (context, child) => AnnotatedRegion<SystemUiOverlayStyle>(
            value: Theme.of(context).brightness == Brightness.dark
                ? SystemUiOverlayStyle.light
                : SystemUiOverlayStyle.dark,
            child: child!,
          ),
        ),
      ),
    );
  }
}
