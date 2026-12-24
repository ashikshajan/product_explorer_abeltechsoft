import 'package:cached_network_image/cached_network_image.dart';
import 'package:material_ui/material_ui.dart';

import '../constants/app_colors.dart';

class AppNetworkImage extends StatelessWidget {
  const AppNetworkImage({super.key, required this.url, this.placeholderUrl});

  final String url;
  final String? placeholderUrl;

  /// Replaced in tests to avoid real image requests.
  @visibleForTesting
  static ImageProvider Function(String url) providerFor =
      CachedNetworkImageProvider.new;

  @override
  Widget build(BuildContext context) {
    if (url.isEmpty) return const _BrokenImage();

    final placeholder = placeholderUrl;
    return Image(
      image: providerFor(url),
      fit: BoxFit.contain,
      width: double.infinity,
      height: double.infinity,
      excludeFromSemantics: true,
      frameBuilder: (context, child, frame, wasSynchronouslyLoaded) {
        if (frame != null || wasSynchronouslyLoaded) return child;
        return placeholder == null
            ? const SizedBox.expand()
            : AppNetworkImage(url: placeholder);
      },
      errorBuilder: (context, error, stackTrace) => placeholder == null
          ? const _BrokenImage()
          : AppNetworkImage(url: placeholder),
    );
  }
}

class _BrokenImage extends StatelessWidget {
  const _BrokenImage();

  @override
  Widget build(BuildContext context) {
    return const Center(
      child: Icon(
        Icons.image_not_supported_outlined,
        color: AppColors.onImageBackground,
      ),
    );
  }
}
