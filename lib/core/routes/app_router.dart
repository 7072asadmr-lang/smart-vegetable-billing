import 'package:flutter/material.dart';

import '../../models/invoice.dart';
import '../../screens/about/about_screen.dart';
import '../../screens/billing/billing_screen.dart';
import '../../screens/customers/customers_screen.dart';
import '../../screens/history/invoice_history_screen.dart';
import '../../screens/home/home_screen.dart';
import '../../screens/invoice/invoice_preview_screen.dart';
import '../../screens/products/products_screen.dart';
import '../../screens/reports/reports_screen.dart';
import '../../screens/settings/settings_screen.dart';

class AppRoutes {
  const AppRoutes._();

  static const home = '/';
  static const billing = '/billing';
  static const history = '/history';
  static const products = '/products';
  static const reports = '/reports';
  static const settings = '/settings';
  static const customers = '/customers';
  static const about = '/about';
  static const invoicePreview = '/invoice-preview';
}

class AppRouter {
  const AppRouter._();

  static Route<dynamic> onGenerateRoute(RouteSettings settings) {
    Widget screen;
    switch (settings.name) {
      case AppRoutes.billing:
        screen = const BillingScreen();
      case AppRoutes.history:
        screen = const InvoiceHistoryScreen();
      case AppRoutes.products:
        screen = const ProductsScreen();
      case AppRoutes.reports:
        screen = const ReportsScreen();
      case AppRoutes.settings:
        screen = const SettingsScreen();
      case AppRoutes.customers:
        screen = const CustomersScreen();
      case AppRoutes.about:
        screen = const AboutScreen();
      case AppRoutes.invoicePreview:
        screen = InvoicePreviewScreen(invoice: settings.arguments! as Invoice);
      case AppRoutes.home:
      default:
        screen = const HomeScreen();
    }
    return MaterialPageRoute(builder: (_) => screen, settings: settings);
  }
}

