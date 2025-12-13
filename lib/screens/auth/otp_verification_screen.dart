// lib/screens/auth/otp_verification_screen.dart
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:firebase_auth/firebase_auth.dart' as firebase_auth;
import 'package:cloud_firestore/cloud_firestore.dart';
import 'dart:async';
import 'login_screen.dart' show customPrimary;
import '../../widgets/success_dialog.dart';
import '../../services/supabase_auth_service.dart';
import 'role_registration_screen.dart';

class OtpVerificationScreen extends ConsumerStatefulWidget {
  final String phoneNumber;

  const OtpVerificationScreen({super.key, required this.phoneNumber});

  @override
  ConsumerState<OtpVerificationScreen> createState() =>
      _OtpVerificationScreenState();
}

class _OtpVerificationScreenState extends ConsumerState<OtpVerificationScreen> {
  final _otpController = TextEditingController();
  final _formKey = GlobalKey<FormState>();

  bool _isLoading = false;
  String _errorMessage = '';

  // Supabase Auth Service
  final _supabaseAuth = SupabaseAuthService();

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

  // --- Core Supabase Logic: Verify OTP ---
  Future<void> _verifyOtp() async {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    setState(() {
      _isLoading = true;
      _errorMessage = '';
    });

    try {
      // Verify OTP via Supabase
      final response = await _supabaseAuth.verifyOtp(
        phoneNumber: widget.phoneNumber,
        otpCode: _otpController.text.trim(),
      );

      if (response.user != null) {
        // OTP verified successfully via Supabase
        // Create/update user in Firestore and sign in to Firebase
        final userExists = await _createOrUpdateFirebaseUser(response.user!.id);

        if (mounted) {
          showSuccessDialog(
            context,
            message: 'Verification successful!',
            onCompleted: () {
              // Navigate to role registration if new user, otherwise AuthChecker will handle it
              if (!userExists) {
                Navigator.of(context).pushAndRemoveUntil(
                  MaterialPageRoute(
                    builder: (_) => const RoleRegistrationScreen(),
                  ),
                  (route) => false,
                );
              } else {
                // Pop to root and let AuthChecker handle navigation
                Navigator.of(context).popUntil((route) => route.isFirst);
              }
            },
          );
        }
      } else {
        setState(() {
          _isLoading = false;
          _errorMessage = 'Verification failed. Please try again.';
        });
      }
    } catch (e) {
      String message = 'Invalid code. Please try again.';
      if (e.toString().contains('invalid')) {
        message = 'The verification code entered is incorrect.';
      } else if (e.toString().contains('expired')) {
        message =
            'The verification code has expired. Please request a new one.';
      }

      setState(() {
        _isLoading = false;
        _errorMessage = message;
      });
    }
  }

  // Create or update Firebase user and sign in
  Future<bool> _createOrUpdateFirebaseUser(String supabaseUserId) async {
    try {
      final firestore = FirebaseFirestore.instance;
      final firebaseAuth = firebase_auth.FirebaseAuth.instance;

      // Sign in anonymously to Firebase to get a UID
      firebase_auth.UserCredential credential;
      if (firebaseAuth.currentUser == null) {
        credential = await firebaseAuth.signInAnonymously();
      } else {
        // User is already signed in
        return true;
      }

      final firebaseUid = credential.user!.uid;

      // Check if user already exists in Firestore by phone
      final existingUserQuery = await firestore
          .collection('users')
          .where('phone', isEqualTo: widget.phoneNumber)
          .limit(1)
          .get();

      if (existingUserQuery.docs.isNotEmpty) {
        // User exists - update with new Firebase UID if needed
        final userDoc = existingUserQuery.docs.first;
        await firestore.collection('users').doc(userDoc.id).update({
          'uid': firebaseUid,
          'lastLoginAt': FieldValue.serverTimestamp(),
        });
        return true;
      }

      // Check if user exists by Firebase UID
      final userDoc = await firestore
          .collection('users')
          .doc(firebaseUid)
          .get();

      if (userDoc.exists) {
        // Update existing user
        await firestore.collection('users').doc(firebaseUid).update({
          'phone': widget.phoneNumber,
          'supabaseId': supabaseUserId,
          'lastLoginAt': FieldValue.serverTimestamp(),
        });
        return true;
      } else {
        // Create new user document
        await firestore.collection('users').doc(firebaseUid).set({
          'uid': firebaseUid,
          'phone': widget.phoneNumber,
          'supabaseId': supabaseUserId,
          'role': 'unassigned',
          'createdAt': FieldValue.serverTimestamp(),
        });
        return false; // New user
      }
    } catch (e) {
      print('Error creating/updating Firebase user: $e');
      rethrow;
    }
  }

