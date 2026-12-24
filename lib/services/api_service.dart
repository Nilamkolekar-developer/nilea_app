import 'dart:convert';
import 'dart:typed_data';
import 'package:http/http.dart' as http;
import 'package:intl/intl.dart';
import 'package:jewellery_app/models/coupon_model.dart';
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

/// All calls to the Nila server.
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

  /// Returns the account. Fails with 401 if the login is no longer valid.
  static Future<Map<String, dynamic>> checkLogin() async {
    final result = await _send('GET', ApiUrls.me);
    return result['user'] as Map<String, dynamic>;
  }

  /// Managers and delivery people. Only for the admin.
  static Future<List<dynamic>> getTeam() async {
    final result = await _send('GET', ApiUrls.team);
    return result['team'] as List;
  }

  /// The person needs an account. The role "customer" takes the access away.
  static Future<void> setRole(String email, String role) =>
      _send('PUT', ApiUrls.team, body: {'email': email, 'role': role});

  static Future<void> setTeamName(int id, String name) =>
      _send('PUT', ApiUrls.teamName(id), body: {'name': name});

  /// Orders that were given to the delivery person who is signed in.
  static Future<List<dynamic>> getDeliveries() async {
    final result = await _send('GET', ApiUrls.deliveries);
    return result['deliveries'] as List;
  }

  /// [status] is the one the delivery person sees now.
  static Future<void> finishDelivery(int id, String status) =>
      _send('PUT', ApiUrls.deliveryDone(id), body: {'status': status});

  /// [rider] is the account of a delivery person, or 0 for nobody.
  static Future<void> setOrderRider(int id, int rider) =>
      _send('PUT', ApiUrls.orderRider(id), body: {'rider': rider});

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

  /// [stockBefore] is the number the admin saw. The server needs it if a piece
  /// was sold while the form was open.
  static Future<void> updateProduct(ProductModel product, int? stockBefore) =>
      _send(
        'PUT',
        ApiUrls.product(product.id),
        body: {...product.toJson(), 'stockBefore': stockBefore},
      );

  /// Each item has "id", "stock" and "stockBefore".
  static Future<void> setStock(List<Map<String, dynamic>> items) =>
      _send('PUT', ApiUrls.stock, body: {'items': items});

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

  /// Fails with a message for the customer if the code cannot be used.
  static Future<Map<String, dynamic>> checkCoupon(String code) =>
      _send('POST', ApiUrls.checkCoupon, body: {'code': code});

  /// The offers of the customer who is signed in.
  static Future<Map<String, dynamic>> getRewards() =>
      _send('GET', ApiUrls.myCoupons);

  static Future<List<dynamic>> getCoupons() async {
    final result = await _send('GET', ApiUrls.coupons);
    return result['coupons'] as List;
  }

  static Future<void> saveCoupon(CouponModel coupon) =>
      _send('POST', ApiUrls.coupons, body: coupon.toJson());

  static Future<void> deleteCoupon(String code) =>
      _send('DELETE', ApiUrls.coupon(code));

  /// Returns "id", "total" and "payNow". An order with "payNow" is confirmed
  /// only after the payment.
  static Future<Map<String, dynamic>> placeOrder(Map<String, dynamic> order) =>
      _send('POST', ApiUrls.orders, body: order);

  /// Returns "url" of the payment page, "paid" and "test". [key] is the one
  /// the order was placed with.
  static Future<Map<String, dynamic>> startPayment(int id, String key) =>
      _send('POST', ApiUrls.payOrder(id), body: {'key': key});

  static Future<bool> isPaid(int id, String key) async {
    final result =
        await _send('POST', ApiUrls.checkPayment(id), body: {'key': key});
    return result['paid'] as bool;
  }

  /// Drops an unpaid order, so the customer can choose another payment.
  /// Returns true if it was paid after all.
  static Future<bool> cancelPayment(int id, String key) async {
    final result =
        await _send('POST', ApiUrls.cancelPayment(id), body: {'key': key});
    return result['paid'] as bool;
  }

  /// Returns "orders" and "riders", the delivery people.
  static Future<Map<String, dynamic>> getOrders() =>
      _send('GET', ApiUrls.orders);

  /// [pickup] is only for "Pickup planned", the others only for "Shipped".
  static Future<void> setOrderStatus(
    int id,
    String status, {
    String courier = '',
    String tracking = '',
    String trackingUrl = '',
    DateTime? pickup,
  }) =>
      _send(
        'PUT',
        ApiUrls.order(id),
        body: {
          'status': status,
          'courier': courier,
          'tracking': tracking,
          'trackingUrl': trackingUrl,
          'pickup': pickup?.toUtc().toIso8601String(),
        },
      );

  /// Changes the delivery date. [note] tells the customer why.
  static Future<void> setOrderExpected(int id, DateTime day, String note) =>
      _send(
        'PUT',
        ApiUrls.orderExpected(id),
        body: {'day': DateFormat('yyyy-MM-dd').format(day), 'note': note},
      );

  static Future<void> setOrderRefunded(int id, bool refunded) => _send(
        'PUT',
        ApiUrls.orderRefunded(id),
        body: {'refunded': refunded},
      );

  /// Orders of the account that is signed in, and those with these [keys].
  static Future<List<dynamic>> getMyOrders(List<String> keys) async {
    final result =
        await _send('POST', ApiUrls.myOrders, body: {'keys': keys});
    return result['orders'] as List;
  }

  static Future<void> cancelOrder(int id, String key) =>
      _send('POST', ApiUrls.cancelOrder(id), body: {'key': key});

  static Future<void> returnOrder(int id, String key, String reason) => _send(
        'POST',
        ApiUrls.returnOrder(id),
        body: {'key': key, 'reason': reason},
      );

  /// Finds an order for the customer who placed it.
  static Future<Map<String, dynamic>> trackOrder(int id, String phone) =>
      _send('POST', ApiUrls.track, body: {'id': id, 'phone': phone});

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