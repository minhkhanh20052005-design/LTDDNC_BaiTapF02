class ApiConstants {
  // ── Base URL ────────────────────────────────────────────────────────────────
  // Android Emulator → 10.0.2.2:3000
  // iOS Simulator   → 127.0.0.1:3000
  // Physical Device → your computer's LAN IP, e.g. 192.168.1.x:3000
  // Windows Desktop → localhost:3000
  static const String baseUrl = 'http://192.168.100.182:3000/api';

  // ── Auth Endpoints ───────────────────────────────────────────────────────────
  static const String register              = '/auth/register';
  static const String registerVerify        = '/auth/register/verify';
  static const String login                 = '/auth/login';
  static const String forgotPassword        = '/auth/forgot-password';
  static const String forgotPasswordVerify  = '/auth/forgot-password/verify';
  static const String resetPassword         = '/auth/reset-password';
  static const String me                    = '/auth/me';
}