  // --- Resend Logic ---
  Future<void> _resendCode() async {
    if (!_canResend) return;

    setState(() {
      _isLoading = true;
      _errorMessage = '';
    });

    try {
      await _supabaseAuth.resendOtp(widget.phoneNumber);

      setState(() {
        _isLoading = false;
      });

      // Restart the timer
      _startTimer();

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('OTP resent successfully!'),
            backgroundColor: Color(0xFF00A86B),
          ),
        );
      }
    } catch (e) {
      setState(() {
        _isLoading = false;
        _errorMessage = 'Failed to resend OTP. Please try again.';
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: SingleChildScrollView(
          child: Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: 24.0,
              vertical: 32.0,
            ),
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
                        style: const TextStyle(
                          fontWeight: FontWeight.bold,
                          color: Colors.black87,
                        ),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 16),

                // Supabase Badge
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 6,
                  ),
                  decoration: BoxDecoration(
                    color: const Color(0xFF3ECF8E).withOpacity(0.1),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: const [
                      Icon(
                        Icons.verified_user,
                        size: 16,
                        color: Color(0xFF3ECF8E),
                      ),
                      SizedBox(width: 6),
                      Text(
                        'Secured by Supabase',
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          color: Color(0xFF3ECF8E),
                        ),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 40),

                // --- OTP Input Field (Styled) ---
                Form(
                  key: _formKey,
                  child: TextFormField(
                    controller: _otpController,
                    keyboardType: TextInputType.number,
                    textAlign: TextAlign.center,
                    maxLength: 6,
                    style: const TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                      letterSpacing: 20,
                    ),
                    inputFormatters: [
                      FilteringTextInputFormatter.digitsOnly,
                      LengthLimitingTextInputFormatter(6),
                    ],
                    decoration: InputDecoration(
                      hintText: '• • • • • •',
                      hintStyle: TextStyle(
                        letterSpacing: 18,
                        color: Colors.grey.shade400,
                      ),
                      contentPadding: const EdgeInsets.symmetric(
                        vertical: 20,
                        horizontal: 10,
                      ),
                      counterText: '',
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(16.0),
                        borderSide: BorderSide(
                          color: Colors.grey.shade300,
                          width: 2,
                        ),
                      ),
                      focusedBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(16.0),
                        borderSide: BorderSide(color: customPrimary, width: 3),
                      ),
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
                      style: const TextStyle(
                        color: Colors.red,
                        fontWeight: FontWeight.bold,
                      ),
                      textAlign: TextAlign.center,
                    ),
                  ),

                const SizedBox(height: 40),

                // --- Resend Timer & Link ---
                Column(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    const Text(
                      'Didn\'t receive the code?',
                      style: TextStyle(fontSize: 14, color: Colors.grey),
                    ),
                    const SizedBox(height: 8),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          _canResend
                              ? 'Code ready.'
                              : 'Resend in 0:${_resendSeconds.toString().padLeft(2, '0')}',
                          style: TextStyle(
                            color: _canResend ? customPrimary : Colors.grey,
                          ),
                        ),
                        const SizedBox(width: 8),
                        GestureDetector(
                          onTap: _canResend && !_isLoading ? _resendCode : null,
                          child: Text(
                            'Resend OTP',
                            style: TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.bold,
                              color: _canResend
                                  ? customPrimary
                                  : Colors.grey.shade400,
                              decoration: _canResend
                                  ? TextDecoration.underline
                                  : TextDecoration.none,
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
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16.0),
                    ),
                    elevation: 10,
                    shadowColor: customPrimary.withOpacity(0.4),
                  ),
                  child: _isLoading
                      ? const SizedBox(
                          height: 24,
                          width: 24,
                          child: CircularProgressIndicator(
                            color: Colors.white,
                            strokeWidth: 3,
                          ),
                        )
                      : Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: const [
                            Text(
                              'Verify',
                              style: TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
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
