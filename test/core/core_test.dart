import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:product_explorer_abeltechsoft/app/app_config.dart';
import 'package:product_explorer_abeltechsoft/core/constants/api_constants.dart';
import 'package:product_explorer_abeltechsoft/core/network/api_exception.dart';
import 'package:product_explorer_abeltechsoft/core/utils/formatters.dart';

import '../helpers/fake_api.dart';
import '../helpers/test_setup.dart';

void main() {
  test('only production hides the logs', () {
    expect(AppConfigurations.dev.enableLogs, isTrue);
    expect(AppConfigurations.staging.enableLogs, isTrue);
    expect(AppConfigurations.production.enableLogs, isFalse);
  });

  group('Formatters', () {
    test('price', () {
      expect(Formatters.price(8.943), '₹8.94');
      expect(Formatters.price(999), '₹999.00');
      expect(Formatters.price(30917.19), '₹30,917.19');
      expect(Formatters.price(123456), '₹1,23,456.00');
      expect(Formatters.price(1234567.5), '₹12,34,567.50');
    });

    test('slugToTitle', () {
      expect(
        Formatters.slugToTitle('mobile-accessories'),
        'Mobile Accessories',
      );
      expect(Formatters.slugToTitle(''), '');
    });
  });

  group('ApiClient', () {
    late FakeApi api;
    setUp(() => api = FakeApi());

    Future<Object?> request() =>
        createClient(api).get('/products/1', parser: (json) => json);

    Matcher failsWith(ApiErrorType type) =>
        throwsA(isA<ApiException>().having((e) => e.type, 'type', type));

    test('returns the parsed body', () async {
      expect(await request(), containsPair('title', 'Product 1'));
      expect(api.requests.single.toString(), 'https://api.test/products/1');
    });

    test('maps HTTP errors', () async {
      api.errorStatus = 500;
      await expectLater(request(), failsWith(ApiErrorType.server));
      api.errorStatus = 404;
      await expectLater(request(), failsWith(ApiErrorType.notFound));
    });

    test('maps an unexpected body', () async {
      hideLogs();
      api.rawBody = '[]';
      await expectLater(request(), failsWith(ApiErrorType.invalidResponse));
    });

    test('maps connection problems', () async {
      api.isOffline = true;
      await expectLater(request(), failsWith(ApiErrorType.noConnection));
    });

    // testWidgets lets us move the clock forward.
    testWidgets('gives up on a server that never answers', (tester) async {
      api.gate = Completer<void>().future;
      final expectation = expectLater(
        request(),
        failsWith(ApiErrorType.timeout),
      );
      await tester.pump(ApiConstants.requestTimeout);
      await expectation;
    });

    test('reads special characters without a charset header', () async {
      api.products = [productJson(1, title: 'Crème brûlée ₹')];
      expect(await request(), containsPair('title', 'Crème brûlée ₹'));
    });
  });
}
