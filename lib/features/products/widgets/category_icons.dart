import 'package:material_ui/material_ui.dart';

abstract final class CategoryIcons {
  static const IconData all = Icons.apps;
  static const IconData _fallback = Icons.category_outlined;

  static const Map<String, IconData> _bySlug = {
    'beauty': Icons.brush_outlined,
    'fragrances': Icons.local_florist_outlined,
    'furniture': Icons.chair_outlined,
    'groceries': Icons.local_grocery_store_outlined,
    'home-decoration': Icons.light_outlined,
    'kitchen-accessories': Icons.soup_kitchen_outlined,
    'laptops': Icons.laptop_mac_outlined,
    'mens-shirts': Icons.checkroom_outlined,
    'mens-shoes': Icons.directions_run_outlined,
    'mens-watches': Icons.watch_outlined,
    'mobile-accessories': Icons.headphones_outlined,
    'motorcycle': Icons.two_wheeler_outlined,
    'skin-care': Icons.face_retouching_natural_outlined,
    'smartphones': Icons.smartphone_outlined,
    'sports-accessories': Icons.sports_basketball_outlined,
    'sunglasses': Icons.wb_sunny_outlined,
    'tablets': Icons.tablet_mac_outlined,
    'tops': Icons.dry_cleaning_outlined,
    'vehicle': Icons.directions_car_outlined,
    'womens-bags': Icons.shopping_bag_outlined,
    'womens-dresses': Icons.woman_outlined,
    'womens-jewellery': Icons.diamond_outlined,
    'womens-shoes': Icons.directions_walk_outlined,
    'womens-watches': Icons.watch_outlined,
  };

  static IconData forSlug(String slug) => _bySlug[slug] ?? _fallback;
}
