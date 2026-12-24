import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_strings.dart';
import '../../../core/widgets/confirm_dialog.dart';
import '../providers/auth_provider.dart';

class SessionButton extends StatelessWidget {
  const SessionButton({super.key});

  Future<void> _confirmLogOut(BuildContext context) async {
    final auth = context.read<AuthProvider>();
    final isConfirmed = await showConfirmDialog(
      context,
      title: AppStrings.logOutQuestion,
      message: AppStrings.logOutMessage,
      confirmLabel: AppStrings.logOut,
    );
    if (isConfirmed) await auth.logOut();
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    if (auth.user == null) {
      return FilledButton.icon(
        onPressed: auth.logOut,
        icon: const Icon(Icons.login),
        label: const Text(AppStrings.signIn),
      );
    }
    return OutlinedButton.icon(
      onPressed: () => _confirmLogOut(context),
      style: OutlinedButton.styleFrom(foregroundColor: context.colors.error),
      icon: const Icon(Icons.logout),
      label: const Text(AppStrings.logOut),
    );
  }
}
