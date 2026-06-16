import 'package:shared_preferences/shared_preferences.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:uuid/uuid.dart';

/// Error returned by the `auth-otp` edge function (rate limits, locks,
/// invalid/expired codes, etc.).
class OtpException implements Exception {
  OtpException(this.message, {this.retryAfter, this.remainingAttempts});

  final String message;
  final int? retryAfter;
  final int? remainingAttempts;

  @override
  String toString() => message;
}

/// Result of a successful `/auth-otp/send` call.
class OtpSendResult {
  const OtpSendResult({required this.expiresIn, required this.resendAfter});

  final int expiresIn;
  final int resendAfter;
}

/// Client for the HRIS Supabase project's `auth-otp` edge function
/// (passwordless SMS/email OTP login).
class AuthOtpService {
  AuthOtpService._();

  static final instance = AuthOtpService._();

  static const _deviceIdKey = 'pf_device_id';

  /// Converts a PH local mobile number (e.g. "917 555 0188" or "09175550188")
  /// to the E.164 format the edge function requires (+639175550188).
  static String toE164PH(String localNumber) {
    final digits = localNumber.replaceAll(RegExp(r'\D'), '');
    final trimmed = digits.startsWith('0') ? digits.substring(1) : digits;
    return '+63$trimmed';
  }

  Future<String> _deviceId() async {
    final prefs = await SharedPreferences.getInstance();
    var id = prefs.getString(_deviceIdKey);
    if (id == null) {
      id = const Uuid().v4();
      await prefs.setString(_deviceIdKey, id);
    }
    return id;
  }

  /// Requests a 6-digit SMS OTP for [phone] (E.164).
  Future<OtpSendResult> sendOtp({required String phone}) async {
    try {
      final res = await Supabase.instance.client.functions.invoke(
        'auth-otp/send',
        body: {'phone': phone},
      );
      final data = res.data as Map<String, dynamic>;
      return OtpSendResult(
        expiresIn: data['expires_in'] as int? ?? 300,
        resendAfter: data['resend_after'] as int? ?? 60,
      );
    } on FunctionException catch (e) {
      throw _toOtpException(e);
    }
  }

  /// Verifies [token] for [phone], binds this device, and establishes a real
  /// Supabase session.
  Future<AuthResponse> verifyOtp({required String phone, required String token}) async {
    try {
      final deviceId = await _deviceId();
      final res = await Supabase.instance.client.functions.invoke(
        'auth-otp/verify',
        body: {'phone': phone, 'token': token, 'device_id': deviceId},
      );
      final data = res.data as Map<String, dynamic>;
      final refreshToken = data['refresh_token'] as String;
      return Supabase.instance.client.auth.setSession(refreshToken);
    } on FunctionException catch (e) {
      throw _toOtpException(e);
    }
  }

  /// Sends a 6-digit OTP to [email] (fallback when SMS is unavailable).
  Future<OtpSendResult> sendOtpByEmail({required String email}) async {
    try {
      final res = await Supabase.instance.client.functions.invoke(
        'auth-otp/send',
        body: {'email': email},
      );
      final data = res.data as Map<String, dynamic>;
      return OtpSendResult(
        expiresIn: data['expires_in'] as int? ?? 300,
        resendAfter: data['resend_after'] as int? ?? 60,
      );
    } on FunctionException catch (e) {
      throw _toOtpException(e);
    }
  }

  /// Verifies [token] received by email, binds this device, and establishes a
  /// Supabase session.
  Future<AuthResponse> verifyOtpByEmail({
    required String email,
    required String token,
  }) async {
    try {
      final deviceId = await _deviceId();
      final res = await Supabase.instance.client.functions.invoke(
        'auth-otp/verify',
        body: {'email': email, 'token': token, 'device_id': deviceId},
      );
      final data = res.data as Map<String, dynamic>;
      final refreshToken = data['refresh_token'] as String;
      return Supabase.instance.client.auth.setSession(refreshToken);
    } on FunctionException catch (e) {
      throw _toOtpException(e);
    }
  }

  OtpException _toOtpException(FunctionException e) {
    final details = e.details;
    if (details is Map) {
      return OtpException(
        details['error'] as String? ?? 'Something went wrong, please try again.',
        retryAfter: details['retry_after'] as int?,
        remainingAttempts: details['remaining_attempts'] as int?,
      );
    }
    return OtpException('Something went wrong, please try again.');
  }
}
