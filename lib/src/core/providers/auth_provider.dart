import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:pawpaw_frontend/src/core/api/api_service.dart';
import 'package:pawpaw_frontend/src/core/models/user_model.dart';
import 'package:shared_preferences/shared_preferences.dart';

// 1. Provider untuk instance ApiService
final apiServiceProvider = Provider<ApiService>((ref) => ApiService());

// 2. Provider untuk AuthStateNotifier
final authStateProvider = StateNotifierProvider<AuthStateNotifier, AuthState>((
  ref,
) {
  return AuthStateNotifier(ref.watch(apiServiceProvider));
});

// 3. Kelas untuk menampung state otentikasi
class AuthState {
  final User? user;
  final String? token;
  final bool isLoading;

  AuthState({this.user, this.token, this.isLoading = false});

  AuthState copyWith({User? user, String? token, bool? isLoading}) {
    return AuthState(
      user: user ?? this.user,
      token: token ?? this.token,
      isLoading: isLoading ?? this.isLoading,
    );
  }
}

// 4. StateNotifier untuk logika otentikasi
class AuthStateNotifier extends StateNotifier<AuthState> {
  final ApiService _apiService;

  AuthStateNotifier(this._apiService) : super(AuthState());

  Future<bool> login(String email, String password) async {
    state = state.copyWith(isLoading: true);
    try {
      final response = await _apiService.login(email, password);
      final user = User.fromJson(response.data['user']);
      final token = response.data['access_token'];

      final prefs = await SharedPreferences.getInstance();
      await prefs.setString('auth_token', token);

      state = state.copyWith(user: user, token: token, isLoading: false);
      return true;
    } catch (e) {
      state = state.copyWith(isLoading: false);
      return false;
    }
  }

  Future<void> logout() async {
    state = state.copyWith(isLoading: true);
    try {
      await _apiService.logout();
    } finally {
      final prefs = await SharedPreferences.getInstance();
      await prefs.remove('auth_token');
      state = AuthState(isLoading: false); // Reset state
    }
  }
}
