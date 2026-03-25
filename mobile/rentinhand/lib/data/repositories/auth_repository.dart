import 'package:dio/dio.dart';
import '../../core/constants/api_constants.dart';
import '../../core/network/api_client.dart';
import '../models/user_model.dart';

class AuthRepository {
  final ApiClient _api = ApiClient();

  Future<UserModel> login(String email, String password) async {
    try {
      final response = await _api.dio.post(
        ApiConstants.login,
        data: {'email': email, 'password': password},
      );

      final token = response.data['token'] as String;
      await _api.setToken(token);

      return UserModel.fromJson({
        ...response.data['user'] as Map<String, dynamic>,
        'token': token,
      });
    } on DioException catch (e) {
      final msg = e.response?.data?['message'] ?? 'Login failed';
      throw Exception(msg);
    }
  }

  Future<void> logout() async {
    await _api.clearToken();
  }

  Future<bool> isLoggedIn() async {
    final token = await _api.getToken();
    return token != null && token.isNotEmpty;
  }
}
