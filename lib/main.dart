import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import 'app.dart';
import 'database/app_database.dart';
import 'providers/app_providers.dart';
import 'repositories/repository_bundle.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await SystemChrome.setPreferredOrientations(DeviceOrientation.values);
  final database = AppDatabase();
  await database.open();
  final repositories = RepositoryBundle(database);
  runApp(AppProviders(repositories: repositories, child: const SmartBillingApp()));
}
