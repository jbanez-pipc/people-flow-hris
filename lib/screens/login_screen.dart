import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../services/auth_otp_service.dart';
import '../theme/app_colors.dart';
import '../theme/app_radius.dart';
import '../theme/app_text.dart';
import '../widgets/logo.dart';
import '../widgets/pf_button.dart';
import '../widgets/pf_icon.dart';

/// PH mobile-number + 6-digit OTP login flow, ported from `LoginScreen`.
class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key, required this.onDone});

  final VoidCallback onDone;

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  String _step = 'phone';
  final _phoneController = TextEditingController();
  final _otpControllers = List.generate(6, (_) => TextEditingController());
  final _otpFocusNodes = List.generate(6, (_) => FocusNode());
  bool _sending = false;
  bool _verifying = false;
  int _timer = 0;
  Timer? _ticker;
  String? _error;

  @override
  void dispose() {
    _phoneController.dispose();
    for (final c in _otpControllers) {
      c.dispose();
    }
    for (final f in _otpFocusNodes) {
      f.dispose();
    }
    _ticker?.cancel();
    super.dispose();
  }

  void _startTimer([int seconds = 60]) {
    _ticker?.cancel();
    setState(() => _timer = seconds);
    _ticker = Timer.periodic(const Duration(seconds: 1), (t) {
      if (_timer <= 1) {
        t.cancel();
        setState(() => _timer = 0);
      } else {
        setState(() => _timer--);
      }
    });
  }

  String get _e164Phone => AuthOtpService.toE164PH(_phoneController.text);

  Future<void> _sendOtp() async {
    setState(() {
      _sending = true;
      _error = null;
    });
    try {
      final result = await AuthOtpService.instance.sendOtp(phone: _e164Phone);
      if (!mounted) return;
      setState(() {
        _sending = false;
        _step = 'otp';
      });
      _startTimer(result.resendAfter);
      Future.delayed(const Duration(milliseconds: 100), () {
        if (mounted) _otpFocusNodes[0].requestFocus();
      });
    } on OtpException catch (e) {
      if (!mounted) return;
      setState(() {
        _sending = false;
        _error = e.message;
      });
    }
  }

  Future<void> _verify() async {
    setState(() {
      _verifying = true;
      _error = null;
    });
    try {
      final token = _otpControllers.map((c) => c.text).join();
      await AuthOtpService.instance.verifyOtp(phone: _e164Phone, token: token);
      if (!mounted) return;
      widget.onDone();
    } on OtpException catch (e) {
      if (!mounted) return;
      setState(() {
        _verifying = false;
        _error = e.message;
      });
    }
  }

  bool get _filled => _otpControllers.every((c) => c.text.isNotEmpty);
  bool get _validPhone => _phoneController.text.replaceAll(RegExp(r'\D'), '').length >= 10;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(24, 8, 24, 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Visibility(
            visible: _step == 'otp',
            maintainState: true,
            maintainAnimation: true,
            maintainSize: true,
            child: GestureDetector(
              onTap: () => setState(() => _step = 'phone'),
              child: Container(
                width: 40,
                height: 40,
                decoration: const BoxDecoration(color: AppColors.bg2, shape: BoxShape.circle),
                alignment: Alignment.center,
                child: const PfIcon('chevronLeft', size: 22, weight: 2.2),
              ),
            ),
          ),
          const SizedBox(height: 22),
          const Logo(size: 46),
          const SizedBox(height: 22),
          Expanded(
            child: SingleChildScrollView(
              child: _step == 'phone' ? _buildPhoneStep() : _buildOtpStep(),
            ),
          ),
          if (_error != null) ...[
            Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
              margin: const EdgeInsets.only(bottom: 14),
              decoration: BoxDecoration(
                color: AppColors.redSoft,
                borderRadius: BorderRadius.circular(AppRadius.md),
              ),
              child: Text(
                _error!,
                style: AppText.style(size: 13.5, weight: FontWeight.w600, color: AppColors.red, height: 1.4),
              ),
            ),
          ],
          Text(
            "By continuing you agree to PeopleFlow's Terms and Privacy Policy.",
            textAlign: TextAlign.center,
            style: AppText.style(size: 12.5, weight: FontWeight.w500, color: AppColors.ink4, height: 1.5),
          ),
        ],
      ),
    );
  }

  Widget _buildPhoneStep() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text('Welcome back', style: AppText.style(size: 28, weight: FontWeight.w800, letterSpacingEm: -0.03)),
        const SizedBox(height: 8),
        Text(
          "Enter your registered mobile number. We'll text you a 6-digit code.",
          style: AppText.style(size: 15.5, weight: FontWeight.w500, color: AppColors.ink3, height: 1.5),
        ),
        const SizedBox(height: 28),
        Text('Mobile number', style: AppText.style(size: 13, weight: FontWeight.w700, color: AppColors.ink2)),
        const SizedBox(height: 8),
        Container(
          height: 58,
          padding: const EdgeInsets.symmetric(horizontal: 16),
          decoration: BoxDecoration(
            color: AppColors.bg2,
            borderRadius: BorderRadius.circular(AppRadius.md),
            border: Border.all(color: AppColors.line, width: 1.5),
          ),
          child: Row(
            children: [
              Text('🇵🇭 +63', style: AppText.style(size: 16, weight: FontWeight.w700)),
              const SizedBox(width: 10),
              Container(width: 1, height: 24, color: AppColors.line2),
              const SizedBox(width: 10),
              Expanded(
                child: TextField(
                  controller: _phoneController,
                  keyboardType: TextInputType.number,
                  onChanged: (_) => setState(() {}),
                  style: AppText.style(size: 16.5, weight: FontWeight.w600),
                  decoration: InputDecoration(
                    hintText: '917 555 0188',
                    hintStyle: AppText.style(size: 16.5, weight: FontWeight.w600, color: AppColors.ink4),
                    border: InputBorder.none,
                    filled: false,
                    isCollapsed: true,
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 24),
        PfButton(label: 'Send Code', loading: _sending, disabled: !_validPhone, onPressed: _sendOtp),
      ],
    );
  }

  Widget _buildOtpStep() {
    final phoneDisplay = _phoneController.text.isEmpty ? '917 555 0188' : _phoneController.text;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text('Enter the code', style: AppText.style(size: 28, weight: FontWeight.w800, letterSpacingEm: -0.03)),
        const SizedBox(height: 8),
        RichText(
          text: TextSpan(
            style: AppText.style(size: 15.5, weight: FontWeight.w500, color: AppColors.ink3, height: 1.5),
            children: [
              const TextSpan(text: 'Sent to '),
              TextSpan(
                text: '+63 $phoneDisplay',
                style: AppText.style(size: 15.5, weight: FontWeight.w800, color: AppColors.ink),
              ),
            ],
          ),
        ),
        const SizedBox(height: 28),
        Row(
          children: List.generate(6, (i) {
            final filled = _otpControllers[i].text.isNotEmpty;
            return Expanded(
              child: Padding(
                padding: EdgeInsets.only(right: i < 5 ? 8 : 0),
                child: SizedBox(
                  height: 58,
                  child: Focus(
                    onKeyEvent: (node, event) {
                      if (event is KeyDownEvent &&
                          event.logicalKey == LogicalKeyboardKey.backspace &&
                          _otpControllers[i].text.isEmpty &&
                          i > 0) {
                        _otpFocusNodes[i - 1].requestFocus();
                      }
                      return KeyEventResult.ignored;
                    },
                    child: TextField(
                      controller: _otpControllers[i],
                      focusNode: _otpFocusNodes[i],
                      textAlign: TextAlign.center,
                      keyboardType: TextInputType.number,
                      maxLength: 1,
                      inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                      style: AppText.style(size: 24, weight: FontWeight.w800),
                      decoration: InputDecoration(
                        counterText: '',
                        filled: true,
                        fillColor: filled ? AppColors.orangeSoft : AppColors.bg2,
                        contentPadding: EdgeInsets.zero,
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(AppRadius.md),
                          borderSide: BorderSide(color: filled ? AppColors.orange : AppColors.line2, width: 1.8),
                        ),
                        enabledBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(AppRadius.md),
                          borderSide: BorderSide(color: filled ? AppColors.orange : AppColors.line2, width: 1.8),
                        ),
                        focusedBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(AppRadius.md),
                          borderSide: const BorderSide(color: AppColors.orange, width: 1.8),
                        ),
                      ),
                      onChanged: (v) {
                        setState(() {});
                        if (v.isNotEmpty && i < 5) {
                          _otpFocusNodes[i + 1].requestFocus();
                        }
                      },
                    ),
                  ),
                ),
              ),
            );
          }),
        ),
        const SizedBox(height: 18),
        Center(
          child: _timer > 0
              ? RichText(
                  text: TextSpan(
                    style: AppText.style(size: 14, weight: FontWeight.w500, color: AppColors.ink3),
                    children: [
                      const TextSpan(text: 'Resend code in '),
                      TextSpan(
                        text: '${_timer ~/ 60}:${(_timer % 60).toString().padLeft(2, '0')}',
                        style: AppText.style(size: 14, weight: FontWeight.w800, color: AppColors.ink),
                      ),
                    ],
                  ),
                )
              : GestureDetector(
                  onTap: _sendOtp,
                  child: Text('Resend code', style: AppText.style(size: 14, weight: FontWeight.w700, color: AppColors.orange)),
                ),
        ),
        const SizedBox(height: 24),
        PfButton(label: 'Verify & Continue', loading: _verifying, disabled: !_filled, onPressed: _verify),
      ],
    );
  }
}
