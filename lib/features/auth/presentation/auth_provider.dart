import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/auth_repository.dart';
import '../domain/user_model.dart';
import '../../../core/storage/secure_storage.dart';

// ── Auth state ───────────────────────────────────────────────────────────────

sealed class AuthState {
  const AuthState();
}

class AuthInitial extends AuthState {
  const AuthInitial();
}

class AuthLoading extends AuthState {
  const AuthLoading();
}

class AuthAuthenticated extends AuthState {
  final UserModel user;
  const AuthAuthenticated(this.user);
}

class AuthUnauthenticated extends AuthState {
  const AuthUnauthenticated();
}

class AuthError extends AuthState {
  final String message;
  const AuthError(this.message);
}

// ── Notifier ─────────────────────────────────────────────────────────────────

class AuthNotifier extends StateNotifier<AuthState> {
  final AuthRepository _repo;
  final SecureStorageService _storage;

  AuthNotifier(this._repo, this._storage) : super(const AuthInitial()) {
    _init();
  }

  Future<void> _init() async {
    final hasTokens = await _storage.hasTokens;
    if (!hasTokens) {
      state = const AuthUnauthenticated();
      return;
    }
    try {
      final user = await _repo.getMe();
      state = AuthAuthenticated(user);
    } catch (_) {
      await _storage.clearTokens();
      state = const AuthUnauthenticated();
    }
  }

  Future<void> login(String email, String password) async {
    state = const AuthLoading();
    try {
      await _repo.login(email: email, password: password);
      final user = await _repo.getMe();
      state = AuthAuthenticated(user);
    } on DioException catch (e) {
      state = AuthError(_parseError(e));
    } catch (_) {
      state = const AuthError('Something went wrong. Please try again.');
    }
  }

  Future<void> register(String email, String password, String fullName) async {
    state = const AuthLoading();
    try {
      final user = await _repo.register(
        email: email,
        password: password,
        fullName: fullName,
      );
      state = AuthAuthenticated(user);
    } on DioException catch (e) {
      state = AuthError(_parseError(e));
    } catch (_) {
      state = const AuthError('Something went wrong. Please try again.');
    }
  }

  Future<void> logout() async {
    await _repo.logout();
    state = const AuthUnauthenticated();
  }

  void clearError() {
    if (state is AuthError) state = const AuthUnauthenticated();
  }

  String _parseError(DioException e) {
    final data = e.response?.data;
    if (data is Map && data['detail'] != null) {
      return data['detail'].toString();
    }
    switch (e.response?.statusCode) {
      case 409:
        return 'Email already registered.';
      case 401:
        return 'Invalid email or password.';
      case 403:
        return 'Account is disabled.';
      default:
        return 'Connection error. Check your internet.';
    }
  }
}

// ── Provider ─────────────────────────────────────────────────────────────────

final authProvider = StateNotifierProvider<AuthNotifier, AuthState>((ref) {
  return AuthNotifier(
    ref.read(authRepositoryProvider),
    ref.read(secureStorageProvider),
  );
});
