import 'dart:math';

import 'package:material_ui/material_ui.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_dimensions.dart';
import '../../../core/constants/app_strings.dart';
import '../../../core/widgets/app_network_image.dart';

class ProductGallery extends StatefulWidget {
  const ProductGallery({
    super.key,
    required this.images,
    required this.thumbnail,
  });

  final List<String> images;
  final String thumbnail;

  @override
  State<ProductGallery> createState() => _ProductGalleryState();
}

class _ProductGalleryState extends State<ProductGallery> {
  final PageController _controller = PageController();
  int _selected = 0;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _show(int index) => _controller.animateToPage(
    index,
    duration: const Duration(milliseconds: 250),
    curve: Curves.easeOut,
  );

  @override
  Widget build(BuildContext context) {
    final images = widget.images;
    return Column(
      children: [
        LayoutBuilder(
          builder: (context, constraints) => Container(
            height: min(constraints.maxWidth, AppDimensions.galleryMaxHeight),
            color: AppColors.imageBackground,
            child: images.isEmpty
                ? const AppNetworkImage(url: '')
                : PageView.builder(
                    controller: _controller,
                    itemCount: images.length,
                    onPageChanged: (index) => setState(() => _selected = index),
                    itemBuilder: (context, index) => Semantics(
                      image: true,
                      label: AppStrings.galleryImage(index + 1, images.length),
                      child: Padding(
                        padding: const EdgeInsets.all(AppDimensions.spaceLg),
                        child: AppNetworkImage(
                          url: images[index],
                          placeholderUrl: index == 0 ? widget.thumbnail : null,
                        ),
                      ),
                    ),
                  ),
          ),
        ),
        if (images.length > 1)
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.fromLTRB(
              AppDimensions.spaceLg,
              AppDimensions.spaceMd,
              AppDimensions.spaceLg,
              0,
            ),
            child: Row(
              spacing: AppDimensions.spaceSm,
              children: [
                for (final (index, url) in images.indexed)
                  _GalleryThumbnail(
                    url: url,
                    label: AppStrings.galleryImage(index + 1, images.length),
                    isSelected: index == _selected,
                    onTap: () => _show(index),
                  ),
              ],
            ),
          ),
      ],
    );
  }
}

class _GalleryThumbnail extends StatelessWidget {
  const _GalleryThumbnail({
    required this.url,
    required this.label,
    required this.isSelected,
    required this.onTap,
  });

  final String url;
  final String label;
  final bool isSelected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      selected: isSelected,
      label: label,
      child: GestureDetector(
        onTap: onTap,
        child: Container(
          width: AppDimensions.galleryThumbnailSize,
          height: AppDimensions.galleryThumbnailSize,
          padding: const EdgeInsets.all(AppDimensions.spaceXs),
          decoration: BoxDecoration(
            color: AppColors.imageBackground,
            borderRadius: BorderRadius.circular(AppDimensions.radiusSm),
            border: Border.all(
              color: isSelected
                  ? context.colors.primary
                  : context.colors.border,
              width: 2,
            ),
          ),
          child: AppNetworkImage(url: url),
        ),
      ),
    );
  }
}
