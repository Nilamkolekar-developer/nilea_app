import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import 'package:jewellery_app/models/user_model.dart';
import 'package:jewellery_app/services/api_service.dart';
import 'package:jewellery_app/utils/app_enums.dart';

class AuthController extends GetxController {
  static const _sessionKey = 'session';

  final _storage = GetStorage();

  final currentUser = Rxn<UserModel>();
  final loginError = Rxn<String>();
  final isLoading = false.obs;

  bool get isLoggedIn => currentUser.value != null;

  UserRole? get _role => currentUser.value?.role;

  /// The admin or a manager. Both can change the shop and see the orders.
  bool get isAdmin => _role == UserRole.admin || _role == UserRole.manager;

  /// Only the admin, who chooses the team.
  bool get isOwner => _role == UserRole.admin;

  bool get isDelivery => _role == UserRole.delivery;

  @override
  void onInit() {
    super.onInit();
    _restoreSession();
  }

  Future<bool> login(String email, String password) =>
      _start(() => ApiService.login(email.trim(), password));

  Future<bool> register(String name, String email, String password) =>
      _start(() => ApiService.register(name.trim(), email.trim(), password));

  void logout() {
    ApiService.token = null;
    _storage.remove(_sessionKey);
    currentUser.value = null;
  }

  Future<bool> _start(Future<Map<String, dynamic>> Function() request) async {
    if (isLoading.value) return false;
    isLoading.value = true;
    loginError.value = null;
    try {
      final session = await request();
      _useSession(session);
      await _storage.write(_sessionKey, session);
      return true;
    } on ApiException catch (e) {
      loginError.value = e.message;
      return false;
    } finally {
      isLoading.value = false;
    }
  }

  void _useSession(Map<String, dynamic> session) {
    ApiService.token = session['token'] as String;
    currentUser.value =
        UserModel.fromJson(session['user'] as Map<String, dynamic>);
  }

  /// Keeps the user signed in until they log out.
  void _restoreSession() {
    final saved = _storage.read<dynamic>(_sessionKey);
    if (saved is! Map) return;
    try {
      _useSession({
        'token': saved['token'],
        'user': Map<String, dynamic>.from(saved['user'] as Map),
      });
    } catch (_) {
      logout();
      return;
    }
    _checkSession();
  }

  /// Signs out only if the server says the login is no longer valid.
  Future<void> _checkSession() async {
    final token = ApiService.token;
    try {
      final user = await ApiService.checkLogin();
      if (ApiService.token != token) return;
      // The admin may have changed the role since the last visit.
      if (user['role'] != _role?.name) {
        final session = {'token': token, 'user': user};
        _useSession(session);
        await _storage.write(_sessionKey, session);
      }
    } on ApiException catch (e) {
      if (e.needsLogin && ApiService.token == token) logout();
    }
  }
}
