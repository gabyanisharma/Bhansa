import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'package:http/http.dart' as http;
import 'auth_service.dart'; // for AuthException

/// Talks to the Bhansa backend (bhansa_backend) for the OTP password reset.
class OtpService {
  // Android emulator reaches your computer at 10.0.2.2.
  // Physical phone: use your computer's local IP, e.g. http://192.168.1.5:3000
  static const String baseUrl = 'https://bhansa-backend-g569.onrender.com';
  static const Duration _timeout = Duration(seconds: 60);

  Future<Map<String, dynamic>> _post(
      String path, Map<String, dynamic> body) async {
    try {
      final res = await http
          .post(
        Uri.parse('$baseUrl$path'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode(body),
      )
          .timeout(_timeout);

      Map<String, dynamic> data = {};
      try {
        final decoded = jsonDecode(res.body);
        if (decoded is Map<String, dynamic>) data = decoded;
      } catch (_) {}

      if (res.statusCode >= 200 && res.statusCode < 300) return data;
      throw AuthException(
        data['message']?.toString() ?? 'Something went wrong. Please try again.',
      );
    } on AuthException {
      rethrow;
    } on TimeoutException {
      throw AuthException('The server took too long to respond. Please try again.');
    } on SocketException {
      throw AuthException(
          'Could not reach the server. Check your connection and that the backend is running.');
    } on http.ClientException {
      throw AuthException(
          'Could not reach the server. Check your connection and that the backend is running.');
    } catch (_) {
      throw AuthException('Something went wrong. Please try again.');
    }
  }

  /// Emails a 6-digit code. Same result whether or not the email has an account.
  Future<void> sendOtp(String email) async {
    await _post('/send-otp', {'email': email.trim()});
  }

  /// Checks the code. Returns the one-time reset token.
  Future<String> verifyOtp({required String email, required String otp}) async {
    final data = await _post('/verify-otp', {'email': email.trim(), 'otp': otp.trim()});
    final token = data['resetToken']?.toString();
    if (token == null || token.isEmpty) {
      throw AuthException('Something went wrong. Please try again.');
    }
    return token;
  }

  /// Sets the new password using the token from verifyOtp.
  Future<void> resetPassword({
    required String email,
    required String resetToken,
    required String newPassword,
  }) async {
    await _post('/reset-password', {
      'email': email.trim(),
      'resetToken': resetToken,
      'newPassword': newPassword,
    });
  }
}