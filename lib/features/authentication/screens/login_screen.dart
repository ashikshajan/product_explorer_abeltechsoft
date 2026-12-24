import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_dimensions.dart';
import '../../../core/constants/app_strings.dart';
import '../providers/auth_provider.dart';
import '../widgets/login_form.dart';

class LoginScreen extends StatelessWidget {
  const LoginScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    final textTheme = Theme.of(context).textTheme;
    return Scaffold(
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(AppDimensions.spaceXl),
            child: ConstrainedBox(
              constraints: const BoxConstraints(
                maxWidth: AppDimensions.formMaxWidth,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Icon(
                    Icons.storefront_outlined,
                    size: AppDimensions.logoSize,
                    color: context.colors.primary,
                  ),
                  const SizedBox(height: AppDimensions.spaceLg),
                  Text(
                    AppStrings.loginTitle,
                    style: textTheme.headlineSmall,
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: AppDimensions.spaceXs),
                  Text(
                    AppStrings.loginSubtitle,
                    style: textTheme.bodyMedium,
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: AppDimensions.spaceXl),
                  LoginForm(
                    isLoading: auth.isSigningIn,
                    errorMessage: auth.failure?.message,
                    onSubmit: (username, password) =>
                        auth.signIn(username: username, password: password),
                  ),
                  const SizedBox(height: AppDimensions.spaceMd),
                  OutlinedButton(
                    onPressed: auth.isSigningIn ? null : auth.continueAsGuest,
                    child: const Text(AppStrings.continueAsGuest),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
