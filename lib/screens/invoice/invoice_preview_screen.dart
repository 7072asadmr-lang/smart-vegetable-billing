import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:open_filex/open_filex.dart';
import 'package:provider/provider.dart';
import 'package:share_plus/share_plus.dart';

import '../../core/utils/money.dart';
import '../../core/utils/weight.dart';
import '../../models/invoice.dart';
import '../../providers/settings_provider.dart';
import '../../services/pdf_invoice_service.dart';
import '../../services/receipt_text_service.dart';
import '../../services/share_service.dart';
import '../../widgets/app_page.dart';
import '../../widgets/totals_panel.dart';

class InvoicePreviewScreen extends StatelessWidget {
  const InvoicePreviewScreen({super.key, required this.invoice});

  final Invoice invoice;

  @override
  Widget build(BuildContext context) {
    final settings = context.watch<SettingsProvider>().shopSettings;
    final receipt = const ReceiptTextService().build(invoice, settings);
    return AppPage(
      title: 'Invoice ${invoice.invoiceNumber}',
      actions: [
        IconButton(onPressed: () => ShareService().shareText(receipt), icon: const Icon(Icons.share), tooltip: 'Share'),
        IconButton(onPressed: () => _shareWhatsApp(context, receipt, settings.whatsapp), icon: const Icon(Icons.chat), tooltip: 'WhatsApp'),
        IconButton(onPressed: () => _pdf(context), icon: const Icon(Icons.picture_as_pdf), tooltip: 'PDF'),
      ],
      child: ListView(
        children: [
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(settings.shopName, style: Theme.of(context).textTheme.titleLarge),
                  Text(settings.address),
                  Text('Phone: ${settings.phone}'),
                  const Divider(height: 24),
                  _line('Invoice', invoice.invoiceNumber),
                  _line('Date', DateFormat('dd MMM yyyy').format(invoice.createdAt)),
                  _line('Time', DateFormat('hh:mm a').format(invoice.createdAt)),
                  _line('Customer', invoice.customerName.isEmpty ? 'Walk-in Customer' : invoice.customerName),
                  if (invoice.customerPhone.isNotEmpty) _line('Mobile', invoice.customerPhone),
                ],
              ),
            ),
          ),
          const SizedBox(height: 12),
          for (final item in invoice.items)
            Card(
              child: ListTile(
                title: Text(item.productName, style: const TextStyle(fontWeight: FontWeight.w900)),
                subtitle: Text('${WeightText.format(item.quantity, unit: item.unit)} x ${Money.format(item.rate)}'),
                trailing: Text(Money.format(item.netAmount), style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 17)),
              ),
            ),
          const SizedBox(height: 12),
          TotalsPanel(subtotal: invoice.subtotal, itemDiscount: invoice.itemDiscountTotal, flatDiscount: invoice.flatDiscount, grandTotal: invoice.grandTotal),
          const SizedBox(height: 16),
          FilledButton.icon(onPressed: () => _shareWhatsApp(context, receipt, settings.whatsapp), icon: const Icon(Icons.chat), label: const Text('Share on WhatsApp')),
          const SizedBox(height: 8),
          OutlinedButton.icon(onPressed: () => _pdf(context), icon: const Icon(Icons.print), label: const Text('Save / Print PDF')),
        ],
      ),
    );
  }

  Widget _line(String label, String value) => Padding(
        padding: const EdgeInsets.symmetric(vertical: 3),
        child: Row(children: [SizedBox(width: 92, child: Text(label)), Expanded(child: Text(value, style: const TextStyle(fontWeight: FontWeight.w800)))]),
      );

  Future<void> _shareWhatsApp(BuildContext context, String receipt, String phone) async {
    final ok = await ShareService().shareWhatsApp(receipt, phone: phone);
    if (!ok && context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('WhatsApp is not available. Use normal share instead.')));
    }
  }

  Future<void> _pdf(BuildContext context) async {
    final settings = context.read<SettingsProvider>().shopSettings;
    final file = await PdfInvoiceService().generate(invoice, settings);
    if (!context.mounted) return;
    await Share.shareXFiles([XFile(file.path)], text: 'Invoice ${invoice.invoiceNumber}');
    await OpenFilex.open(file.path);
  }
}
