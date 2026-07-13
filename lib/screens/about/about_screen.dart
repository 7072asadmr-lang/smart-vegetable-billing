import 'package:flutter/material.dart';

import '../../config/app_config.dart';
import '../../widgets/app_page.dart';

class AboutScreen extends StatelessWidget {
  const AboutScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return AppPage(
      title: 'About',
      child: ListView(
        children: [
          const Icon(Icons.eco, size: 72),
          const SizedBox(height: 12),
          Text(AppConfig.appName, textAlign: TextAlign.center, style: Theme.of(context).textTheme.titleLarge),
          const SizedBox(height: 8),
          const Text('Version 1.0.0', textAlign: TextAlign.center),
          const SizedBox(height: 20),
          const ListTile(leading: Icon(Icons.privacy_tip), title: Text('Privacy'), subtitle: Text('All billing data stays offline on this device.')),
          const ListTile(leading: Icon(Icons.description), title: Text('Terms'), subtitle: Text('Use responsibly and keep regular backups.')),
          ListTile(leading: const Icon(Icons.code), title: const Text('Open Source Licenses'), onTap: () => showLicensePage(context: context, applicationName: AppConfig.appName)),
        ],
      ),
    );
  }
}
