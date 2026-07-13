import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/routes/app_router.dart';
import '../../models/shop_settings.dart';
import '../../providers/history_provider.dart';
import '../../providers/product_provider.dart';
import '../../providers/settings_provider.dart';
import '../../services/backup_service.dart';
import '../../widgets/app_page.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  late TextEditingController shop;
  late TextEditingController owner;
  late TextEditingController phone;
  late TextEditingController whatsapp;
  late TextEditingController address;
  late TextEditingController prefix;
  late TextEditingController footer;
  late TextEditingController thanks;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final s = context.read<SettingsProvider>().shopSettings;
    shop = TextEditingController(text: s.shopName);
    owner = TextEditingController(text: s.ownerName);
    phone = TextEditingController(text: s.phone);
    whatsapp = TextEditingController(text: s.whatsapp);
    address = TextEditingController(text: s.address);
    prefix = TextEditingController(text: s.invoicePrefix);
    footer = TextEditingController(text: s.footerMessage);
    thanks = TextEditingController(text: s.thankYouMessage);
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<SettingsProvider>();
    final settings = provider.shopSettings;
    return AppPage(
      title: 'Settings',
      child: ListView(
        children: [
          _field(shop, 'Shop Name', Icons.store),
          _field(owner, 'Owner Name', Icons.person),
          _field(phone, 'Phone Number', Icons.phone),
          _field(whatsapp, 'WhatsApp Number', Icons.chat),
          _field(address, 'Shop Address', Icons.location_on),
          _field(prefix, 'Invoice Prefix', Icons.tag),
          _field(thanks, 'Thank You Message', Icons.favorite),
          _field(footer, 'Receipt Footer', Icons.notes),
          const SizedBox(height: 10),
          DropdownButtonFormField<String>(
            value: settings.themeMode,
            decoration: const InputDecoration(prefixIcon: Icon(Icons.dark_mode), labelText: 'Theme'),
            items: const [
              DropdownMenuItem(value: 'system', child: Text('System')),
              DropdownMenuItem(value: 'light', child: Text('Light')),
              DropdownMenuItem(value: 'dark', child: Text('Dark')),
            ],
            onChanged: (value) => provider.save(settings.copyWith(themeMode: value)),
          ),
          SwitchListTile(
            value: settings.confirmBeforeDelete,
            onChanged: (value) => provider.save(settings.copyWith(confirmBeforeDelete: value)),
            title: const Text('Confirm Before Delete'),
            secondary: const Icon(Icons.security),
          ),
          const SizedBox(height: 12),
          FilledButton.icon(onPressed: () => _save(provider, settings), icon: const Icon(Icons.save), label: const Text('Save Settings')),
          const SizedBox(height: 8),
          OutlinedButton.icon(onPressed: () => _backup(context), icon: const Icon(Icons.backup), label: const Text('One Tap Backup')),
          const SizedBox(height: 8),
          OutlinedButton.icon(onPressed: () => Navigator.pushNamed(context, AppRoutes.about), icon: const Icon(Icons.info), label: const Text('About')),
        ],
      ),
    );
  }

  Widget _field(TextEditingController controller, String label, IconData icon) => Padding(
        padding: const EdgeInsets.only(bottom: 10),
        child: TextField(controller: controller, decoration: InputDecoration(prefixIcon: Icon(icon), labelText: label)),
      );

  Future<void> _save(SettingsProvider provider, ShopSettings current) async {
    await provider.save(current.copyWith(
      shopName: shop.text.trim().isEmpty ? current.shopName : shop.text.trim(),
      ownerName: owner.text.trim(),
      phone: phone.text.trim(),
      whatsapp: whatsapp.text.trim(),
      address: address.text.trim(),
      invoicePrefix: prefix.text.trim().isEmpty ? current.invoicePrefix : prefix.text.trim().toUpperCase(),
      footerMessage: footer.text.trim(),
      thankYouMessage: thanks.text.trim(),
    ));
    if (mounted) ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Settings saved')));
  }

  Future<void> _backup(BuildContext context) async {
    final invoices = context.read<HistoryProvider>().invoices.length;
    final products = context.read<ProductProvider>().products.length;
    final meta = await BackupService().backup(invoiceCount: invoices, productCount: products);
    if (context.mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Backup saved: ${meta.sizeBytes} bytes')));
  }
}
