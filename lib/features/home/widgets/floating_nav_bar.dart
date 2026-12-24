import 'package:material_ui/material_ui.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_dimensions.dart';

class FloatingNavBar extends StatelessWidget {
  const FloatingNavBar({
    super.key,
    required this.selectedIndex,
    required this.onSelected,
    required this.destinations,
  });

  final int selectedIndex;
  final ValueChanged<int> onSelected;
  final List<Widget> destinations;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return SafeArea(
      top: false,
      minimum: const EdgeInsets.only(bottom: AppDimensions.spaceMd),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: AppDimensions.spaceLg),
        child: Center(
          heightFactor: 1,
          child: ConstrainedBox(
            constraints: const BoxConstraints(
              maxWidth: AppDimensions.navBarMaxWidth,
            ),
            child: Material(
              color: colors.surface,
              elevation: 8,
              shadowColor: Colors.black54,
              clipBehavior: Clip.antiAlias,
              shape: StadiumBorder(side: BorderSide(color: colors.border)),
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppDimensions.spaceSm,
                ),
                child: NavigationBar(
                  height: AppDimensions.navBarHeight,
                  backgroundColor: Colors.transparent,
                  elevation: 0,
                  selectedIndex: selectedIndex,
                  onDestinationSelected: onSelected,
                  destinations: destinations,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
