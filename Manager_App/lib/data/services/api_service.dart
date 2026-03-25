import 'dart:convert';
import 'dart:async';
import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import '../../core/constants/api_constants.dart';

/// HTTP client with JWT token management via SharedPreferences.
class ApiService {
  static const _tokenKey = 'auth_token';

  // ── Token management ─────────────────────────────────────────────────────
  static Future<void> saveToken(String token) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_tokenKey, token);
  }

  static Future<String?> getToken() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_tokenKey);
  }

  static Future<void> deleteToken() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_tokenKey);
  }

  // ── HTTP helpers ──────────────────────────────────────────────────────────
  static Future<Map<String, String>> _headers({bool auth = false}) async {
    final headers = <String, String>{
      'Content-Type': 'application/json',
      'Bypass-Tunnel-Reminder': 'true',
    };
    if (auth) {
      final token = await getToken();
      if (token != null) headers['Authorization'] = 'Bearer $token';
    }
    return headers;
  }

  static Map<String, dynamic> _parse(http.Response response) {
    debugPrint('[API] ${response.request?.method} ${response.request?.url} → ${response.statusCode}');
    debugPrint('[API] Body: ${response.body}');
    try {
      final decoded = jsonDecode(response.body);
      if (decoded is Map<String, dynamic>) return decoded;
      return {'success': false, 'message': 'Phản hồi không hợp lệ từ server'};
    } catch (e) {
      debugPrint('[API] Parse error: $e');
      return {'success': false, 'message': 'Lỗi phân tích dữ liệu server'};
    }
  }

  // ── Public methods ────────────────────────────────────────────────────────
  static Future<Map<String, dynamic>> post(
    String endpoint,
    Map<String, dynamic> body, {
    bool auth = false,
  }) async {
    try {
      final url = Uri.parse('${ApiConstants.baseUrl}$endpoint');
      final headers = await _headers(auth: auth);
      debugPrint('[API] POST $url');
      final response = await http
          .post(url, headers: headers, body: jsonEncode(body))
          .timeout(const Duration(seconds: 30)); // tăng lên 30 giây
      return _parse(response);
    } on TimeoutException {
      return {'success': false, 'message': 'Kết nối hết thời gian (30s). Kiểm tra backend còn chạy không nhé!'};
    } on SocketException catch (e) {
      return {'success': false, 'message': 'Không thể kết nối server: ${e.message}'};
    } catch (e) {
      return {'success': false, 'message': 'Lỗi kết nối: $e'};
    }
  }

  static Future<Map<String, dynamic>> get(
    String endpoint, {
    bool auth = false,
  }) async {
    try {
      final url = Uri.parse('${ApiConstants.baseUrl}$endpoint');
      final headers = await _headers(auth: auth);
      debugPrint('[API] GET $url');
      final response = await http
          .get(url, headers: headers)
          .timeout(const Duration(seconds: 30));
      return _parse(response);
    } on TimeoutException {
      return {'success': false, 'message': 'Kết nối hết thời gian. Kiểm tra backend còn chạy không nhé!'};
    } on SocketException catch (e) {
      return {'success': false, 'message': 'Không thể kết nối server: ${e.message}'};
    } catch (e) {
      return {'success': false, 'message': 'Lỗi kết nối: $e'};
    }
  }
}
