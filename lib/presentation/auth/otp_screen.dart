import 'dart:async';

import 'package:flutter/material.dart';
import 'package:pin_code_fields/pin_code_fields.dart';
import 'package:provider/provider.dart';

import '../../providers/auth_provider.dart';

class OtpScreen extends StatefulWidget {
  const OtpScreen({Key? key}) : super(key: key);

  @override
  State<OtpScreen> createState() => _OtpScreenState();
}

class _OtpScreenState extends State<OtpScreen> {
  final _otpController = TextEditingController();
  late Timer _timer;
  int _remainingSeconds = 300;
  bool _canResend = false;

  AuthOTPRequired? get _authOtpState {
    final state = Provider.of<AuthProvider>(context).state;
    return state is AuthOTPRequired ? state : null;
  }

  @override
  void initState() {
    super.initState();
    _startTimer();
  }

  @override
  void dispose() {
    _timer.cancel();
    _otpController.dispose();
    super.dispose();
  }

  void _startTimer() {
    _remainingSeconds = 300;
    _canResend = false;

    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (_remainingSeconds <= 1) {
        timer.cancel();
        setState(() {
          _remainingSeconds = 0;
          _canResend = true;
        });
        return;
      }

      setState(() {
        _remainingSeconds -= 1;
      });
    });
  }

  void _showMessage(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message)),
    );
  }

  String get _title {
    final state = _authOtpState;
    if (state == null) return 'OTP Verification';

    switch (state.flow) {
      case AuthOtpFlow.login:
        return 'Login OTP';
      case AuthOtpFlow.register:
        return 'Register OTP';
      case AuthOtpFlow.forgotPassword:
        return 'Forgot OTP';
    }
  }

  Future<void> _submitOtp() async {
    final state = _authOtpState;
    if (state == null) {
      _showMessage('Session OTP invalid. Silakan login ulang.');
      Navigator.pushReplacementNamed(context, '/login');
      return;
    }

    if (_otpController.text.trim().length != 6) {
      _showMessage('Masukkan kode OTP 6 digit');
      return;
    }

    final authProvider = Provider.of<AuthProvider>(context, listen: false);

    if (state.flow == AuthOtpFlow.login) {
      final result = await authProvider.verifyLoginOTP(state.destination, _otpController.text.trim());
      if (result.success) {
        Navigator.pushNamedAndRemoveUntil(context, '/', (route) => false);
        return;
      }
      _showMessage(result.error ?? 'Verifikasi OTP gagal');
      return;
    }

    if (state.flow == AuthOtpFlow.register) {
      final result = await authProvider.verifyRegisterOTP(state.destination, _otpController.text.trim());
      if (result.success) {
        Navigator.pushNamedAndRemoveUntil(context, '/', (route) => false);
        return;
      }
      _showMessage(result.error ?? 'Verifikasi OTP gagal');
      return;
    }

    if (state.flow == AuthOtpFlow.forgotPassword) {
      final result = await authProvider.verifyForgotOTP(state.destination, _otpController.text.trim());
      if (result.success) {
        Navigator.pushReplacementNamed(context, '/reset-password', arguments: result.data);
        return;
      }
      _showMessage(result.error ?? 'Verifikasi OTP gagal');
      return;
    }
  }

  Future<void> _resendOtp() async {
    final state = _authOtpState;
    if (state == null) {
      _showMessage('Session OTP invalid. Silakan ulangi proses.');
      return;
    }

    setState(() {
      _canResend = false;
    });
    _startTimer();

    final authProvider = Provider.of<AuthProvider>(context, listen: false);
    final result = await authProvider.resendOtp();

    if (!result.success) {
      _showMessage(result.error ?? 'Gagal mengirim ulang OTP');
    }
  }

  @override
  Widget build(BuildContext context) {
    final state = _authOtpState;
    final authState = Provider.of<AuthProvider>(context).state;
    final isLoading = authState is AuthLoading;

    return Scaffold(
      appBar: AppBar(title: Text(_title)),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: state == null
            ? const Center(child: Text('Session OTP invalid. Silakan mulai ulang.'))
            : Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const SizedBox(height: 24),
                  Text(
                    'Kode OTP dikirim ke: ${state.destination}',
                    style: const TextStyle(fontSize: 16),
                  ),
                  const SizedBox(height: 16),
                  PinCodeTextField(
                    appContext: context,
                    length: 6,
                    controller: _otpController,
                    onChanged: (_) async {
                      if (_otpController.text.trim().length == 6) {
                        await _submitOtp();
                      }
                    },
                    autoDisposeControllers: false,
                    keyboardType: TextInputType.number,
                    pinTheme: PinTheme(
                      shape: PinCodeFieldShape.box,
                      borderRadius: BorderRadius.circular(8),
                      fieldHeight: 48,
                      fieldWidth: 40,
                    ),
                  ),
                  const SizedBox(height: 16),
                  Text(
                    'Waktu tersisa: ${_remainingSeconds ~/ 60}:${(_remainingSeconds % 60).toString().padLeft(2, '0')}',
                    style: const TextStyle(fontSize: 14),
                  ),
                  const SizedBox(height: 24),
                  ElevatedButton(
                    onPressed: isLoading ? null : _submitOtp,
                    child: isLoading
                        ? const SizedBox(
                            width: 20,
                            height: 20,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          )
                        : const Text('Verifikasi OTP'),
                  ),
                  const SizedBox(height: 12),
                  TextButton(
                    onPressed: _canResend ? _resendOtp : null,
                    child: const Text('Kirim ulang OTP'),
                  ),
                ],
              ),
      ),
    );
  }
}
