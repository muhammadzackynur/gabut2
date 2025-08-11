import 'package:dio/dio.dart';
import 'package:shared_preferences/shared_preferences.dart';

class ApiService {
  final Dio _dio;

  // Ganti URL ini dengan IP address lokal Anda jika testing di HP asli
  // Contoh untuk Android Emulator: 'http://10.0.2.2:8000/api/'
  static const String _baseUrl = 'http://127.0.0.1:8000/api/';

  ApiService()
    : _dio = Dio(
        BaseOptions(
          baseUrl: _baseUrl,
          receiveTimeout: const Duration(seconds: 15),
          connectTimeout: const Duration(seconds: 15),
          headers: {
            'Accept': 'application/json',
            'Content-Type': 'application/json',
          },
        ),
      ) {
    _dio.interceptors.add(
      InterceptorsWrapper(
        onRequest: (options, handler) async {
          // Ambil token dari local storage dan tambahkan ke header
          final prefs = await SharedPreferences.getInstance();
          final token = prefs.getString('auth_token');
          if (token != null) {
            options.headers['Authorization'] = 'Bearer $token';
          }
          return handler.next(options);
        },
        onError: (DioException e, handler) {
          // Anda bisa menambahkan logika untuk handle error di sini
          return handler.next(e);
        },
      ),
    );
  }

  // --- Otentikasi ---
  Future<Response> register(
    String name,
    String email,
    String password,
    String passwordConfirmation,
  ) {
    return _dio.post(
      'register',
      data: {
        'name': name,
        'email': email,
        'password': password,
        'password_confirmation': passwordConfirmation,
      },
    );
  }

  Future<Response> login(String email, String password) {
    return _dio.post('login', data: {'email': email, 'password': password});
  }

  Future<Response> logout() {
    return _dio.post('logout');
  }
}
