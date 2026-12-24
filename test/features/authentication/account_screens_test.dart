import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:product_explorer_abeltechsoft/core/constants/app_colors.dart';
import 'package:product_explorer_abeltechsoft/core/constants/app_strings.dart';
import 'package:product_explorer_abeltechsoft/features/authentication/screens/login_screen.dart';
import 'package:product_explorer_abeltechsoft/features/products/widgets/product_card.dart';
import 'package:product_explorer_abeltechsoft/features/splash/screens/splash_screen.dart';

import '../../helpers/fake_api.dart';
import '../../helpers/test_setup.dart';

void main() {
  late FakeApi api;

  setUp(() {
    resetStorage();
    api = FakeApi();
  });

  Future<void> logIn(WidgetTester tester, {String? password}) async {
    await tester.enterText(
      find.widgetWithText(TextFormField, AppStrings.username),
      '${FakeApi.username} ',
    );
    await tester.enterText(
      find.widgetWithText(TextFormField, AppStrings.password),
      password ?? FakeApi.password,
    );
    await tester.tap(find.text(AppStrings.signIn));
    await tester.pumpAndSettle();
  }

  Future<void> open(WidgetTester tester, String label) async {
    await tester.tap(tab(label));
    await tester.pumpAndSettle();
  }

  Future<void> openSettings(WidgetTester tester) async {
    final tile = find.text(AppStrings.settingsTitle);
    await tester.scrollUntilVisible(tile, 100);
    await tester.ensureVisible(tile);
    await tester.pumpAndSettle();
    await tester.tap(tile);
    await tester.pumpAndSettle();
  }

  group('Splash and login', () {
    testWidgets('shows the splash, then the login screen', (tester) async {
      await pumpApp(tester, api, session: null);
      expect(find.byType(SplashScreen), findsOneWidget);
      await tester.pumpAndSettle();
      expect(find.byType(LoginScreen), findsOneWidget);
      expect(api.requests, isEmpty);
    });

    testWidgets('validates empty fields without a request', (tester) async {
      await pumpApp(tester, api, session: null);
      await tester.pumpAndSettle();
      await tester.tap(find.text(AppStrings.signIn));
      await tester.pumpAndSettle();
      expect(find.text(AppStrings.usernameRequired), findsOneWidget);
      expect(find.text(AppStrings.passwordRequired), findsOneWidget);
      expect(api.authRequests, isEmpty);
    });

    testWidgets('shows a wrong password, then signs in', (tester) async {
      await pumpApp(tester, api, session: null);
      await tester.pumpAndSettle();
      await logIn(tester, password: 'wrong');
      expect(find.text(AppStrings.invalidCredentials), findsOneWidget);
      await logIn(tester);
      expect(find.byType(ProductCard), findsWidgets);
    });

    testWidgets('lets a guest in and remembers it', (tester) async {
      await pumpApp(tester, api, session: null);
      await tester.pumpAndSettle();
      await tester.tap(find.text(AppStrings.continueAsGuest));
      await tester.pumpAndSettle();
      expect(find.byType(ProductCard), findsWidgets);

      await pumpApp(tester, api, session: null);
      await tester.pumpAndSettle();
      expect(find.byType(ProductCard), findsWidgets);
    });

    testWidgets('opens the requested page after login', (tester) async {
      await pumpApp(tester, api, session: null, initialLocation: '/products/2');
      await tester.pumpAndSettle();
      expect(find.byType(LoginScreen), findsOneWidget);
      await logIn(tester);
      expect(find.text('Description of product 2'), findsOneWidget);
    });

    testWidgets('fits a small phone with large text', (tester) async {
      tester.platformDispatcher.textScaleFactorTestValue = 2;
      addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
      const size = Size(320, 568);
      await pumpApp(tester, api, session: null, size: size);
      await tester.pumpAndSettle();
      expect(find.byType(LoginScreen), findsOneWidget);

      await pumpApp(tester, api, session: userSession(), size: size);
      await tester.pumpAndSettle();
      await open(tester, AppStrings.profileTitle);
      await openSettings(tester);
      expect(find.text(AppStrings.appearance), findsOneWidget);
    });
  });

  group('Profile and logout', () {
    testWidgets('shows the user', (tester) async {
      await pumpApp(tester, api, session: userSession());
      await tester.pumpAndSettle();
      await open(tester, AppStrings.profileTitle);
      expect(find.text('Test User'), findsOneWidget);
      expect(find.text('test.user@example.com'), findsOneWidget);
      expect(find.text('+1 555 0100'), findsOneWidget);
    });

    testWidgets('logs out only after confirmation', (tester) async {
      await pumpApp(tester, api, session: userSession());
      await tester.pumpAndSettle();
      await open(tester, AppStrings.profileTitle);

      await tester.tap(find.text(AppStrings.logOut));
      await tester.pumpAndSettle();
      await tester.tap(find.text(AppStrings.cancel));
      await tester.pumpAndSettle();
      expect(find.text('Test User'), findsOneWidget);

      await tester.tap(find.text(AppStrings.logOut));
      await tester.pumpAndSettle();
      await tester.tap(find.widgetWithText(TextButton, AppStrings.logOut));
      await tester.pumpAndSettle();
      expect(find.byType(LoginScreen), findsOneWidget);

      await logIn(tester);
      expect(find.byType(ProductCard), findsWidgets);
    });

    testWidgets('offers sign-in to a guest', (tester) async {
      await pumpApp(tester, api);
      await tester.pumpAndSettle();
      await open(tester, AppStrings.profileTitle);
      expect(find.text(AppStrings.guestName), findsOneWidget);
      expect(find.text(AppStrings.logOut), findsNothing);
      await tester.tap(find.text(AppStrings.signIn));
      await tester.pumpAndSettle();
      expect(find.byType(LoginScreen), findsOneWidget);
    });

    testWidgets('explains an expired session', (tester) async {
      await pumpApp(
        tester,
        api,
        session: userSession(accessToken: 'old', refreshToken: 'old'),
      );
      await tester.pumpAndSettle();
      expect(find.byType(LoginScreen), findsOneWidget);
      expect(find.text(AppStrings.sessionExpired), findsOneWidget);
    });
  });

  group('Theme', () {
    AppColors colorsOf(WidgetTester tester) =>
        tester.element(find.byType(Scaffold).last).colors;

    testWidgets('switches to dark and remembers it', (tester) async {
      await pumpApp(tester, api, session: userSession());
      await tester.pumpAndSettle();
      expect(colorsOf(tester), AppColors.light);
      await open(tester, AppStrings.profileTitle);
      await openSettings(tester);
      await tester.tap(find.text(AppStrings.themeDark));
      await tester.pumpAndSettle();
      expect(colorsOf(tester), AppColors.dark);

      await pumpApp(tester, api, session: null);
      await tester.pumpAndSettle();
      expect(colorsOf(tester), AppColors.dark);
    });

    testWidgets('follows the device by default', (tester) async {
      tester.platformDispatcher.platformBrightnessTestValue = Brightness.dark;
      addTearDown(tester.platformDispatcher.clearPlatformBrightnessTestValue);
      await pumpApp(tester, api);
      await tester.pumpAndSettle();
      expect(colorsOf(tester), AppColors.dark);
    });
  });
}
