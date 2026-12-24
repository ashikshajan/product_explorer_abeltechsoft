abstract final class ApiConstants {
  static const String products = '/products';
  static const String searchProducts = '$products/search';
  static const String categories = '$products/categories';
  static String productById(int id) => '$products/$id';
  static String productsByCategory(String slug) => '$products/category/$slug';

  static const String login = '/auth/login';
  static const String currentUser = '/auth/me';
  static const String refreshToken = '/auth/refresh';

  // Query parameters
  static const String limit = 'limit';
  static const String skip = 'skip';
  static const String searchQuery = 'q';

  static const int pageSize = 20;

  /// Next page is loaded when this many products are left to show.
  static const int loadMoreBefore = 14;

  /// limit=0 returns everything
  static const int noLimit = 0;

  static const Map<String, String> defaultHeaders = {
    'Accept': 'application/json',
  };

  static const Duration requestTimeout = Duration(seconds: 15);
}
