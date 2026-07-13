import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../repositories/repository_bundle.dart';
import 'billing_provider.dart';
import 'history_provider.dart';
import 'product_provider.dart';
import 'settings_provider.dart';

class AppProviders extends StatelessWidget {
  const AppProviders({super.key, required this.repositories, required this.child});

  final RepositoryBundle repositories;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        Provider.value(value: repositories),
        ChangeNotifierProvider(create: (_) => SettingsProvider(repositories.settings)..load()),
        ChangeNotifierProvider(create: (_) => ProductProvider(repositories)..load()),
        ChangeNotifierProvider(create: (_) => HistoryProvider(repositories)..load()),
        ChangeNotifierProvider(create: (_) => BillingProvider(repositories)),
      ],
      child: child,
    );
  }
}
