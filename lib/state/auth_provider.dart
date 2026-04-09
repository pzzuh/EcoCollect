import 'package:ecocollect/services/api_service.dart';
import 'package:ecocollect/services/prefs_store.dart';
import 'package:ecocollect/state/settings_provider.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class AuthState {
  const AuthState({
    this.username,
    this.role,
    this.isAuthenticated = false,
    this.isLoading = true,
    this.errorMessage,
  });

  final String? username;
  final String? role;
  final bool isAuthenticated;
  final bool isLoading;
  final String? errorMessage;

  AuthState copyWith({
    String? username,
    String? role,
    bool? isAuthenticated,
    bool? isLoading,
    String? errorMessage,
  }) {
    return AuthState(
      username: username ?? this.username,
      role: role ?? this.role,
      isAuthenticated: isAuthenticated ?? this.isAuthenticated,
      isLoading: isLoading ?? this.isLoading,
      errorMessage: errorMessage,
    );
  }
}

class AuthNotifier extends StateNotifier<AuthState> {
  AuthNotifier(this._store, this._api) : super(const AuthState()) {
    _loadSession();
  }

  final PrefsStore _store;
  final ApiService _api;

  Future<void> _loadSession() async {
    final data = await _store.readJson('ecocollect.auth');
    if (data != null && data['isAuthenticated'] == true) {
      state = AuthState(
        username: data['username'],
        role: data['role'],
        isAuthenticated: true,
        isLoading: false,
      );
    } else {
      state = const AuthState(isLoading: false);
    }
  }

  Future<bool> login(String username, String password) async {
    state = state.copyWith(isLoading: true, errorMessage: null);
    
    final result = await _api.login(username, password);
    
    if (result['success'] == true) {
      final data = {
        'username': username,
        'role': result['role'] ?? 'Student', // Assuming backend returns role
        'isAuthenticated': true,
      };
      
      await _store.writeJson('ecocollect.auth', data);
      
      state = AuthState(
        username: username,
        role: result['role'] ?? 'Student',
        isAuthenticated: true,
        isLoading: false,
      );
      return true;
    } else {
      state = state.copyWith(
        isLoading: false, 
        isAuthenticated: false, 
        errorMessage: result['message'] ?? 'Login failed'
      );
      return false;
    }
  }

  Future<bool> register({
    required String username,
    required String email,
    required String password,
    String? role,
  }) async {
    state = state.copyWith(isLoading: true, errorMessage: null);

    String? errorMessage;
    try {
      final result = await _api.register(
        username: username,
        email: email,
        password: password,
        role: role,
      );

      if (result['success'] == true) {
        return true;
      } else {
        errorMessage = result['message'] ?? 'Registration failed';
        state = state.copyWith(errorMessage: errorMessage);
        return false;
      }
    } catch (e) {
      errorMessage = 'Registration error: $e';
      state = state.copyWith(errorMessage: errorMessage);
      return false;
    } finally {
      state = state.copyWith(isLoading: false, errorMessage: errorMessage ?? state.errorMessage);
    }
  }

  Future<void> updateUsername(String newName) async {
    final data = {
      'username': newName,
      'isAuthenticated': true,
    };
    await _store.writeJson('ecocollect.auth', data);
    state = state.copyWith(username: newName);
  }

  Future<void> logout() async {
    state = state.copyWith(isLoading: true);
    await _store.writeJson('ecocollect.auth', {'isAuthenticated': false});
    state = const AuthState(isLoading: false, isAuthenticated: false);
  }
}

final apiServiceProvider = Provider<ApiService>((ref) => ApiService());

final authProvider = StateNotifierProvider<AuthNotifier, AuthState>((ref) {
  final store = ref.watch(prefsStoreProvider);
  final api = ref.watch(apiServiceProvider);
  return AuthNotifier(store, api);
});
