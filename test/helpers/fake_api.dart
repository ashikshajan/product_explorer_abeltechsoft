import 'dart:convert';

import 'package:http/http.dart' as http;

/// In-memory DummyJSON, so tests run without a network.
class FakeApi extends http.BaseClient {
  FakeApi({int productCount = 3})
    : products = [for (var id = 1; id <= productCount; id++) productJson(id)];

  List<Map<String, dynamic>> products;

  bool isOffline = false;

  /// Fails every request with this status.
  int? errorStatus;

  /// Returned as is for every request.
  String? rawBody;

  /// Holds requests until completed.
  Future<void>? gate;

  final List<Uri> requests = [];

  final List<String> authRequests = [];

  static const String username = 'test-user';
  static const String password = 'test-password';
  String validAccessToken = 'access-1';
  String validRefreshToken = 'refresh-1';

  final List<Uri> categoryRequests = [];

  @override
  Future<http.StreamedResponse> send(http.BaseRequest request) async {
    final segments = request.url.pathSegments;
    final isCategoryList = segments.last == 'categories';
    final isAuth = segments.first == 'auth';
    if (isAuth) {
      authRequests.add(request.url.path);
    } else {
      (isCategoryList ? categoryRequests : requests).add(request.url);
    }
    // Read these before waiting, tests may change them.
    final wasOffline = isOffline;
    await gate;
    if (wasOffline) {
      // Same as the real client when offline.
      throw http.ClientException('offline', request.url);
    }

    final status = errorStatus;
    if (status != null) return _json({'message': 'error'}, status);
    final raw = rawBody;
    if (raw != null) return _response(raw, 200);

    if (isAuth) return _answerAuth(request);
    if (isCategoryList) {
      return _json([
        {'slug': 'beauty', 'name': 'Beauty'},
        {'slug': 'mobile-accessories', 'name': 'Mobile Accessories'},
      ], 200);
    }

    final isSearch = segments.last == 'search';
    if (segments.length == 2 && !isSearch) {
      final id = int.parse(segments.last);
      final match = products.where((product) => product['id'] == id);
      return match.isEmpty
          ? _json({'message': 'not found'}, 404)
          : _json(match.first, 200);
    }

    final query = request.url.queryParameters;
    final skip = int.parse(query['skip']!);
    final limit = int.parse(query['limit']!);
    final text = query['q']?.toLowerCase() ?? '';
    final matches = products.where((product) {
      if (isSearch) {
        return '${product['title']} ${product['description']}'
            .toLowerCase()
            .contains(text);
      }
      return segments.length < 3 || product['category'] == segments.last;
    });
    // 0 means no limit
    final page = matches
        .skip(skip)
        .take(limit == 0 ? matches.length : limit)
        .toList();
    return _json({
      'products': page,
      'total': matches.length,
      'skip': skip,
      'limit': page.length,
    }, 200);
  }

  http.StreamedResponse _answerAuth(http.BaseRequest request) {
    final tokens = {
      'accessToken': validAccessToken,
      'refreshToken': validRefreshToken,
    };
    switch (request.url.path) {
      case '/auth/login':
        final body = _bodyOf(request);
        return body['username'] == username && body['password'] == password
            ? _json({...userJson, ...tokens}, 200)
            : _json({'message': 'Invalid credentials'}, 400);
      case '/auth/me':
        return request.headers['Authorization'] == 'Bearer $validAccessToken'
            ? _json({...userJson, 'phone': '+1 555 0100'}, 200)
            : _json({'message': 'Token Expired!'}, 401);
      case '/auth/refresh':
        final body = _bodyOf(request);
        return body['refreshToken'] == validRefreshToken
            ? _json(tokens, 200)
            : _json({'message': 'Invalid refresh token'}, 403);
      default:
        return _json({'message': 'not found'}, 404);
    }
  }

  Map<String, dynamic> _bodyOf(http.BaseRequest request) =>
      jsonDecode((request as http.Request).body) as Map<String, dynamic>;

  http.StreamedResponse _json(Object body, int status) =>
      _response(jsonEncode(body), status);

  http.StreamedResponse _response(String body, int status) =>
      http.StreamedResponse(Stream.value(utf8.encode(body)), status);
}

const Map<String, dynamic> userJson = {
  'id': 1,
  'username': FakeApi.username,
  'email': 'test.user@example.com',
  'firstName': 'Test',
  'lastName': 'User',
  'image': 'https://example.com/avatar.png',
};

Map<String, dynamic> productJson(
  int id, {
  String? title,
  String category = 'mobile-accessories',
  int stock = 7,
  double price = 100,
  double rating = 4.26,
}) => {
  'id': id,
  'title': title ?? 'Product $id',
  'description': 'Description of product $id',
  'category': category,
  'price': price,
  'discountPercentage': 10,
  'rating': rating,
  'stock': stock,
  'tags': ['audio', 'wireless'],
  'brand': 'Acme',
  'sku': 'SKU-$id',
  'weight': 4,
  'dimensions': {'width': 1.5, 'height': 2, 'depth': 3.25},
  'warrantyInformation': '1 year warranty',
  'shippingInformation': 'Ships in 2 days',
  'availabilityStatus': 'In Stock',
  'reviews': [
    {
      'rating': 5,
      'comment': 'Great!',
      'date': '2025-04-30T09:41:02.053Z',
      'reviewerName': 'Sam Reviewer',
      'reviewerEmail': 'sam@example.com',
    },
  ],
  'returnPolicy': '30 days return policy',
  'minimumOrderQuantity': 2,
  'images': [
    'https://example.com/$id/1.webp',
    'https://example.com/$id/2.webp',
  ],
  'thumbnail': 'https://example.com/$id/thumbnail.webp',
};
