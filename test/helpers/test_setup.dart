import 'package:flutter/foundation.dart';
import 'package:flutter/painting.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart' show NavigationDestination;
import 'package:product_explorer_abeltechsoft/app/app.dart';
import 'package:product_explorer_abeltechsoft/app/app_config.dart';
import 'package:product_explorer_abeltechsoft/core/network/api_client.dart';
import 'package:product_explorer_abeltechsoft/core/services/owned_list_storage.dart';
import 'package:product_explorer_abeltechsoft/core/widgets/app_network_image.dart';
import 'package:product_explorer_abeltechsoft/features/authentication/models/auth_tokens.dart';
import 'package:product_explorer_abeltechsoft/features/authentication/models/session.dart';
import 'package:product_explorer_abeltechsoft/features/authentication/models/user.dart';
import 'package:product_explorer_abeltechsoft/features/authentication/services/auth_api_service.dart';
import 'package:product_explorer_abeltechsoft/features/authentication/services/auth_repository.dart';
import 'package:product_explorer_abeltechsoft/features/authentication/services/session_storage.dart';
import 'package:product_explorer_abeltechsoft/features/cart/models/cart_item.dart';
import 'package:product_explorer_abeltechsoft/features/cart/providers/cart_provider.dart';
import 'package:product_explorer_abeltechsoft/features/favourites/providers/favourites_provider.dart';
import 'package:product_explorer_abeltechsoft/features/products/models/product.dart';
import 'package:product_explorer_abeltechsoft/features/products/services/product_api_service.dart';
import 'package:product_explorer_abeltechsoft/features/products/services/product_cache_service.dart';
import 'package:product_explorer_abeltechsoft/features/products/services/product_repository.dart';
import 'package:product_explorer_abeltechsoft/features/settings/providers/settings_provider.dart';
import 'package:product_explorer_abeltechsoft/features/settings/services/settings_storage.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:shared_preferences_platform_interface/in_memory_shared_preferences_async.dart';
import 'package:shared_preferences_platform_interface/shared_preferences_async_platform_interface.dart';

import 'fake_api.dart';

const _testConfig = AppConfiguration(
  environment: Environment.dev,
  appName: 'Test',
  baseUrl: 'https://api.test',
  enableLogs: false,
);

/// For tests that send broken data, where the app logs an error as expected.
void hideLogs() {
  final original = debugPrint;
  debugPrint = (String? message, {int? wrapWidth}) {};
  addTearDown(() => debugPrint = original);
}

void resetStorage() {
  SharedPreferencesAsyncPlatform.instance =
      InMemorySharedPreferencesAsync.empty();
  FlutterSecureStorage.setMockInitialValues({});
}

ApiClient createClient(FakeApi api) =>
    ApiClient(config: _testConfig, httpClient: api);

ProductCacheService createCache() =>
    ProductCacheService(SharedPreferencesAsync());

/// Create a second one to simulate an app restart.
ProductRepository createRepository(FakeApi api) => ProductRepository(
  api: ProductApiService(createClient(api)),
  cache: createCache(),
);

SessionStorage createSessionStorage() =>
    SessionStorage(SharedPreferencesAsync(), const FlutterSecureStorage());

CartProvider createCart() => CartProvider(
  storage: OwnedListStorage(
    SharedPreferencesAsync(),
    name: 'cart',
    fromJson: CartItem.fromJson,
    toJson: (item) => item.toJson(),
  ),
);

FavouritesProvider createFavourites() => FavouritesProvider(
  storage: OwnedListStorage(
    SharedPreferencesAsync(),
    name: 'favourites',
    fromJson: Product.fromJson,
    toJson: (product) => product.toJson(),
  ),
);

AuthRepository createAuthRepository(FakeApi api) => AuthRepository(
  api: AuthApiService(createClient(api)),
  storage: createSessionStorage(),
);

UserSession userSession({
  String accessToken = 'access-1',
  String refreshToken = 'refresh-1',
}) => UserSession(
  user: User.fromJson(userJson),
  tokens: AuthTokens(accessToken: accessToken, refreshToken: refreshToken),
);

/// Starts as a guest by default.
Future<void> pumpApp(
  WidgetTester tester,
  FakeApi api, {
  Session? session = const GuestSession(),
  String initialLocation = '/',
  Size size = const Size(390, 844),
}) async {
  AppNetworkImage.providerFor = (_) => _NeverLoadingImage();
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  if (session != null) await createSessionStorage().save(session);
  final settings = await SettingsProvider.load(
    SettingsStorage(SharedPreferencesAsync()),
  );
  await tester.pumpWidget(
    ProductExplorerApp(
      // New key = app restart.
      key: UniqueKey(),
      appConfiguration: _testConfig,
      settings: settings,
      cart: createCart(),
      favourites: createFavourites(),
      authRepository: createAuthRepository(api),
      productRepository: createRepository(api),
      splashDuration: Duration.zero,
      initialLocation: initialLocation,
    ),
  );
}

Finder tab(String label) => find.widgetWithText(NavigationDestination, label);

/// pumpAndSettle would also wait for the products to load.
Future<void> pumpPastSplash(WidgetTester tester) async {
  for (var frame = 0; frame < 3; frame++) {
    await tester.pump(const Duration(milliseconds: 500));
  }
}

class _NeverLoadingImage extends ImageProvider<_NeverLoadingImage> {
  @override
  Future<_NeverLoadingImage> obtainKey(ImageConfiguration configuration) =>
      SynchronousFuture(this);

  @override
  ImageStreamCompleter loadImage(
    _NeverLoadingImage key,
    ImageDecoderCallback decode,
  ) => _PendingImage();
}

class _PendingImage extends ImageStreamCompleter {}
