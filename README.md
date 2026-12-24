# Product Explorer

A Flutter shopping app built on the [DummyJSON](https://dummyjson.com/docs/products)
API. Browse, search and sort products, view their details, and save them to a
cart or a favourites list. It has a guest mode, a dark theme and offline support.

Created by **Ashik Shajan** for **Abel Techsoft** as part of the Flutter developer
machine test.

| Listing | Details | Sort and filter | Sorted |
| --- | --- | --- | --- |
| ![Product listing](docs/screenshots/product_listing.png) | ![Product details](docs/screenshots/product_details.png) | ![Sort order and price range](docs/screenshots/sort_and_filter.png) | ![Listing sorted by rating](docs/screenshots/sorted_listing.png) |

| Favourites | Cart | Profile | Offline |
| --- | --- | --- | --- |
| ![Favourite products](docs/screenshots/favourites.png) | ![Cart with totals](docs/screenshots/cart.png) | ![Profile of a guest](docs/screenshots/profile.png) | ![Saved products shown offline](docs/screenshots/offline_listing.png) |

| Similar products | Login | Listing (dark) | Settings (dark) |
| --- | --- | --- | --- |
| ![Similar products on the details page](docs/screenshots/similar_products.png) | ![Login with guest option](docs/screenshots/login.png) | ![Listing in the dark theme](docs/screenshots/product_listing_dark.png) | ![Theme setting](docs/screenshots/settings_dark.png) |

## Features

### Login and profile

- Splash screen while the saved login is checked
- Sign in with a DummyJSON account, or continue as a guest
- Stays signed in after a restart and renews expired tokens automatically
- Profile with photo, name, username, email and phone
- Logout with a confirmation

### Products

- Grid with image, category, title, price and rating
- Loads 20 products at a time while scrolling, with pull-to-refresh
- Search by title or description
- Category chips with icons (beauty, fragrances, kitchen and so on)
- Sort by price or rating, low to high or high to low
- Minimum and maximum price
- Search, category, sorting and price range can all be used together

### Product details

- Swipeable image gallery with thumbnails
- Price with discount, rating, stock, description and tags
- Brand, category, SKU, weight, dimensions, minimum order, shipping, warranty
  and returns
- Customer reviews
- Similar products from the same category
- Add to cart, and a "Buy at ₹…" button (it does nothing yet, there is no
  checkout)

### Cart

- Add products and change the quantity from the listing, the details screen or
  the cart, up to the available stock
- Subtotal, discount and total
- Remove one product, or clear the whole cart after a confirmation
- Item count shown on the cart icon

### Favourites

- Tap the heart on any product to save it
- Separate favourites tab, newest first

Cart and favourites are saved on the device for each user. Anything a guest
adds moves to their account when they sign in.

### General

- Floating navigation bar with Home, Favourites, Cart and Profile
- Portrait only
- Light, dark or device theme, remembered after a restart
- Prices in rupees (₹) with Indian number formatting
- Skeleton loaders, and empty and error screens with a button to continue
- Short toast messages for cart and favourite changes
- Products loaded earlier can still be opened offline, with a banner that says
  so

## Setup

### Requirements

To run the app on a device:

| Platform | Minimum version |
| --- | --- |
| Android | 7.0 (API 24) |
| iOS and iPadOS | 15.0 |

To build the app:

| Tool | Version |
| --- | --- |
| Flutter | 3.50.4 or newer, stable channel |
| Dart | 3.14.3 or newer (comes with Flutter) |
| Android SDK | API 36 (Android 16) |
| Java | 17 or newer |
| Xcode (Mac only, for iOS) | Built with 27.2 |

Gradle 9.5.0 is downloaded automatically. Check your setup with
`flutter doctor`.

### Install and run

```bash
git clone https://github.com/ashikshajan/product_explorer_abeltechsoft.git
cd product_explorer_abeltechsoft
flutter pub get
flutter run
```

No API key or other secret is needed.

### Demo login

Sign in with DummyJSON's public demo account:

- Username: `emilys`
- Password: `emilyspass`

Any other account from <https://dummyjson.com/users> works too, or tap
**Continue as guest**.

### Models

The JSON code of the models is generated with `build_runner` and
`json_serializable`. The generated `.g.dart` files are in the repo, so this is
only needed after changing a model:

```bash
dart run build_runner build
```

### Environments

Each environment has its own entry file in `lib/env/`:

| Environment | Entry file | Logs |
| --- | --- | --- |
| Dev | `lib/env/main_dev.dart` | On |
| Staging | `lib/env/main_staging.dart` | On |
| Production | `lib/env/main_prod.dart` | Off |

```bash
flutter run -t lib/env/main_staging.dart
```

In VS Code, pick dev, staging or prod under **Run and Debug**. Plain
`flutter run` uses dev, and a plain release build uses production.

The settings are in `lib/app/app_config.dart`. Set `enableLogs` to show or hide
the logs: when it is off, API requests are never logged and release builds log
nothing at all. Debug builds still print errors.

DummyJSON has only one host, so
all three use the same base URL for now.

### Build an APK

`generate.sh` cleans the project, gets the packages, generates the model files
with `build_runner` and builds a release APK:

```bash
./generate.sh apk dev
./generate.sh apk staging
./generate.sh apk prod
```

The APK is saved in the project folder with the environment in its name, for
example `Android-[STAGING].apk`. Without an environment it builds staging.

On Windows, run it in Git Bash. If macOS or Linux says "permission denied", run
`chmod +x generate.sh` once.

The same build without the script:

```bash
flutter clean
flutter pub get
dart run build_runner build
flutter build apk --release -t lib/env/main_prod.dart
```

The APK is signed with the debug key, which is fine for testing. Publishing on
the Play Store needs your own signing key.

## Running the tests

Get the packages first with `flutter pub get`, then:

```bash
flutter analyze
flutter test
```

`flutter analyze` checks the code, and `flutter test` runs all unit and widget
tests. No device or internet connection is needed: `test/helpers/fake_api.dart`
answers the API requests in memory.

### Types of tests

| Type | Tests | What it checks | Example |
| --- | --- | --- | --- |
| Unit | 64 | Logic without a screen: models, providers, repositories and the API client | `cart_provider_test.dart` checks quantities, totals and stock limits |
| Widget | 45 | Screens: opens them in memory, then taps and types like a user | `cart_screens_test.dart` adds a product and checks the cart |

Most tests use the real app code with a fake API server and in-memory storage,
so they also check that the layers work together. There are no integration tests
on a real device.

### Test output

| Command | Output |
| --- | --- |
| `flutter test` | Short progress line |
| `flutter test -r expanded` | Name of every test |
| `flutter test -r json` | JSON, for CI tools |
| `flutter test --coverage` | Also writes `coverage/lcov.info` |

`All tests passed!` at the end means everything is fine. A failed test is
counted in red, such as `-1`.

### Run only one part

```bash
flutter test test/features/products
flutter test test/features/cart/cart_screens_test.dart
```

| Folder | What it covers |
| --- | --- |
| `test/core/` | API client, error handling, price formatting and log settings |
| `test/features/authentication/` | Login, guest mode, saved session, logout and theme |
| `test/features/products/` | Listing, search, filters, sorting, details and offline mode |
| `test/features/cart/` | Quantities, totals, stock limits and the Buy button |
| `test/features/favourites/` | Adding, removing and saving favourites |

## Packages

| Package | Used for |
| --- | --- |
| `provider` | State management |
| `go_router` | Navigation and login redirects |
| `http` | API requests |
| `shared_preferences` | Saved products, cart, favourites and settings |
| `flutter_secure_storage` | Login tokens |
| `cached_network_image` | Images, cached on disk |
| `material_ui` | Material widgets |
| `json_annotation` | Marks the models for code generation |
| `build_runner`, `json_serializable` | Generate the model JSON code (dev only) |

## API endpoints

| Endpoint | Used for |
| --- | --- |
| `GET /products` | Product listing |
| `GET /products/{id}` | Product details |
| `GET /products/search` | Search |
| `GET /products/categories` | Category chips |
| `GET /products/category/{slug}` | Products in a category |
| `POST /auth/login` | Sign in |
| `GET /auth/me` | Profile |
| `POST /auth/refresh` | Renew expired tokens |

## Architecture

The code is organised by feature, on top of a shared `core` layer. It uses
Provider for state, GoRouter for navigation and repositories for data.

```
lib/
├── main.dart               Default entry file
├── env/                    Entry file for each environment
├── app/                    Environment settings, start-up code and the app widget
├── core/
│   ├── constants/          Colours, text styles, sizes, strings, API paths
│   ├── theme/              Material theme built from the constants
│   ├── routing/            GoRouter routes and navigation methods
│   ├── network/            HTTP client and error mapping
│   ├── services/           Per-user saved lists, shared by cart and favourites
│   ├── utils/              Formatting
│   └── widgets/            Reusable skeleton, message, banner, toast and other widgets
└── features/
    ├── home/               Floating nav bar around the main screens
    ├── splash/             Shown while the saved session is read
    ├── authentication/     Login, guest mode, tokens and logout
    ├── products/           Listing, search, filters and details
    ├── cart/               Cart, quantities and totals
    ├── favourites/         Marked products
    ├── profile/            User details
    └── settings/           Theme choice
```

A feature contains only the folders it needs: `models/`, `services/` (API calls,
device storage, repositories), `providers/` (screen state), `screens/` and
`widgets/`.

Data flows in one direction:

```
Screen → Provider → ProductRepository → ProductApiService → ApiClient (http)
                                      ↘ ProductCacheService (shared_preferences)
```

- **Screens** only display state. **Providers** hold it.
- **ProductRepository** tries the network first and falls back to saved data.
- **ApiClient** turns every failure into an `ApiException`, so nothing outside
  the network layer depends on the `http` package.
- **AppRouter** guards every screen. It listens to `AuthProvider`, so signing in
  or out changes the screen without navigation code in the widgets.
- **Tokens** are kept in the Keychain (iOS) or encrypted with the Keystore
  (Android), never in plain preferences.

### Where to change things

| Change | File |
| --- | --- |
| Colours, light and dark | `lib/core/constants/app_colors.dart` |
| Fonts and text sizes | `lib/core/constants/app_text_styles.dart` |
| Text shown to users | `lib/core/constants/app_strings.dart` |
| Endpoints, page size, timeouts | `lib/core/constants/api_constants.dart` |
| Base URLs and app name per environment | `lib/app/app_config.dart` |
| Category icons | `lib/features/products/widgets/category_icons.dart` |

## Assumptions

- `price` is the list price and `discountPercentage` is taken off it, which is
  how DummyJSON's cart endpoint calculates `discountedTotal`.
- The API doesn't state a currency or units. Amounts are shown in rupees as they
  are, without conversion (change the symbol in `lib/core/utils/formatters.dart`).
  Weight and dimensions are shown without a unit.
- The products API is public, so guests see the same catalogue as users.
- The cart is stored on the device because DummyJSON's `/carts/add` only
  simulates adding and keeps nothing. There is no checkout.
- The minimum order quantity is shown in the cart but not enforced, since some
  products have a minimum that is higher than their stock.
- Sorting and the price range use the price after discount, the one on screen.
  The API can only sort by list price and has no price filter, so the app
  downloads all matching products and sorts and filters them itself.
- The API can't search inside a category, so when both are used the app fetches
  every search match and narrows them by category itself.
- Offline, an image appears only if it was loaded before.

## References

- [Dribbble](https://dribbble.com): reference for the UI design and screens.
- [Claude](https://claude.com): AI assistant used, under my direction, for
  coding and testing the app.
- [DummyJSON](https://dummyjson.com/docs): API and documentation.
