import 'package:flutter/material.dart';

import '../core/utils/money.dart';

class TotalsPanel extends StatelessWidget {
  const TotalsPanel({
    super.key,
    required this.subtotal,
    required this.itemDiscount,
    required this.flatDiscount,
    required this.grandTotal,
  });

  final double subtotal;
  final double itemDiscount;
  final double flatDiscount;
  final double grandTotal;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Card(
      color: scheme.primaryContainer,
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          children: [
            _row('Subtotal', subtotal),
            _row('Item Discount', itemDiscount),
            _row('Flat Discount', flatDiscount),
            const Divider(height: 16),
            _row('Grand Total', grandTotal, big: true),
          ],
        ),
      ),
    );
  }

  Widget _row(String label, double value, {bool big = false}) => Padding(
        padding: const EdgeInsets.symmetric(vertical: 2),
        child: Row(
          children: [
            Expanded(child: Text(label, style: TextStyle(fontSize: big ? 20 : 16, fontWeight: big ? FontWeight.w900 : FontWeight.w700))),
            Text(Money.format(value), style: TextStyle(fontSize: big ? 24 : 17, fontWeight: FontWeight.w900)),
          ],
        ),
      );
}
