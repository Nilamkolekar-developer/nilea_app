import 'dart:convert';
import 'dart:typed_data';
import 'package:http/http.dart' as http;
import 'package:jewellery_app/models/product_model.dart';
import 'package:jewellery_app/utils/app_urls.dart';

class ApiException implements Exception {
  const ApiException(this.message, {this.statusCode});

  final String message;
  final int? statusCode;

  bool get needsLogin => statusCode == 401;

  @override
  String toString() => message;
}

/// All calls to the NILEA server.
class ApiService {
  static const _timeout = Duration(seconds: 30);

  /// Set after login. The server needs it for every admin change.
  static String? token;

  static Future<Map<String, dynamic>> login(String email, String password) =>
      _send('POST', ApiUrls.login, body: {'email': email, 'password': password});

  static Future<Map<String, dynamic>> register(
    String name,
    String email,
    String password,
  ) =>
      _send(
        'POST',
        ApiUrls.register,
        body: {'name': name, 'email': email, 'password': password},
      );

  /// Fails with 401 if the saved login is no longer valid.
  static Future<void> checkLogin() => _send('GET', ApiUrls.me);

  static Future<Map<String, dynamic>> getStore() => _send('GET', ApiUrls.store);

  /// Uploads a photo and returns its file name on the server.
  static Future<String> uploadImage(Uint8List bytes) async {
    final result = await _send('POST', ApiUrls.images, bytes: bytes);
    return result['image'] as String;
  }

  static Future<void> setHeroImage(int index, String image) =>
      _send('PUT', ApiUrls.hero(index), body: {'image': image});

  static Future<void> setCategoryImage(String name, String image) =>
      _send('PUT', ApiUrls.category(name), body: {'image': image});

  static Future<void> addProduct(ProductModel product) =>
      _send('POST', ApiUrls.products, body: product.toJson());

  static Future<void> updateProduct(ProductModel product) =>
      _send('PUT', ApiUrls.product(product.id), body: product.toJson());

  static Future<void> deleteProduct(int id) =>
      _send('DELETE', ApiUrls.product(id));

  static Future<List<dynamic>> getWaitingReviews() async {
    final result = await _send('GET', ApiUrls.waitingReviews);
    return result['reviews'] as List;
  }

  static Future<void> addReview({
    required String name,
    required String city,
    required int rating,
    required String text,
  }) =>
      _send(
        'POST',
        ApiUrls.reviews,
        body: {'name': name, 'city': city, 'rating': rating, 'text': text},
      );

  static Future<void> approveReview(int id) =>
      _send('PUT', ApiUrls.approveReview(id));

  static Future<void> deleteReview(int id) =>
      _send('DELETE', ApiUrls.review(id));

  /// Returns the order number.
  static Future<int> placeOrder(Map<String, dynamic> order) async {
    final result = await _send('POST', ApiUrls.orders, body: order);
    return result['id'] as int;
  }

  static Future<List<dynamic>> getOrders() async {
    final result = await _send('GET', ApiUrls.orders);
    return result['orders'] as List;
  }

  static Future<void> setOrderStatus(int id, String status) =>
      _send('PUT', ApiUrls.order(id), body: {'status': status});

  static Future<void> setOrderPaid(int id, bool paid) =>
      _send('PUT', ApiUrls.orderPaid(id), body: {'paid': paid});

  /// Returns the street, city and pincode of a map location.
  static Future<Map<String, dynamic>> findAddress(double lat, double lng) =>
      _send('GET', ApiUrls.address(lat, lng));

  static Future<Map<String, dynamic>> _send(
    String method,
    String url, {
    Map<String, dynamic>? body,
    Uint8List? bytes,
  }) async {
    final request = http.Request(method, Uri.parse(url));
    if (token != null) request.headers['Authorization'] = 'Bearer $token';
    if (body != null) {
      request.headers['Content-Type'] = 'application/json';
      request.bodyBytes = utf8.encode(jsonEncode(body));
    } else if (bytes != null) {
      request.headers['Content-Type'] = 'application/octet-stream';
      request.bodyBytes = bytes;
    }

    final int statusCode;
    final String text;
    try {
      final response =
          await request.send().then(http.Response.fromStream).timeout(_timeout);
      statusCode = response.statusCode;
      text = utf8.decode(response.bodyBytes);
    } catch (_) {
      throw const ApiException('Cannot reach the server. Is it running?');
    }

    Object? data;
    try {
      data = jsonDecode(text);
    } on FormatException {
      data = null;
    }

    if (statusCode != 200) {
      final detail = data is Map ? data['detail'] : null;
      throw ApiException(
        detail is String ? detail : 'Something went wrong ($statusCode)',
        statusCode: statusCode,
      );
    }
    if (data is! Map<String, dynamic>) {
      throw const ApiException('The server sent an unexpected reply');
    }
    return data;
  }
}