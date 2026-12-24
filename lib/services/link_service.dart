import 'package:jewellery_app/common_widgets/app_message.dart';
import 'package:jewellery_app/utils/shop_info.dart';
import 'package:url_launcher/url_launcher.dart';

/// Opens WhatsApp, Instagram, phone, email, maps and the payment page.
class LinkService {
  static Future<void> whatsapp([String message = '']) => _open(
        Uri.https('wa.me', '/91${ShopInfo.whatsapp}', {
          if (message.isNotEmpty) 'text': message,
        }),
      );

  static Future<void> instagram() =>
      _open(Uri.https('www.instagram.com', '/${ShopInfo.instagram}'));

  static Future<void> call() =>
      _open(Uri(scheme: 'tel', path: '+91${ShopInfo.phone}'));

  static Future<void> callCustomer(String phone) =>
      _open(Uri(scheme: 'tel', path: '+91$phone'));

  /// [place] is an address or "latitude,longitude".
  static Future<void> mapOf(String place) => _open(
        Uri.https('www.google.com', '/maps/search/', {
          'api': '1',
          'query': place,
        }),
      );

  static Future<void> map() => _open(
        Uri.https('www.google.com', '/maps/search/', {
          'api': '1',
          'query': ShopInfo.address,
        }),
      );

  static Future<void> email() =>
      _open(Uri(scheme: 'mailto', path: ShopInfo.email));

  static Future<void> website(String url) => _open(Uri.parse(url));

  /// The payment page of an order.
  static Future<void> payment(String url) => _open(Uri.parse(url));

  static Future<void> _open(Uri link) async {
    var opened = false;
    try {
      opened = await launchUrl(link, mode: LaunchMode.externalApplication);
    } catch (_) {
      opened = false;
    }
    if (!opened) {
      AppMessage.error('Could not open', 'Please try again.');
    }
  }
}