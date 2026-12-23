import 'package:flutter/foundation.dart';

/// Every server address used by the app.
class ApiUrls {
  /// Set with: flutter run --dart-define=API_URL=http://192.168.1.10:8000
  static const _custom = String.fromEnvironment('API_URL');

  static final String baseUrl = _findBaseUrl();

  static String _findBaseUrl() {
    if (_custom.isNotEmpty) return _custom;
    // The released website is opened from the server itself.
    if (kIsWeb && kReleaseMode) return Uri.base.origin;
    return 'http://localhost:8090';
  }

  static String get login => '$baseUrl/api/login';
  static String get register => '$baseUrl/api/register';
  static String get me => '$baseUrl/api/me';
  static String get store => '$baseUrl/api/store';
  static String get images => '$baseUrl/api/images';
  static String get products => '$baseUrl/api/products';
  static String product(int id) => '$products/$id';
  static String hero(int index) => '$baseUrl/api/hero/$index';
  static String category(String name) =>
      '$baseUrl/api/categories/${Uri.encodeComponent(name)}';

  static String get reviews => '$baseUrl/api/reviews';
  static String get waitingReviews => '$reviews/waiting';
  static String review(int id) => '$reviews/$id';
  static String approveReview(int id) => '$reviews/$id/approve';

  static String get orders => '$baseUrl/api/orders';
  static String order(int id) => '$orders/$id';
  static String orderPaid(int id) => '$orders/$id/paid';
  static String address(double lat, double lng) =>
      '$baseUrl/api/address?lat=$lat&lng=$lng';

  /// Address of an uploaded photo.
  static String photo(String image) => '$baseUrl/images/$image';
}