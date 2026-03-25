import '../services/api_service.dart';
import '../models/user_model.dart';
import '../../core/constants/api_constants.dart';

/// Result wrapper for repo calls
class AuthResult {
  final bool success;
  final String message;
  final dynamic data;

  const AuthResult({
    required this.success,
    required this.message,
    this.data,
  });
}

/// Single source of truth for all auth operations.
class AuthRepository {
  // ── Register ─────────────────────────────────────────────────────────────
  static Future<AuthResult> register({
    required String fullName,
    required String email,
    required String password,
  }) async {
    final res = await ApiService.post(ApiConstants.register, {
      'full_name': fullName,
      'email': email,
      'password': password,
    });
    return AuthResult(
      success: res['success'] == true,
      message: res['message'] ?? 'Lỗi không xác định',
    );
  }

  // ── Register Verify ───────────────────────────────────────────────────────
  static Future<AuthResult> registerVerify({
    required String fullName,
    required String email,
    required String password,
    required String otp,
  }) async {
    final res = await ApiService.post(ApiConstants.registerVerify, {
      'full_name': fullName,
      'email': email,
      'password': password,
      'otp': otp,
    });
    return AuthResult(
      success: res['success'] == true,
      message: res['message'] ?? 'Lỗi không xác định',
    );
  }

  // ── Login ─────────────────────────────────────────────────────────────────
  static Future<AuthResult> login({
    required String email,
    required String password,
  }) async {
    final res = await ApiService.post(ApiConstants.login, {
      'email': email,
      'password': password,
    });

    if (res['success'] == true) {
      final token = res['data']?['token'] as String?;
      final userJson = res['data']?['user'] as Map<String, dynamic>?;
      if (token != null) await ApiService.saveToken(token);
      return AuthResult(
        success: true,
        message: res['message'] ?? 'Đăng nhập thành công',
        data: userJson != null ? UserModel.fromJson(userJson) : null,
      );
    }
    return AuthResult(
      success: false,
      message: res['message'] ?? 'Lỗi không xác định',
    );
  }

  // ── Forgot Password ───────────────────────────────────────────────────────
  static Future<AuthResult> forgotPassword({required String email}) async {
    final res = await ApiService.post(
      ApiConstants.forgotPassword,
      {'email': email},
    );
    return AuthResult(
      success: res['success'] == true,
      message: res['message'] ?? 'Lỗi không xác định',
    );
  }

  // ── Forgot Password Verify ────────────────────────────────────────────────
  static Future<AuthResult> forgotPasswordVerify({
    required String email,
    required String otp,
  }) async {
    final res = await ApiService.post(ApiConstants.forgotPasswordVerify, {
      'email': email,
      'otp': otp,
    });
    return AuthResult(
      success: res['success'] == true,
      message: res['message'] ?? 'Lỗi không xác định',
      data: res['data']?['resetToken'],
    );
  }

  // ── Reset Password ────────────────────────────────────────────────────────
  static Future<AuthResult> resetPassword({
    required String resetToken,
    required String newPassword,
  }) async {
    final res = await ApiService.post(ApiConstants.resetPassword, {
      'resetToken': resetToken,
      'newPassword': newPassword,
    });
    return AuthResult(
      success: res['success'] == true,
      message: res['message'] ?? 'Lỗi không xác định',
    );
  }

  // ── Logout ────────────────────────────────────────────────────────────────
  static Future<void> logout() async {
    await ApiService.deleteToken();
  }
}
