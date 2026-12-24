import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../../core/constants/app_dimensions.dart';
import '../../../core/constants/app_strings.dart';
import '../../../core/widgets/section.dart';
import '../../authentication/providers/auth_provider.dart';
import '../../authentication/widgets/session_button.dart';
import '../providers/settings_provider.dart';
import '../widgets/theme_mode_selector.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final settings = context.watch<SettingsProvider>();
    final user = context.watch<AuthProvider>().user;

    return Scaffold(
      appBar: AppBar(title: const Text(AppStrings.settingsTitle)),
      body: ListView(
        padding: EdgeInsets.fromLTRB(
          AppDimensions.spaceLg,
          0,
          AppDimensions.spaceLg,
          AppDimensions.spaceLg + MediaQuery.paddingOf(context).bottom,
        ),
        children: [
          Section(
            title: AppStrings.appearance,
            child: ThemeModeSelector(
              selected: settings.themeMode,
              onSelected: settings.setThemeMode,
            ),
          ),
          Section(
            title: AppStrings.account,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  user == null
                      ? AppStrings.guestMessage
                      : AppStrings.signedInAs(user.username),
                  style: Theme.of(context).textTheme.bodyMedium,
                ),
                const SizedBox(height: AppDimensions.spaceMd),
                const SessionButton(),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
