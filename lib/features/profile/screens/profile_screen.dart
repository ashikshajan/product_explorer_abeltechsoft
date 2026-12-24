import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_dimensions.dart';
import '../../../core/constants/app_strings.dart';
import '../../../core/routing/app_router.dart';
import '../../../core/widgets/app_network_image.dart';
import '../../../core/widgets/info_table.dart';
import '../../authentication/providers/auth_provider.dart';
import '../../authentication/widgets/session_button.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final user = context.watch<AuthProvider>().user;
    final textTheme = Theme.of(context).textTheme;
    return Scaffold(
      appBar: AppBar(title: const Text(AppStrings.profileTitle)),
      body: ListView(
        padding: EdgeInsets.fromLTRB(
          AppDimensions.spaceLg,
          AppDimensions.spaceLg,
          AppDimensions.spaceLg,
          AppDimensions.spaceLg + MediaQuery.paddingOf(context).bottom,
        ),
        children: [
          Center(child: _Avatar(imageUrl: user?.image)),
          const SizedBox(height: AppDimensions.spaceLg),
          Text(
            user?.displayName ?? AppStrings.guestName,
            style: textTheme.headlineSmall,
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: AppDimensions.spaceXs),
          Text(
            user == null ? AppStrings.guestMessage : '@${user.username}',
            style: textTheme.bodyMedium,
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: AppDimensions.spaceXl),
          if (user != null) ...[
            InfoTable(
              rows: [
                (AppStrings.username, user.username),
                (AppStrings.email, user.email),
                (AppStrings.phone, user.phone),
              ],
            ),
            const SizedBox(height: AppDimensions.spaceMd),
          ],
          Card(
            child: ListTile(
              leading: const Icon(Icons.settings_outlined),
              title: const Text(AppStrings.settingsTitle),
              trailing: const Icon(Icons.chevron_right),
              onTap: () => AppRouter.goToSettings(context),
            ),
          ),
          const SizedBox(height: AppDimensions.spaceXl),
          const SessionButton(),
        ],
      ),
    );
  }
}

class _Avatar extends StatelessWidget {
  const _Avatar({required this.imageUrl});

  final String? imageUrl;

  @override
  Widget build(BuildContext context) {
    final url = imageUrl;
    return Container(
      width: AppDimensions.avatarSize,
      height: AppDimensions.avatarSize,
      clipBehavior: Clip.antiAlias,
      decoration: const BoxDecoration(
        shape: BoxShape.circle,
        color: AppColors.imageBackground,
      ),
      child: url == null
          ? const Icon(
              Icons.person_outline,
              size: AppDimensions.avatarSize / 2,
              color: AppColors.onImageBackground,
            )
          : AppNetworkImage(url: url),
    );
  }
}
