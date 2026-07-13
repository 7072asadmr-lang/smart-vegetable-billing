import 'package:share_plus/share_plus.dart';
import 'package:url_launcher/url_launcher.dart';

class ShareService {
  Future<void> shareText(String text) => Share.share(text);

  Future<bool> shareWhatsApp(String text, {String phone = ''}) async {
    final encoded = Uri.encodeComponent(text);
    final cleanPhone = phone.replaceAll(RegExp(r'[^0-9]'), '');
    final targets = [
      Uri.parse(cleanPhone.isEmpty ? 'whatsapp://send?text=$encoded' : 'whatsapp://send?phone=$cleanPhone&text=$encoded'),
      Uri.parse(cleanPhone.isEmpty ? 'https://wa.me/?text=$encoded' : 'https://wa.me/$cleanPhone?text=$encoded'),
    ];
    for (final uri in targets) {
      if (await canLaunchUrl(uri)) {
        return launchUrl(uri, mode: LaunchMode.externalApplication);
      }
    }
    return false;
  }
}
