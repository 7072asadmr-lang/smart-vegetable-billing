import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../models/product.dart';
import '../../providers/product_provider.dart';
import '../../widgets/app_page.dart';
import '../../widgets/empty_state.dart';
import '../../widgets/product_pick_tile.dart';

class ProductsScreen extends StatelessWidget {
  const ProductsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<ProductProvider>();
    return AppPage(
      title: 'Products',
      actions: [IconButton(onPressed: () => _edit(context), icon: const Icon(Icons.add), tooltip: 'Add Product')],
      child: Column(
        children: [
          TextField(decoration: const InputDecoration(prefixIcon: Icon(Icons.search), hintText: 'Search products'), onChanged: provider.search),
          const SizedBox(height: 12),
          Expanded(
            child: provider.products.isEmpty
                ? const EmptyState(icon: Icons.inventory_2_outlined, title: 'No products')
                : ListView.separated(
                    itemCount: provider.products.length,
                    separatorBuilder: (_, __) => const SizedBox(height: 8),
                    itemBuilder: (context, index) {
                      final product = provider.products[index];
                      return ProductPickTile(
                        product: product,
                        onFavorite: () => provider.favorite(product),
                        onAdd: () => _edit(context, product: product),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }

  Future<void> _edit(BuildContext context, {Product? product}) async {
    final provider = context.read<ProductProvider>();
    final categories = provider.categories;
    if (categories.isEmpty) return;
    var category = categories.firstWhere((c) => c.id == product?.categoryId, orElse: () => categories.first);
    final name = TextEditingController(text: product?.name ?? '');
    final price = TextEditingController(text: product?.pricePerKg.toStringAsFixed(0) ?? '');
    final saved = await showDialog<Product>(
      context: context,
      builder: (_) => StatefulBuilder(
        builder: (context, setState) => AlertDialog(
          title: Text(product == null ? 'Add Product' : 'Edit Product'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(controller: name, decoration: const InputDecoration(labelText: 'Product Name'), autofocus: true),
              const SizedBox(height: 10),
              DropdownButtonFormField<int>(
                value: category.id,
                decoration: const InputDecoration(labelText: 'Category'),
                items: [for (final c in categories) DropdownMenuItem(value: c.id, child: Text(c.name))],
                onChanged: (value) => setState(() => category = categories.firstWhere((c) => c.id == value)),
              ),
              const SizedBox(height: 10),
              TextField(controller: price, keyboardType: TextInputType.number, decoration: const InputDecoration(labelText: 'Price Per Kg')),
            ],
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel')),
            FilledButton(
              onPressed: () {
                final value = double.tryParse(price.text.trim()) ?? -1;
                if (name.text.trim().isEmpty || value < 0) return;
                Navigator.pop(
                  context,
                  Product(
                    id: product?.id,
                    name: name.text,
                    categoryId: category.id!,
                    categoryName: category.name,
                    pricePerKg: value,
                    isFavorite: product?.isFavorite ?? false,
                    searchKeywords: name.text.toLowerCase(),
                  ),
                );
              },
              child: const Text('Save'),
            ),
          ],
        ),
      ),
    );
    if (saved != null) await provider.save(saved);
  }
}
