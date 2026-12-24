import 'package:flutter/foundation.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../core/network/api_client.dart';
import '../core/services/owned_list_storage.dart';
import '../features/authentication/services/auth_api_service.dart';
import '../features/authentication/services/auth_repository.dart';
import '../features/authentication/services/session_storage.dart';
import '../features/cart/models/cart_item.dart';
import '../features/cart/providers/cart_provider.dart';
import '../features/favourites/providers/favourites_provider.dart';
import '../features/products/models/product.dart';
import '../features/products/services/product_api_service.dart';
import '../features/products/services/product_cache_service.dart';
import '../features/products/services/product_repository.dart';
import '../features/settings/providers/settings_provider.dart';
import '../features/settings/services/settings_storage.dart';
import 'app.dart';
import 'app_config.dart';

/// Creates the services and starts the app. Used by every main file.
Future<void> startApp(AppConfiguration config) async {
  WidgetsFlutterBinding.ensureInitialized();

  // debugPrint also writes in release builds, so turn it off there.
  if (!kDebugMode && !config.enableLogs) {
    debugPrint = (String? message, {int? wrapWidth}) {};
  }

  final preferences = SharedPreferencesAsync();
  final client = ApiClient(config: config);
  final settings = await SettingsProvider.load(SettingsStorage(preferences));

  runApp(
    ProductExplorerApp(
      appConfiguration: config,
      settings: settings,
      cart: CartProvider(
        storage: OwnedListStorage(
          preferences,
          name: 'cart',
          fromJson: CartItem.fromJson,
          toJson: (item) => item.toJson(),
        ),
      ),
      favourites: FavouritesProvider(
        storage: OwnedListStorage(
          preferences,
          name: 'favourites',
          fromJson: Product.fromJson,
          toJson: (product) => product.toJson(),
        ),
      ),
      authRepository: AuthRepository(
        api: AuthApiService(client),
        storage: SessionStorage(preferences, const FlutterSecureStorage()),
      ),
      productRepository: ProductRepository(
        api: ProductApiService(client),
        cache: ProductCacheService(preferences),
      ),
    ),
  );
}
