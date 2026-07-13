import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/routes/app_router.dart';
import '../../providers/history_provider.dart';
import '../../providers/settings_provider.dart';
import '../../widgets/large_menu_button.dart';
import '../../widgets/metric_tile.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final settings = context.watch<SettingsProvider>().shopSettings;
    final summary = context.watch<HistoryProvider>().summary;
    final scheme = Theme.of(context).colorScheme;
    return Scaffold(
      appBar: AppBar(title: Text(settings.shopName)),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            children: [
              Row(
                children: [
                  Expanded(child: MetricTile(label: 'Today Sales', value: 'Rs ${summary.totalSales.round()}', icon: Icons.payments_outlined)),
                  const SizedBox(width: 10),
                  Expanded(child: MetricTile(label: 'Invoices', value: '${summary.invoiceCount}', icon: Icons.receipt_long)),
                ],
              ),
              const SizedBox(height: 16),
              Expanded(
                child: ListView(
                  children: [
                    LargeMenuButton(icon: Icons.add_shopping_cart, label: 'Create Bill', color: const Color(0xFF1B7F3A), onTap: () => Navigator.pushNamed(context, AppRoutes.billing)),
                    const SizedBox(height: 12),
                    LargeMenuButton(icon: Icons.history, label: 'Invoice History', color: scheme.tertiary, onTap: () => Navigator.pushNamed(context, AppRoutes.history)),
                    const SizedBox(height: 12),
                    LargeMenuButton(icon: Icons.inventory_2_outlined, label: 'Products', color: scheme.primary, onTap: () => Navigator.pushNamed(context, AppRoutes.products)),
                    const SizedBox(height: 12),
                    LargeMenuButton(icon: Icons.bar_chart, label: 'Reports', color: scheme.secondary, onTap: () => Navigator.pushNamed(context, AppRoutes.reports)),
                    const SizedBox(height: 12),
                    LargeMenuButton(icon: Icons.settings, label: 'Settings', color: scheme.outline, onTap: () => Navigator.pushNamed(context, AppRoutes.settings)),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
