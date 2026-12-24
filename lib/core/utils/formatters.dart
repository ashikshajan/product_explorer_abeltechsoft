abstract final class Formatters {
  /// Only the symbol changes, prices are not converted.
  static const String currencySymbol = '₹';

  /// Indian grouping, e.g. ₹12,34,567.00
  static String price(double value) {
    final parts = value.toStringAsFixed(2).split('.');
    final whole = parts.first.replaceAllMapped(
      RegExp(r'(\d)(?=(\d{2})*\d{3}$)'),
      (match) => '${match[1]},',
    );
    return '$currencySymbol$whole.${parts.last}';
  }

  static String rating(double value) => value.toStringAsFixed(1);

  /// mobile-accessories -> Mobile Accessories
  static String slugToTitle(String slug) => slug
      .split('-')
      .where((word) => word.isNotEmpty)
      .map((word) => word[0].toUpperCase() + word.substring(1))
      .join(' ');

  static String date(DateTime value) {
    const months = [
      'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', //
      'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec',
    ];
    final local = value.toLocal();
    return '${local.day} ${months[local.month - 1]} ${local.year}';
  }
}
