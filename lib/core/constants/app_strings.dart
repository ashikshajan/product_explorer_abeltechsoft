abstract final class AppStrings {
  static const String appName = 'Product Explorer';

  // Common
  static const String retry = 'Retry';
  static const String backToProducts = 'Back to products';
  static const String loading = 'Loading';

  // Splash and login
  static const String tagline = 'Find something you will like';
  static const String loginTitle = 'Welcome';
  static const String loginSubtitle = 'Sign in, or look around as a guest.';
  static const String username = 'Username';
  static const String password = 'Password';
  static const String showPassword = 'Show password';
  static const String hidePassword = 'Hide password';
  static const String usernameRequired = 'Enter your username';
  static const String passwordRequired = 'Enter your password';
  static const String signIn = 'Sign in';
  static const String continueAsGuest = 'Continue as guest';

  // Profile
  static const String profileTitle = 'Profile';
  static const String guestName = 'Guest';
  static const String guestMessage =
      'You are browsing as a guest. Sign in to see your profile.';
  static const String email = 'Email';
  static const String phone = 'Phone';

  // Settings
  static const String settingsTitle = 'Settings';
  static const String appearance = 'Appearance';
  static const String themeSystem = 'Use device setting';
  static const String themeLight = 'Light';
  static const String themeDark = 'Dark';
  static const String account = 'Account';
  static const String logOut = 'Log out';
  static const String logOutQuestion = 'Log out?';
  static const String logOutMessage =
      'You will need your username and password to sign in again.';
  static const String cancel = 'Cancel';

  static String signedInAs(String username) => 'Signed in as $username';

  // Product listing
  static const String homeTab = 'Home';
  static const String productsTitle = 'Products';
  static const String emptyTitle = 'No products yet';
  static const String emptyMessage =
      'There is nothing to show right now. Check again in a moment.';
  static const String searchHint = 'Search products';
  static const String clearSearch = 'Clear search';
  static const String allCategories = 'All';
  static const String sortAndFilter = 'Sort and filter';
  static const String sortBy = 'Sort by';
  static const String sortStandard = 'Default';
  static const String sortPriceLowToHigh = 'Price: low to high';
  static const String sortPriceHighToLow = 'Price: high to low';
  static const String sortRatingHighToLow = 'Rating: high to low';
  static const String sortRatingLowToHigh = 'Rating: low to high';
  static const String priceRange = 'Price range';
  static const String minimumPrice = 'Minimum';
  static const String maximumPrice = 'Maximum';
  static const String invalidAmount = 'Enter an amount';
  static const String invalidPriceRange = 'Must be at least the minimum';
  static const String reset = 'Reset';
  static const String apply = 'Apply';
  static const String noMatchesTitle = 'No matching products';
  static const String noMatchesMessage =
      'Try a different search, category or price range.';
  static const String clearFilters = 'Clear filters';
  static const String loadMoreFailed = "Couldn't load more products.";

  // Product details
  static const String detailsTitle = 'Product details';
  static const String description = 'Description';
  static const String information = 'Information';
  static const String reviews = 'Reviews';
  static const String similarProducts = 'Similar products';
  static const String noReviews = 'No reviews yet.';
  static const String brand = 'Brand';
  static const String category = 'Category';
  static const String sku = 'SKU';
  static const String weight = 'Weight';
  static const String dimensions = 'Dimensions (W × H × D)';
  static const String warranty = 'Warranty';
  static const String shipping = 'Shipping';
  static const String returns = 'Returns';
  static const String minimumOrder = 'Minimum order';
  static const String inStock = 'In Stock';
  static const String outOfStock = 'Out of Stock';
  static const String anonymousReviewer = 'Anonymous';

  static String unitsAvailable(int count) => '$count available';
  static String productCount(int count) =>
      count == 1 ? '1 product' : '$count products';
  static String percentOff(int percent) => '$percent% off';
  static String reviewCount(int count) =>
      count == 1 ? '1 review' : '$count reviews';
  static String galleryImage(int index, int count) =>
      'Product image $index of $count';
  static String ratingLabel(String rating) => 'Rated $rating out of 5';

  // Cart
  static const String cartTitle = 'Cart';
  static const String add = 'Add';
  static const String addToCart = 'Add to cart';
  static const String viewCart = 'View cart';
  static const String removeFromCart = 'Remove from cart';
  static const String increaseQuantity = 'Add one more';
  static const String decreaseQuantity = 'Remove one';
  static const String allStockInCart = 'All available stock is in your cart';
  static const String clearCart = 'Clear cart';
  static const String clearCartQuestion = 'Clear cart?';
  static const String clearCartMessage =
      'All products will be removed from your cart.';
  static const String emptyCartTitle = 'Your cart is empty';
  static const String emptyCartMessage =
      'Products you add will be kept here for you.';
  static const String browseProducts = 'Browse products';
  static const String subtotal = 'Subtotal';
  static const String discount = 'Discount';
  static const String total = 'Total';

  static String buyAt(String price) => 'Buy at $price';
  static String addedToCart(String title) => '$title added to cart';
  static String removedFromCart(String title) => '$title removed';
  static String quantity(int count) => 'Quantity: $count';
  static String minimumOrderHint(int count) => 'Minimum order: $count';

  // Favourites
  static const String favouritesTitle = 'Favourites';
  static const String addToFavourites = 'Add to favourites';
  static const String removeFromFavourites = 'Remove from favourites';
  static const String addedToFavourites = 'Added to favourites';
  static const String removedFromFavourites = 'Removed from favourites';
  static const String noFavouritesTitle = 'No favourites yet';
  static const String noFavouritesMessage =
      'Tap the heart on a product to keep it here.';

  // Offline banner
  static const String offlineBanner =
      "You're offline. Showing saved product data.";
  static const String staleBanner =
      "Couldn't refresh. Showing saved product data.";

  // Errors
  static const String errorTitle = 'Something went wrong';
  static const String noConnection =
      'No internet connection. Check your network and try again.';
  static const String timeout =
      'The server took too long to respond. Please try again.';
  static const String serverError =
      'The server could not complete the request. Please try again later.';
  static const String invalidCredentials =
      'The username or password is incorrect.';
  static const String sessionExpired =
      'Your session has expired. Please sign in again.';
  static const String notFound = 'This product could not be found.';
  static const String invalidResponse =
      'The server sent data the app could not read. Please try again later.';
  static const String unknownError =
      'An unexpected error occurred. Please try again.';
  static const String pageNotFound = 'This page does not exist.';
}
