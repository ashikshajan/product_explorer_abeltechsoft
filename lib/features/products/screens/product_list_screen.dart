import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../../core/constants/app_dimensions.dart';
import '../../../core/constants/app_strings.dart';
import '../../../core/routing/app_router.dart';
import '../../../core/widgets/message_view.dart';
import '../../../core/widgets/saved_data_banner.dart';
import '../providers/load_status.dart';
import '../providers/product_list_provider.dart';
import '../widgets/category_filter_bar.dart';
import '../widgets/listing_toolbar.dart';
import '../widgets/load_more_footer.dart';
import '../widgets/product_grid.dart';
import '../widgets/product_grid_skeleton.dart';
import '../widgets/product_search_field.dart';

class ProductListScreen extends StatelessWidget {
  const ProductListScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<ProductListProvider>();
    final failure = provider.failure;
    return Scaffold(
      appBar: AppBar(title: const Text(AppStrings.productsTitle)),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: AppDimensions.spaceLg,
            ),
            child: ProductSearchField(
              text: provider.searchText,
              onChanged: provider.updateSearch,
              onSubmitted: provider.submitSearch,
            ),
          ),
          const SizedBox(height: AppDimensions.spaceSm),
          CategoryFilterBar(
            categories: provider.categories,
            selectedSlug: provider.selectedCategory,
            isLoading: provider.isLoadingCategories,
            onSelected: provider.selectCategory,
          ),
          ListingToolbar(
            productCount: provider.totalCount,
            refinement: provider.refinement,
            onRefined: provider.refine,
          ),
          if (failure != null && provider.status != LoadStatus.error)
            SavedDataBanner(failure: failure, onRetry: provider.load),
          const Expanded(child: _ProductListContent()),
        ],
      ),
    );
  }
}

class _ProductListContent extends StatelessWidget {
  const _ProductListContent();

  @override
  Widget build(BuildContext context) {
    // Only listens to what it shows, so loading more doesn't rebuild the grid.
    final (status, products) = context.select(
      (ProductListProvider provider) => (provider.status, provider.products),
    );
    final provider = context.read<ProductListProvider>();
    return switch (status) {
      LoadStatus.loading => const ProductGridSkeleton(),
      LoadStatus.empty when provider.isFiltered => MessageView(
        icon: Icons.search_off,
        title: AppStrings.noMatchesTitle,
        message: AppStrings.noMatchesMessage,
        actionLabel: AppStrings.clearFilters,
        onAction: provider.clearFilters,
      ),
      LoadStatus.empty => MessageView(
        icon: Icons.inventory_2_outlined,
        title: AppStrings.emptyTitle,
        message: AppStrings.emptyMessage,
        onAction: provider.load,
      ),
      LoadStatus.error => MessageView.error(
        message: provider.failure?.message ?? AppStrings.unknownError,
        onAction: provider.load,
      ),
      LoadStatus.success => RefreshIndicator(
        onRefresh: provider.load,
        child: ProductGrid(
          products: products,
          onProductTap: (product) =>
              AppRouter.goToProductDetails(context, product.id),
          onEndReached: provider.loadMore,
          footer: Consumer<ProductListProvider>(
            builder: (context, provider, _) => LoadMoreFooter(
              isLoading: provider.isLoadingMore,
              hasFailed: provider.loadMoreFailure != null,
              onRetry: provider.retryLoadMore,
            ),
          ),
        ),
      ),
    };
  }
}
