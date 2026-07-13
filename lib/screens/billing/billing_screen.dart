import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../constants/app_constants.dart';
import '../../core/routes/app_router.dart';
import '../../core/utils/money.dart';
import '../../providers/billing_provider.dart';
import '../../providers/history_provider.dart';
import '../../providers/product_provider.dart';
import '../../widgets/cart_item_tile.dart';
import '../../widgets/empty_state.dart';
import '../../widgets/product_pick_tile.dart';
import '../../widgets/totals_panel.dart';

class BillingScreen extends StatefulWidget {
  const BillingScreen({super.key});

  @override
  State<BillingScreen> createState() => _BillingScreenState();
}

class _BillingScreenState extends State<BillingScreen> {
  int selectedWeight = 1000;

  @override
  Widget build(BuildContext context) {
    final billing = context.watch<BillingProvider>();
    final products = context.watch<ProductProvider>();
    return Scaffold(
      appBar: AppBar(title: const Text('Create Bill')),
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) {
            final wide = constraints.maxWidth > 840;
            final left = _leftPane(products, billing);
            final right = _rightPane(billing);
            if (wide) {
              return Row(children: [Expanded(child: left), const VerticalDivider(width: 1), SizedBox(width: 420, child: right)]);
            }
            return Column(children: [Expanded(child: left), SizedBox(height: 320, child: right)]);
          },
        ),
      ),
    );
  }

  Widget _leftPane(ProductProvider products, BillingProvider billing) {
    return Padding(
      padding: const EdgeInsets.all(12),
      child: Column(
        children: [
          Row(
            children: [
              Expanded(child: TextField(decoration: const InputDecoration(prefixIcon: Icon(Icons.person), hintText: 'Customer Name Optional'), controller: billing.customerName)),
              const SizedBox(width: 8),
              Expanded(child: TextField(decoration: const InputDecoration(prefixIcon: Icon(Icons.phone), hintText: 'Mobile Optional'), keyboardType: TextInputType.phone, controller: billing.customerPhone)),
            ],
          ),
          const SizedBox(height: 10),
          TextField(
            decoration: const InputDecoration(prefixIcon: Icon(Icons.search), hintText: 'Search product'),
            onChanged: products.search,
          ),
          const SizedBox(height: 10),
          SizedBox(
            height: 46,
            child: ListView(
              scrollDirection: Axis.horizontal,
              children: [
                ChoiceChip(label: const Text('All'), selected: products.selectedCategoryId == null, onSelected: (_) => products.filterCategory(null)),
                const SizedBox(width: 8),
                for (final category in products.categories) ...[
                  ChoiceChip(label: Text(category.name), selected: products.selectedCategoryId == category.id, onSelected: (_) => products.filterCategory(category.id)),
                  const SizedBox(width: 8),
                ],
              ],
            ),
          ),
          SizedBox(
            height: 46,
            child: ListView(
              scrollDirection: Axis.horizontal,
              children: [
                for (final weight in AppConstants.quickWeights) ...[
                  ChoiceChip(label: Text(weight >= 1000 ? '${(weight / 1000).toStringAsFixed(2).replaceFirst(RegExp(r'\.?0+$'), '')}kg' : '${weight}g'), selected: selectedWeight == weight, onSelected: (_) => setState(() => selectedWeight = weight)),
                  const SizedBox(width: 8),
                ],
              ],
            ),
          ),
          const SizedBox(height: 6),
          Expanded(
            child: products.loading
                ? const Center(child: CircularProgressIndicator())
                : products.products.isEmpty
                    ? const EmptyState(icon: Icons.search_off, title: 'No products found')
                    : ListView.separated(
                        itemCount: products.products.length,
                        separatorBuilder: (_, __) => const SizedBox(height: 8),
                        itemBuilder: (context, index) {
                          final product = products.products[index];
                          return ProductPickTile(
                            product: product,
                            onFavorite: () => products.favorite(product),
                            onAdd: () => billing.addProduct(product, quantity: selectedWeight),
                          );
                        },
                      ),
          ),
        ],
      ),
    );
  }

  Widget _rightPane(BillingProvider billing) {
    return Padding(
      padding: const EdgeInsets.all(12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text('Selected Products', style: Theme.of(context).textTheme.titleMedium),
          const SizedBox(height: 8),
          Expanded(
            child: billing.items.isEmpty
                ? const EmptyState(icon: Icons.shopping_basket_outlined, title: 'Tap products to add')
                : ListView.separated(
                    itemCount: billing.items.length,
                    separatorBuilder: (_, __) => const SizedBox(height: 8),
                    itemBuilder: (context, index) {
                      final item = billing.items[index];
                      return CartItemTile(
                        item: item,
                        onQuantity: (value) => billing.updateQuantity(item.productId, value),
                        onDiscount: (value) => billing.updateItemDiscount(item.productId, value),
                        onRemove: () => billing.removeItem(item.productId),
                      );
                    },
                  ),
          ),
          const SizedBox(height: 8),
          TextField(
            decoration: InputDecoration(prefixIcon: const Icon(Icons.discount), labelText: 'Flat Discount', suffixText: Money.format(billing.flatDiscount)),
            keyboardType: TextInputType.number,
            onChanged: (value) => billing.setFlatDiscount(double.tryParse(value) ?? 0),
          ),
          const SizedBox(height: 8),
          TotalsPanel(subtotal: billing.subtotal, itemDiscount: billing.itemDiscountTotal, flatDiscount: billing.flatDiscount, grandTotal: billing.grandTotal),
          const SizedBox(height: 8),
          FilledButton.icon(
            onPressed: billing.saving || billing.items.isEmpty ? null : () => _createInvoice(billing),
            icon: const Icon(Icons.receipt_long),
            label: Text(billing.saving ? 'Saving...' : 'Create Invoice'),
            style: FilledButton.styleFrom(backgroundColor: const Color(0xFF1B7F3A)),
          ),
        ],
      ),
    );
  }

  Future<void> _createInvoice(BillingProvider billing) async {
    try {
      final invoice = await billing.createInvoice();
      if (!mounted) return;
      await context.read<HistoryProvider>().load();
      if (!mounted) return;
      Navigator.pushReplacementNamed(context, AppRoutes.invoicePreview, arguments: invoice);
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(e.toString().replaceFirst('Exception: ', ''))));
    }
  }
}




