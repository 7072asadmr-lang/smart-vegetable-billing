import 'package:flutter/material.dart';

import '../core/utils/money.dart';
import '../core/utils/weight.dart';
import '../models/invoice_item.dart';

class CartItemTile extends StatelessWidget {
  const CartItemTile({
    super.key,
    required this.item,
    required this.onQuantity,
    required this.onDiscount,
    required this.onRemove,
  });

  final InvoiceItem item;
  final ValueChanged<int> onQuantity;
  final ValueChanged<double> onDiscount;
  final VoidCallback onRemove;

  @override
  Widget build(BuildContext context) {
    return Dismissible(
      key: ValueKey(item.productId),
      direction: DismissDirection.endToStart,
      onDismissed: (_) => onRemove(),
      background: Container(
        alignment: Alignment.centerRight,
        padding: const EdgeInsets.only(right: 20),
        color: Theme.of(context).colorScheme.error,
        child: const Icon(Icons.delete, color: Colors.white),
      ),
      child: Card(
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(child: Text(item.productName, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w900))),
                  IconButton(onPressed: onRemove, icon: const Icon(Icons.delete_outline), tooltip: 'Remove'),
                ],
              ),
              Text('${WeightText.format(item.quantity, unit: item.unit)}  x  ${Money.format(item.rate)}'),
              const SizedBox(height: 8),
              Row(
                children: [
                  IconButton.filledTonal(onPressed: () => onQuantity((item.quantity - 250).clamp(1, 999999)), icon: const Icon(Icons.remove)),
                  Expanded(
                    child: FilledButton.tonal(
                      onPressed: () => _editWeight(context),
                      child: Text(WeightText.format(item.quantity, unit: item.unit)),
                    ),
                  ),
                  IconButton.filledTonal(onPressed: () => onQuantity(item.quantity + 250), icon: const Icon(Icons.add)),
                  const SizedBox(width: 8),
                  Text(Money.format(item.netAmount), style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w900)),
                ],
              ),
              TextButton.icon(
                onPressed: () => _editDiscount(context),
                icon: const Icon(Icons.discount_outlined),
                label: Text('Item Discount ${Money.format(item.discount)}'),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _editWeight(BuildContext context) async {
    final controller = TextEditingController(text: item.quantity.toString());
    final value = await showDialog<int>(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Enter Weight / Quantity'),
        content: TextField(controller: controller, keyboardType: TextInputType.number, autofocus: true, decoration: const InputDecoration(labelText: 'Value')),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel')),
          FilledButton(onPressed: () => Navigator.pop(context, int.tryParse(controller.text.trim()) ?? item.quantity), child: const Text('Apply')),
        ],
      ),
    );
    if (value != null) onQuantity(value);
  }

  Future<void> _editDiscount(BuildContext context) async {
    final controller = TextEditingController(text: item.discount.toStringAsFixed(0));
    final value = await showDialog<double>(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Item Discount'),
        content: TextField(controller: controller, keyboardType: TextInputType.number, autofocus: true, decoration: const InputDecoration(labelText: 'Rs')),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel')),
          FilledButton(onPressed: () => Navigator.pop(context, double.tryParse(controller.text.trim()) ?? 0), child: const Text('Apply')),
        ],
      ),
    );
    if (value != null) onDiscount(value);
  }
}
