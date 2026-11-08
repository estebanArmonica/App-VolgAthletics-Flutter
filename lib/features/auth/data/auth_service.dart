import 'package:dio/dio.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../../core/network/dio_client.dart';
import '../domain/models/auth_models.dart';

class AuthService {
  final Dio _dio = DioClient().dio;

  Future<LoginResponse> login(String email, String password) async {
    try {
      final response = await _dio.post('/auth/login', data: {
        'email': email,
        'password': password,
      });

      final loginResponse = LoginResponse.fromJson(response.data);

      // Guardamos el token y los datos del usuario
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString('access_token', loginResponse.token);
      await prefs.setString('user_nombre', loginResponse.user.nombre);
      await prefs.setString('user_email', loginResponse.user.email);
      
      return loginResponse;
    } on DioException catch (e) {
      if (e.response?.statusCode == 401) {
        throw Exception('Credenciales incorrectas');
      }
      throw Exception(e.response?.data['message'] ?? 'Error de conexión con el servidor');
    }
  }

  Future<void> logout() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.clear();
  }
}