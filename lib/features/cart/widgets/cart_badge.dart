import 'package:material_ui/material_ui.dart';

class CartBadge extends StatelessWidget {
  const CartBadge({super.key, required this.count, required this.child});

  final int count;
  final Widget child;

  @override
  Widget build(BuildContext context) =>
      Badge.count(count: count, isLabelVisible: count > 0, child: child);
}
