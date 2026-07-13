import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/routes/app_router.dart';
import '../../core/utils/money.dart';
import '../../providers/history_provider.dart';
import '../../widgets/app_page.dart';
import '../../widgets/empty_state.dart';

class InvoiceHistoryScreen extends StatelessWidget {
  const InvoiceHistoryScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final history = context.watch<HistoryProvider>();
    return AppPage(
      title: 'Invoice History',
      actions: [IconButton(onPressed: history.toggleSort, icon: Icon(history.newestFirst ? Icons.south : Icons.north), tooltip: 'Sort')],
      child: Column(
        children: [
          TextField(decoration: const InputDecoration(prefixIcon: Icon(Icons.search), hintText: 'Search invoice, customer, phone, product, date'), onChanged: history.search),
          const SizedBox(height: 12),
          Expanded(
            child: history.loading
                ? const Center(child: CircularProgressIndicator())
                : history.invoices.isEmpty
                    ? const EmptyState(icon: Icons.receipt_long, title: 'No invoices yet')
                    : ListView.separated(
                        itemCount: history.invoices.length,
                        separatorBuilder: (_, __) => const SizedBox(height: 8),
                        itemBuilder: (context, index) {
                          final invoice = history.invoices[index];
                          return Dismissible(
                            key: ValueKey(invoice.id),
                            direction: DismissDirection.endToStart,
                            confirmDismiss: (_) => _confirmDelete(context),
                            onDismissed: (_) => history.delete(invoice),
                            background: Container(alignment: Alignment.centerRight, padding: const EdgeInsets.only(right: 20), color: Theme.of(context).colorScheme.error, child: const Icon(Icons.delete, color: Colors.white)),
                            child: Card(
                              child: ListTile(
                                onTap: () => Navigator.pushNamed(context, AppRoutes.invoicePreview, arguments: invoice),
                                leading: const Icon(Icons.receipt_long),
                                title: Text(invoice.invoiceNumber, style: const TextStyle(fontWeight: FontWeight.w900)),
                                subtitle: Text(invoice.customerName.isEmpty ? '${invoice.itemCount} items' : '${invoice.customerName} - ${invoice.itemCount} items'),
                                trailing: Text(Money.format(invoice.grandTotal), style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w900)),
                              ),
                            ),
                          );
                        },
                      ),
          ),
        ],
      ),
    );
  }

  Future<bool> _confirmDelete(BuildContext context) async {
    return await showDialog<bool>(
          context: context,
          builder: (_) => AlertDialog(
            title: const Text('Delete invoice?'),
            content: const Text('This keeps the app safe from accidental deletion.'),
            actions: [
              TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('Cancel')),
              FilledButton(onPressed: () => Navigator.pop(context, true), child: const Text('Delete')),
            ],
          ),
        ) ??
        false;
  }
}
