// lib/screens/auth/otp_verification_screen.dart
import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'dart:async';
import 'login_screen.dart' show customPrimary;
import '../../widgets/success_dialog.dart';

class OtpVerificationScreen extends ConsumerStatefulWidget {
  final String verificationId;
  final String phoneNumber;

  const OtpVerificationScreen({
    super.key,
    required this.verificationId,
    required this.phoneNumber,
    this.confirmationResult,
  });

  final ConfirmationResult? confirmationResult;

  @override
  ConsumerState<OtpVerificationScreen> createState() => _OtpVerificationScreenState();
}

class _OtpVerificationScreenState extends ConsumerState<OtpVerificationScreen> {
  final _otpController = TextEditingController();
  final _formKey = GlobalKey<FormState>();

  bool _isLoading = false;
  String _errorMessage = '';
  
  // Resend Timer Logic
  int _resendSeconds = 60;
  Timer? _timer;
  bool get _canResend => _resendSeconds == 0;
  
  @override
  void initState() {
    super.initState();
    _startTimer();
  }

  void _startTimer() {
    _resendSeconds = 60;
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (_resendSeconds > 0) {
        setState(() {
          _resendSeconds--;
        });
      } else {
        _timer?.cancel();
      }
    });
  }

  @override
  void dispose() {
    _otpController.dispose();
    _timer?.cancel();
    super.dispose();
  }

  // --- Core Firebase Logic: Sign In with OTP ---
  Future<void> _verifyOtp() async {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    setState(() {
      _isLoading = true;
      _errorMessage = '';
    });

    try {
      if (widget.confirmationResult != null) {
        // Web Flow
        await widget.confirmationResult!.confirm(_otpController.text.trim());
      } else {
        // Mobile Flow
        final PhoneAuthCredential credential = PhoneAuthProvider.credential(
          verificationId: widget.verificationId,
          smsCode: _otpController.text.trim(),
        );
        await FirebaseAuth.instance.signInWithCredential(credential);
      }
      
      // 3. Success: AuthChecker in main.dart will handle navigation.
      if (mounted) {
         showSuccessDialog(
           context,
           message: 'Verification successful!',
           onCompleted: () {
             Navigator.of(context).popUntil((route) => route.isFirst);
           },
         );
      }
      
    } on FirebaseAuthException catch (e) {
      String message = 'Invalid code. Please try again.';
      if (e.code == 'invalid-verification-code') {
        message = 'The verification code entered is incorrect.';
      }
      
      setState(() {
        _isLoading = false;
        _errorMessage = message;
      });
    } catch (e) {
      setState(() {
        _isLoading = false;
        _errorMessage = 'An unexpected error occurred.';
      });
    }
  }

  // --- Resend Logic ---
  Future<void> _resendCode() async {
    if (!_canResend) return;

    setState(() {
      _isLoading = true;
      _errorMessage = '';
    });

    await FirebaseAuth.instance.verifyPhoneNumber(
      phoneNumber: widget.phoneNumber,
      verificationCompleted: (c) {},
      verificationFailed: (e) {
        setState(() {
          _isLoading = false;
          _errorMessage = e.message ?? 'Resend failed.';
        });
      },
      codeSent: (newVerificationId, resendToken) {
        setState(() {
          _isLoading = false;
          _startTimer(); // Restart the timer
          // Replace the current screen with a new one carrying the new verificationId
          Navigator.of(context).pushReplacement(
            MaterialPageRoute(
              builder: (_) => OtpVerificationScreen(
                verificationId: newVerificationId,
                phoneNumber: widget.phoneNumber,
              ),
            ),
          );
        });
      },
      codeAutoRetrievalTimeout: (vId) {},
      timeout: const Duration(seconds: 60),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: SingleChildScrollView(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 32.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: <Widget>[
                // --- Header ---
                Align(
                  alignment: Alignment.centerLeft,
                  child: IconButton(
                    icon: const Icon(Icons.arrow_back, size: 24),
                    onPressed: () => Navigator.of(context).pop(),
                  ),
                ),
                
                const SizedBox(height: 30),
                
                Text(
                  'Verify Your\nNumber',
                  style: Theme.of(context).textTheme.headlineMedium!.copyWith(
                    fontWeight: FontWeight.w900,
                    letterSpacing: -0.5,
                    color: Colors.black87,
                  ),
                ),
                const SizedBox(height: 12),
                
                Text.rich(
                  TextSpan(
                    text: 'Enter the 6-digit code sent to ',
                    style: const TextStyle(fontSize: 16, color: Colors.grey),
                    children: [
                      TextSpan(
                        text: widget.phoneNumber,
                        style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.black87),
                      ),
                    ],
                  ),
                ),
                
                const SizedBox(height: 50),

                // --- OTP Input Field (Styled) ---
                Form(
                  key: _formKey,
                  child: TextFormField(
                    controller: _otpController,
                    keyboardType: TextInputType.number,
                    textAlign: TextAlign.center,
                    maxLength: 6,
                    style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold, letterSpacing: 20),
                    inputFormatters: [
                      FilteringTextInputFormatter.digitsOnly,
                      LengthLimitingTextInputFormatter(6),
                    ],
                    decoration: InputDecoration(
                      hintText: '• • • • • •',
                      hintStyle: TextStyle(letterSpacing: 18, color: Colors.grey.shade400),
                      contentPadding: const EdgeInsets.symmetric(vertical: 20, horizontal: 10),
                      counterText: '',
                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(16.0), borderSide: BorderSide(color: Colors.grey.shade300, width: 2)),
                      focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(16.0), borderSide: BorderSide(color: customPrimary, width: 3)),
                    ),
                    validator: (value) {
                      if (value == null || value.length != 6) {
                        return 'The code must be 6 digits.';
                      }
                      return null;
                    },
                  ),
                ),
                
                if (_errorMessage.isNotEmpty)
                  Padding(
                    padding: const EdgeInsets.only(top: 20),
                    child: Text(
                      _errorMessage,
                      style: const TextStyle(color: Colors.red, fontWeight: FontWeight.bold),
                      textAlign: TextAlign.center,
                    ),
                  ),
                  
                const SizedBox(height: 40),

                // --- Resend Timer & Link ---
                Column(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    const Text('Didn\'t receive the code?', style: TextStyle(fontSize: 14, color: Colors.grey)),
                    const SizedBox(height: 8),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          _canResend ? 'Code ready.' : 'Resend in 0:${_resendSeconds.toString().padLeft(2, '0')}',
                          style: TextStyle(color: _canResend ? customPrimary : Colors.grey),
                        ),
                        const SizedBox(width: 8),
                        GestureDetector(
                          onTap: _canResend && !_isLoading ? _resendCode : null,
                          child: Text(
                            'Resend OTP',
                            style: TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.bold,
                              color: _canResend ? customPrimary : Colors.grey.shade400,
                              decoration: _canResend ? TextDecoration.underline : TextDecoration.none,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
                
                const SizedBox(height: 50),

                // --- Verify Button ---
                ElevatedButton(
                  onPressed: _isLoading ? null : _verifyOtp,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: customPrimary,
                    foregroundColor: Colors.white,
                    minimumSize: const Size(double.infinity, 56),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16.0)),
                    elevation: 10,
                    shadowColor: customPrimary.withOpacity(0.4),
                  ),
                  child: _isLoading
                      ? const SizedBox(
                          height: 24, width: 24,
                          child: CircularProgressIndicator(color: Colors.white, strokeWidth: 3),
                        )
                      : Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: const [
                            Text('Verify', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                            SizedBox(width: 8),
                            Icon(Icons.arrow_forward, size: 20),
                          ],
                        ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}