import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:share_plus/share_plus.dart';

import '../../core/utils/money.dart';
import '../../providers/history_provider.dart';
import '../../services/export_service.dart';
import '../../widgets/app_page.dart';
import '../../widgets/metric_tile.dart';

class ReportsScreen extends StatelessWidget {
  const ReportsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final history = context.watch<HistoryProvider>();
    final summary = history.summary;
    return AppPage(
      title: 'Reports',
      actions: [IconButton(onPressed: () => _export(context), icon: const Icon(Icons.file_download), tooltip: 'Export CSV')],
      child: RefreshIndicator(
        onRefresh: history.load,
        child: ListView(
          children: [
            GridView.count(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              crossAxisCount: MediaQuery.sizeOf(context).width > 700 ? 4 : 2,
              crossAxisSpacing: 10,
              mainAxisSpacing: 10,
              childAspectRatio: 2.2,
              children: [
                MetricTile(label: 'Total Sales', value: Money.format(summary.totalSales), icon: Icons.payments),
                MetricTile(label: 'Discount', value: Money.format(summary.totalDiscount), icon: Icons.discount),
                MetricTile(label: 'Invoices', value: '${summary.invoiceCount}', icon: Icons.receipt_long),
                MetricTile(label: 'Average', value: Money.format(summary.averageInvoice), icon: Icons.trending_up),
                MetricTile(label: 'Highest', value: Money.format(summary.highestInvoice), icon: Icons.north_east),
                MetricTile(label: 'Lowest', value: Money.format(summary.lowestInvoice), icon: Icons.south_east),
                MetricTile(label: 'Top Product', value: summary.topProduct, icon: Icons.eco),
                MetricTile(label: 'Best Customer', value: summary.bestCustomer, icon: Icons.person),
              ],
            ),
            const SizedBox(height: 18),
            SizedBox(
              height: 220,
              child: Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: BarChart(
                    BarChartData(
                      borderData: FlBorderData(show: false),
                      gridData: const FlGridData(show: true),
                      titlesData: const FlTitlesData(leftTitles: AxisTitles(sideTitles: SideTitles(showTitles: false)), topTitles: AxisTitles(sideTitles: SideTitles(showTitles: false)), rightTitles: AxisTitles(sideTitles: SideTitles(showTitles: false))),
                      barGroups: [
                        for (var i = 0; i < history.invoices.take(7).length; i++)
                          BarChartGroupData(x: i, barRods: [BarChartRodData(toY: history.invoices[i].grandTotal, color: Theme.of(context).colorScheme.primary, width: 18, borderRadius: BorderRadius.circular(4))]),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _export(BuildContext context) async {
    final file = await ExportService().invoicesCsv(context.read<HistoryProvider>().invoices);
    await Share.shareXFiles([XFile(file.path)], text: 'Invoice CSV export');
  }
}
