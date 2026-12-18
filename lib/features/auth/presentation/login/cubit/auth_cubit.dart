import 'dart:async';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../../core/error/error_mapper.dart';
import '../../../../../core/error/failures.dart';
import '../../../domain/usecases/get_current_user_usecase.dart';
import '../../../domain/usecases/login_usecase.dart';
import '../../../domain/usecases/logout_usecase.dart';
import '../../../domain/usecases/refresh_token_usecase.dart';
import 'auth_state.dart';

class AuthCubit extends Cubit<AuthState> {
  final LoginUseCase _loginUseCase;
  final LogoutUseCase _logoutUseCase;
  final RefreshTokenUseCase _refreshTokenUseCase;
  final GetCurrentUserUseCase _getCurrentUserUseCase;

  AuthCubit({
    required LoginUseCase loginUseCase,
    required LogoutUseCase logoutUseCase,
    required RefreshTokenUseCase refreshTokenUseCase,
    required GetCurrentUserUseCase getCurrentUserUseCase,
  }) : _loginUseCase = loginUseCase,
       _logoutUseCase = logoutUseCase,
       _refreshTokenUseCase = refreshTokenUseCase,
       _getCurrentUserUseCase = getCurrentUserUseCase,
       super(const AuthInitial());

  /// Kiểm tra phiên khi mở lại app:
  /// - Đọc nhanh phiên từ local storage để mở UI ngay (không chặn splash screen).
  /// - Nếu có refresh token -> gọi POST /auth/refresh chạy ngầm sau khi vào app.
  /// - Nếu INVALID_REFRESH_TOKEN -> tự động đưa về màn hình đăng nhập.
  /// - Nếu lỗi mạng -> giữ nguyên phiên đã lưu, AuthInterceptor sẽ tự refresh sau.
  Future<void> checkAuthStatus() async {
    try {
      final cachedUser = await _getCurrentUserUseCase();
      if (cachedUser == null ||
          cachedUser.refreshToken == null ||
          cachedUser.refreshToken!.isEmpty) {
        emit(const Unauthenticated());
        return;
      }

      emit(Authenticated(cachedUser));
      unawaited(_refreshTokenInBackground());
    } catch (_) {
      emit(const Unauthenticated());
    }
  }

  Future<void> _refreshTokenInBackground() async {
    try {
      final refreshed = await _refreshTokenUseCase();
      if (isClosed || state is! Authenticated) return;
      if (!refreshed) {
        emit(const Unauthenticated());
        return;
      }
      final updatedUser = await _getCurrentUserUseCase();
      if (isClosed || state is! Authenticated) return;
      if (updatedUser != null) {
        emit(Authenticated(updatedUser));
      }
    } on Failure {
      // Lỗi mạng tạm thời -> giữ nguyên phiên local.
    } catch (_) {
      // Bỏ qua lỗi không xác định khi refresh ngầm.
    }
  }

  Future<void> login(String username, String password) async {
    if (username.trim().isEmpty || password.isEmpty) {
      emit(
        const Unauthenticated(
          errorMessage: 'Vui lòng nhập đầy đủ tên đăng nhập và mật khẩu',
        ),
      );
      return;
    }

    emit(const AuthLoading());
    try {
      final user = await _loginUseCase(
        username: username.trim(),
        password: password,
      );
      emit(Authenticated(user));
    } catch (e) {
      final failure = e is Failure ? e : ErrorMapper.map(e);
      emit(Unauthenticated(errorMessage: failure.message, failure: failure));
    }
  }

  /// Đăng xuất khi phiên làm việc hết hạn (được gọi từ Dio Interceptor)
  Future<void> forceLogout({String? reason}) async {
    await _logoutUseCase(callRemote: false);
    emit(Unauthenticated(errorMessage: reason));
  }

  Future<void> logout() async {
    await _logoutUseCase(callRemote: true);
    emit(const Unauthenticated());
  }
}
