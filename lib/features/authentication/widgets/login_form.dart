import 'package:material_ui/material_ui.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_dimensions.dart';
import '../../../core/constants/app_strings.dart';
import '../../../core/widgets/loading_button.dart';

class LoginForm extends StatefulWidget {
  const LoginForm({
    super.key,
    required this.isLoading,
    required this.errorMessage,
    required this.onSubmit,
  });

  final bool isLoading;
  final String? errorMessage;
  final void Function(String username, String password) onSubmit;

  @override
  State<LoginForm> createState() => _LoginFormState();
}

class _LoginFormState extends State<LoginForm> {
  final _formKey = GlobalKey<FormState>();
  final _username = TextEditingController();
  final _password = TextEditingController();
  bool _isPasswordVisible = false;

  @override
  void dispose() {
    _username.dispose();
    _password.dispose();
    super.dispose();
  }

  void _submit() {
    if (widget.isLoading || !_formKey.currentState!.validate()) return;
    FocusScope.of(context).unfocus();
    // Password is not trimmed, spaces may be part of it.
    widget.onSubmit(_username.text.trim(), _password.text);
  }

  @override
  Widget build(BuildContext context) {
    final errorMessage = widget.errorMessage;
    return Form(
      key: _formKey,
      child: AutofillGroup(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: AppDimensions.spaceLg,
          children: [
            TextFormField(
              controller: _username,
              enabled: !widget.isLoading,
              autocorrect: false,
              textInputAction: TextInputAction.next,
              autofillHints: const [AutofillHints.username],
              decoration: const InputDecoration(
                labelText: AppStrings.username,
                floatingLabelBehavior: FloatingLabelBehavior.never,
                prefixIcon: Icon(Icons.person_outline),
              ),
              validator: (value) => (value ?? '').trim().isEmpty
                  ? AppStrings.usernameRequired
                  : null,
            ),
            TextFormField(
              controller: _password,
              enabled: !widget.isLoading,
              obscureText: !_isPasswordVisible,
              textInputAction: TextInputAction.done,
              autofillHints: const [AutofillHints.password],
              onFieldSubmitted: (_) => _submit(),
              decoration: InputDecoration(
                labelText: AppStrings.password,
                floatingLabelBehavior: FloatingLabelBehavior.never,
                prefixIcon: const Icon(Icons.lock_outline),
                suffixIcon: IconButton(
                  icon: Icon(
                    _isPasswordVisible
                        ? Icons.visibility_off_outlined
                        : Icons.visibility_outlined,
                  ),
                  tooltip: _isPasswordVisible
                      ? AppStrings.hidePassword
                      : AppStrings.showPassword,
                  onPressed: () =>
                      setState(() => _isPasswordVisible = !_isPasswordVisible),
                ),
              ),
              validator: (value) =>
                  (value ?? '').isEmpty ? AppStrings.passwordRequired : null,
            ),
            if (errorMessage != null)
              Semantics(
                liveRegion: true,
                child: Text(
                  errorMessage,
                  style: Theme.of(context).textTheme.bodyMedium
                      ?.copyWith(color: context.colors.error),
                ),
              ),
            LoadingButton(
              label: AppStrings.signIn,
              isLoading: widget.isLoading,
              onPressed: _submit,
            ),
          ],
        ),
      ),
    );
  }
}
