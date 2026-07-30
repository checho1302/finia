import '../../../core/network/api_client.dart';
import '../../../core/storage/secure_storage.dart';
import '../../../core/models/user_model.dart';

class AuthRepository {
  final _dio = ApiClient().dio;

  Future<Map<String, dynamic>> login(String email, String password) async {
    final res = await _dio.post('/auth/login', data: {
      'email': email,
      'password': password,
    });
    final data = res.data as Map<String, dynamic>;
    await SecureStorage.saveTokens(
      accessToken: data['accessToken'] as String,
      refreshToken: data['refreshToken'] as String,
    );
    await SecureStorage.saveUser(_sanitize(data['user']));
    return data;
  }

  Future<Map<String, dynamic>> register({
    required String email,
    required String password,
    required String fullName,
  }) async {
    final res = await _dio.post('/auth/register', data: {
      'email': email,
      'password': password,
      'fullName': fullName,
    });
    final data = res.data as Map<String, dynamic>;
    await SecureStorage.saveTokens(
      accessToken: data['accessToken'] as String,
      refreshToken: data['refreshToken'] as String,
    );
    await SecureStorage.saveUser(_sanitize(data['user']));
    return data;
  }

  Future<Map<String, dynamic>?> getCurrentUser() async {
    return SecureStorage.getUser();
  }

  Future<UserModel?> getProfile() async {
    final user = await SecureStorage.getUser();
    if (user == null) return null;
    return UserModel.fromJson(user);
  }

  Future<void> updateProfile(Map<String, dynamic> data) async {
    final res = await _dio.patch('/users/profile', data: data);
    final updated = res.data as Map<String, dynamic>;
    await SecureStorage.saveUser(_sanitize(updated));
  }

  Future<void> logout() async {
    try {
      await _dio.post('/auth/logout');
    } catch (_) {}
    await SecureStorage.clearAll();
  }

  Map<String, dynamic> _sanitize(dynamic raw) {
    final u = Map<String, dynamic>.from(raw as Map);
    return {
      'id': u['id']?.toString() ?? '',
      'email': u['email']?.toString() ?? '',
      'fullName': u['fullName']?.toString() ?? '',
      'avatarUrl': u['avatarUrl']?.toString() ?? '',
      'subscriptionPlan': u['subscriptionPlan']?.toString() ?? 'free',
      'defaultCurrency': u['defaultCurrency']?.toString() ?? 'COP',
      'locale': u['locale']?.toString() ?? 'es-CO',
    };
  }
}
