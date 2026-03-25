import 'dart:async';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:pin_code_fields/pin_code_fields.dart';
import '../../data/repositories/auth_repository.dart';
import 'login_screen.dart';
import 'reset_password_screen.dart';

enum OtpType { register, forgot }

class OtpScreen extends StatefulWidget {
  final String email;
  final OtpType otpType;
  // For register flow
  final String? fullName;
  final String? password;

  const OtpScreen({
    super.key,
    required this.email,
    required this.otpType,
    this.fullName,
    this.password,
  });

  @override
  State<OtpScreen> createState() => _OtpScreenState();
}

class _OtpScreenState extends State<OtpScreen> {
  final TextEditingController _otpController = TextEditingController();
  bool _isLoading = false;
  bool _canResend = false;
  int _countdown = 60;
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _startCountdown();
  }

  @override
  void dispose() {
    _timer?.cancel();
    _otpController.dispose();
    super.dispose();
  }

  void _startCountdown() {
    setState(() {
      _canResend = false;
      _countdown = 60;
    });
    _timer?.cancel();
    _timer = Timer.periodic(const Duration(seconds: 1), (t) {
      if (_countdown == 0) {
        t.cancel();
        setState(() => _canResend = true);
      } else {
        setState(() => _countdown--);
      }
    });
  }

  Future<void> _handleVerify() async {
    final otp = _otpController.text.trim();
    if (otp.length != 6) {
      _showError('Vui lòng nhập đủ 6 chữ số');
      return;
    }
    FocusScope.of(context).unfocus(); // Đóng bàn phím ngay
    setState(() => _isLoading = true);

    AuthResult result;
    if (widget.otpType == OtpType.register) {
      result = await AuthRepository.registerVerify(
        fullName: widget.fullName!,
        email: widget.email,
        password: widget.password!,
        otp: otp,
      );
    } else {
      result = await AuthRepository.forgotPasswordVerify(
        email: widget.email,
        otp: otp,
      );
    }

    if (!mounted) return;
    setState(() => _isLoading = false);

    if (result.success) {
      // Đợi chút xíu cho animation bàn phím đóng xong (tránh lỗi ngậm Navigator.push)
      await Future.delayed(const Duration(milliseconds: 150));
      if (!mounted) return;

      if (widget.otpType == OtpType.register) {
        Navigator.of(context).pushAndRemoveUntil(
          MaterialPageRoute(builder: (_) => const LoginScreen()),
          (_) => false,
        );
      } else {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) =>
                ResetPasswordScreen(resetToken: result.data as String),
          ),
        );
      }
    } else {
      _showError(result.message);
    }
  }

  Future<void> _handleResend() async {
    if (!_canResend) return;
    FocusScope.of(context).unfocus();
    setState(() => _isLoading = true);

    AuthResult result;
    if (widget.otpType == OtpType.register) {
      result = await AuthRepository.register(
        fullName: widget.fullName!,
        email: widget.email,
        password: widget.password!,
      );
    } else {
      result = await AuthRepository.forgotPassword(email: widget.email);
    }

    if (!mounted) return;
    setState(() => _isLoading = false);

    if (result.success) {
      _otpController.clear();
      _startCountdown();
      showDialog(
        context: context,
        builder: (_) => AlertDialog(
          title: const Text('Thành công'),
          content: const Text('Mã OTP mới đã được gửi.'),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Đóng'),
            ),
          ],
        ),
      );
    } else {
      _showError(result.message);
    }
  }

  void _showError(String msg) {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Thông báo'),
        content: Text(msg),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Đóng'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isRegister = widget.otpType == OtpType.register;

    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [Color(0xFF1E3C72), Color(0xFF2A5298)],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
        ),
        child: SafeArea(
          child: Column(
            children: [
              // ── Top Bar ──────────────────────────────────────────────
              Padding(
                padding:
                    const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                child: Row(
                  children: [
                    IconButton(
                      onPressed: () => Navigator.pop(context),
                      icon: const Icon(Icons.arrow_back_ios_new,
                          color: Colors.white70),
                    ),
                  ],
                ),
              ),

              // ── Icon + Title ─────────────────────────────────────────
              const SizedBox(height: 10),
              Container(
                width: 72,
                height: 72,
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.15),
                  borderRadius: BorderRadius.circular(22),
                  border: Border.all(
                      color: Colors.white.withOpacity(0.3), width: 1.5),
                ),
                child: const Icon(Icons.mail_lock_outlined,
                    size: 36, color: Colors.white),
              ),
              const SizedBox(height: 20),
              Text(
                isRegister ? 'Xác Nhận Đăng Ký' : 'Xác Nhận OTP',
                style: GoogleFonts.inter(
                    fontSize: 26,
                    fontWeight: FontWeight.w800,
                    color: Colors.white),
              ),
              const SizedBox(height: 8),
              Text(
                'Mã OTP đã gửi đến',
                style: GoogleFonts.inter(
                    fontSize: 14, color: Colors.white70),
              ),
              const SizedBox(height: 4),
              Text(
                widget.email,
                style: GoogleFonts.inter(
                    fontSize: 15,
                    fontWeight: FontWeight.w600,
                    color: Colors.white),
              ),
              const SizedBox(height: 32),

              // ── Bottom Card ──────────────────────────────────────────
              Expanded(
                child: Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 28, vertical: 34),
                  decoration: const BoxDecoration(
                    color: Colors.white,
                    borderRadius:
                        BorderRadius.vertical(top: Radius.circular(32)),
                  ),
                  child: LayoutBuilder(
                    builder: (context, constraints) {
                      final bottomInset = MediaQuery.viewInsetsOf(context).bottom;
                      return SingleChildScrollView(
                        padding: EdgeInsets.only(bottom: bottomInset),
                        child: ConstrainedBox(
                          constraints:
                              BoxConstraints(minHeight: constraints.maxHeight),
                          child: IntrinsicHeight(
                            child: Column(
                              children: [
                      Text('Nhập mã 6 chữ số',
                          style: GoogleFonts.inter(
                              fontSize: 16,
                              fontWeight: FontWeight.w600,
                              color: const Color(0xFF1E3C72))),
                      const SizedBox(height: 8),
                      Text('Mã có hiệu lực trong 5 phút',
                          style: GoogleFonts.inter(
                              fontSize: 13, color: Colors.grey[500])),
                      const SizedBox(height: 28),

                      // OTP Input
                      PinCodeTextField(
                        appContext: context,
                        length: 6,
                        controller: _otpController,
                        keyboardType: TextInputType.number,
                        animationType: AnimationType.fade,
                        pinTheme: PinTheme(
                          shape: PinCodeFieldShape.box,
                          borderRadius: BorderRadius.circular(12),
                          fieldHeight: 56,
                          fieldWidth: 46,
                          activeFillColor: Colors.white,
                          selectedFillColor:
                              const Color(0xFF1E3C72).withOpacity(0.05),
                          inactiveFillColor: Colors.grey[50]!,
                          activeColor: const Color(0xFF1E3C72),
                          selectedColor: const Color(0xFF2A5298),
                          inactiveColor: Colors.grey[300]!,
                          activeBorderWidth: 2,
                          selectedBorderWidth: 2,
                        ),
                        enableActiveFill: true,
                        onChanged: (_) {},
                        onCompleted: (_) => _handleVerify(),
                      ),
                      const SizedBox(height: 30),

                      // Verify button
                      SizedBox(
                        width: double.infinity,
                        height: 54,
                        child: ElevatedButton(
                          onPressed: _isLoading ? null : _handleVerify,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: const Color(0xFF1E3C72),
                            foregroundColor: Colors.white,
                            disabledBackgroundColor:
                                const Color(0xFF1E3C72).withOpacity(0.5),
                            shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(14)),
                            elevation: 4,
                            shadowColor:
                                const Color(0xFF1E3C72).withOpacity(0.4),
                          ),
                          child: _isLoading
                              ? const SizedBox(
                                  width: 22,
                                  height: 22,
                                  child: CircularProgressIndicator(
                                      color: Colors.white, strokeWidth: 2.5))
                              : Text(
                                  isRegister ? 'XÁC NHẬN ĐĂNG KÝ' : 'XÁC NHẬN',
                                  style: GoogleFonts.inter(
                                      fontSize: 15,
                                      fontWeight: FontWeight.w700,
                                      letterSpacing: 1.1)),
                        ),
                      ),
                      const SizedBox(height: 22),

                      // Resend row
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text('Không nhận được mã? ',
                              style: GoogleFonts.inter(
                                  color: Colors.grey[600], fontSize: 14)),
                          GestureDetector(
                            onTap: _canResend ? _handleResend : null,
                            child: Text(
                              _canResend
                                  ? 'Gửi lại'
                                  : 'Gửi lại ($_countdown s)',
                              style: GoogleFonts.inter(
                                color: _canResend
                                    ? const Color(0xFF1E3C72)
                                    : Colors.grey[400],
                                fontWeight: FontWeight.w700,
                                fontSize: 14,
                              ),
                            ),
                          ),
                        ],
                      ),
                              ],
                            ),
                          ),
                        ),
                      );
                    },
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
