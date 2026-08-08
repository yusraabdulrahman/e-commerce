import 'package:flutter/material.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:provider/provider.dart';
import '../../core/widgets/empty_state_widget.dart';
import '../../core/widgets/error_state_widget.dart';
import '../../core/widgets/loading_widget.dart';
import '../../providers/cart_provider.dart';
import '../../providers/product_provider.dart';
import '../../widgets/product_card.dart';
import '../products/product_detail_screen.dart';
import 'widgets/category_chip_list.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final _searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<ProductProvider>().loadInitialData();
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  int _gridColumns(double width) {
    if (width >= 1000) return 4;
    if (width >= 700) return 3;
    return 2;
  }

  @override
  Widget build(BuildContext context) {
    final productProvider = context.watch<ProductProvider>();
    final width = MediaQuery.of(context).size.width;

    return Scaffold(
      appBar: AppBar(title: const Text('Style Store')),
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: TextField(
                controller: _searchController,
                onChanged: productProvider.updateSearchQuery,
                decoration: InputDecoration(
                  hintText: 'Search products by title',
                  prefixIcon: const Icon(Icons.search),
                  suffixIcon: productProvider.searchQuery.isNotEmpty
                      ? IconButton(
                          icon: const Icon(Icons.close),
                          onPressed: () {
                            _searchController.clear();
                            productProvider.clearSearch();
                          },
                        )
                      : null,
                ),
              ),
            ),
            const SizedBox(height: 14),
            if (productProvider.categories.isNotEmpty)
              CategoryChipList(
                categories: productProvider.categories,
                selected: productProvider.selectedCategory,
                onSelected: productProvider.selectCategory,
              ),
            const SizedBox(height: 8),
            Expanded(child: _buildBody(context, productProvider, width)),
          ],
        ),
      ),
    );
  }

  Widget _buildBody(
    BuildContext context,
    ProductProvider provider,
    double width,
  ) {
    switch (provider.status) {
      case LoadStatus.initial:
      case LoadStatus.loading:
        return const ProductGridShimmer(itemCount: 6);

      case LoadStatus.error:
        return ErrorStateWidget(
          message: provider.errorMessage ?? 'Could not load products.',
          onRetry: provider.loadInitialData,
        );

      case LoadStatus.success:
        final products = provider.visibleProducts;
        if (products.isEmpty) {
          return EmptyStateWidget(
            icon: Icons.search_off_rounded,
            title: 'No products found',
            subtitle: provider.searchQuery.isNotEmpty
                ? 'Try a different search term.'
                : 'Try a different category.',
          );
        }

        return RefreshIndicator(
          onRefresh: provider.refresh,
          child: GridView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: products.length,
            gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: _gridColumns(width),
              mainAxisSpacing: 16,
              crossAxisSpacing: 16,
              childAspectRatio: 0.65,
            ),
            itemBuilder: (context, index) {
              final product = products[index];
              return ProductCard(
                product: product,
                onTap: () => Navigator.of(context).push(
                  MaterialPageRoute(
                    builder: (_) => ProductDetailScreen(productId: product.id),
                  ),
                ),
                onAddToCart: () {
                  context.read<CartProvider>().addProduct(product);
                  Fluttertoast.showToast(msg: 'Added to cart');
                },
              );
            },
          ),
        );
    }
  }
}
