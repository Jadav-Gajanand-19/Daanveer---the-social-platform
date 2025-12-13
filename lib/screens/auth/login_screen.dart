// lib/screens/auth/login_screen.dart
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../providers/auth_provider.dart'; 
import 'otp_verification_screen.dart'; 
import 'registration_screen.dart'; 
import '../../widgets/success_dialog.dart'; // File import is correct

// Custom color based on the Tailwind theme (0xFF00A86B)
const MaterialColor customPrimary = MaterialColor(0xFF00A86B, 
  <int, Color>{ 
    50: Color(0xFFE0F7F2), 100: Color(0xFFB3E7D9), 200: Color(0xFF80D8BF), 
    300: Color(0xFF4DC9A5), 400: Color(0xFF26BF93), 500: Color(0xFF00A86B), 
    600: Color(0xFF009C63), 700: Color(0xFF008F5B), 
    800: Color(0xFF008253), 900: Color(0xFF006D43),
  },
); 

class LoginScreen extends ConsumerStatefulWidget {
  const LoginScreen({super.key});

  @override
  ConsumerState<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends ConsumerState<LoginScreen> {
  final _phoneController = TextEditingController();
  final _countryController = TextEditingController(text: '+91');
  final _formKey = GlobalKey<FormState>();
  
  bool _isLoading = false;
  String _errorMessage = '';
  final String _countryCode = '+91';

  @override
  void dispose() {
    _phoneController.dispose();
    _countryController.dispose();
    super.dispose();
  }

  // --- Firebase Phone Auth Logic ---
  Future<void> _sendOtp() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() {
      _isLoading = true;
      _errorMessage = '';
    });

    final String fullPhoneNumber = _countryController.text.trim() + _phoneController.text.trim();

    // Web specific logic
    if (kIsWeb) {
      try {
        final ConfirmationResult result = await FirebaseAuth.instance.signInWithPhoneNumber(fullPhoneNumber);
        if (mounted) {
           setState(() => _isLoading = false);
           Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => OtpVerificationScreen(
                  verificationId: '', // Not used in Web flow
                  phoneNumber: fullPhoneNumber,
                  confirmationResult: result,
                ),
              ),
            );
        }
      } catch (e) {
        setState(() {
          _isLoading = false;
          _errorMessage = 'Web Auth Error: $e';
        });
      }
      return; 
    }

    // Mobile Logic
    try {
      await FirebaseAuth.instance.verifyPhoneNumber(
        phoneNumber: fullPhoneNumber,
        verificationCompleted: (PhoneAuthCredential credential) async {
          await FirebaseAuth.instance.signInWithCredential(credential);
          if (mounted) {
             showSuccessDialog(
              context,
              message: 'Verified & Signed In!',
              onCompleted: () {}, // AuthChecker handles navigation
             );
          }
        },
        verificationFailed: (FirebaseAuthException e) {
          setState(() {
            _isLoading = false;
            _errorMessage = e.message ?? 'Verification failed to send SMS.';
          });
        },
        codeSent: (String verificationId, int? resendToken) {
          setState(() {
            _isLoading = false;
          });
          if (mounted) {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => OtpVerificationScreen(
                  verificationId: verificationId,
                  phoneNumber: fullPhoneNumber,
                ),
              ),
            );
          }
        },
        codeAutoRetrievalTimeout: (String verificationId) {},
        timeout: const Duration(seconds: 60),
      );
    } catch (e) {
      setState(() {
        _isLoading = false;
        _errorMessage = 'An unexpected error occurred: $e';
      });
    }
  }

  // --- Google Sign-In Logic ---
  void _signInWithGoogle() async {
    setState(() {
      _isLoading = true;
      _errorMessage = '';
    });
    try {
      final authService = ref.read(authServiceProvider);
      await authService.signInWithGoogle();
      if (mounted) {
         showSuccessDialog(
          context,
          message: 'Signed In Successfully!',
          onCompleted: () {}, 
         );
      }
    } catch (e) {
      setState(() {
        _isLoading = false;
        _errorMessage = 'Google Sign-in failed. Error: ${e.toString()}';
      });
    }
  }

  // --- UI Build Method ---
  @override
  Widget build(BuildContext context) {
    final screenHeight = MediaQuery.of(context).size.height;
    final theme = Theme.of(context);
    
    return Scaffold(
      backgroundColor: Colors.white, 
      
      body: SafeArea(
        child: SingleChildScrollView(
          child: ConstrainedBox(
            constraints: BoxConstraints(minHeight: screenHeight - MediaQuery.of(context).padding.top),
            child: Column(
              children: [
                // --- Top Banner Image ---
                Container(
                  margin: const EdgeInsets.fromLTRB(20, 20, 20, 10),
                  height: screenHeight * 0.28, 
                  width: double.infinity,
                  decoration: BoxDecoration(
                    color: Colors.white,
                    image: const DecorationImage(
                      image: AssetImage('assets/images/daanveer_banner.png'),
                      fit: BoxFit.fill,
                    ),
                    borderRadius: BorderRadius.circular(30),
                    boxShadow: [
                      BoxShadow(
                        color: const Color(0xFF00A86B).withOpacity(0.3),
                        blurRadius: 20, 
                        offset: const Offset(0, 10)
                      ),
                    ],
                  ),
                ),
                
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 24.0),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: <Widget>[
                      // --- Header Content ---
                      const SizedBox(height: 30),
                      Text(
                        'Ignite Hope,\nTransform Lives',
                        textAlign: TextAlign.center,
                        style: theme.textTheme.headlineMedium!.copyWith(
                          fontWeight: FontWeight.w900,
                          color: const Color(0xFF1F2937),
                          letterSpacing: -0.5,
                          height: 1.2,
                        ),
                      ),
                      const SizedBox(height: 16),
                      const Text(
                        'Join the movement of giving. Connect with verified NGOs and ensure your impact reaches those who need it most.',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: 15,
                          color: Color(0xFF6B7280),
                          height: 1.5,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                      
                      const SizedBox(height: 40),

                      // --- Input Card ---
                      Container(
                        padding: const EdgeInsets.all(24.0),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(24.0),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.grey.withOpacity(0.1),
                              spreadRadius: 5,
                              blurRadius: 20,
                              offset: const Offset(0, 4), 
                            ),
                          ],
                        ),
                        child: Form(
                          key: _formKey,
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              // 1. Phone Input Field
                              Container(
                                decoration: BoxDecoration(
                                  color: Colors.grey.shade100,
                                  borderRadius: BorderRadius.circular(50),
                                  border: Border.all(color: Colors.grey.shade300),
                                ),
                                padding: const EdgeInsets.symmetric(vertical: 2, horizontal: 16),
                                child: Row(
                                  children: [
                                    // Country Code Input (Dynamic)
                                    SizedBox(
                                      width: 60,
                                      child: TextFormField(
                                        controller: _countryController,
                                        keyboardType: TextInputType.phone,
                                        style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                                        decoration: const InputDecoration(
                                          border: InputBorder.none,
                                          contentPadding: EdgeInsets.zero,
                                          counterText: '',
                                        ),
                                      ),
                                    ),
                                    
                                    Container(width: 1, height: 24, color: Colors.grey.shade400),
                                    const SizedBox(width: 12),

                                    // Phone Number Input
                                    Expanded(
                                      child: TextFormField(
                                        controller: _phoneController,
                                        keyboardType: TextInputType.phone,
                                        inputFormatters: [
                                          FilteringTextInputFormatter.digitsOnly,
                                          LengthLimitingTextInputFormatter(15), // Allow international lengths
                                        ],
                                        style: const TextStyle(fontSize: 16),
                                        decoration: const InputDecoration(
                                          hintText: 'Phone Number',
                                          border: InputBorder.none,
                                          contentPadding: EdgeInsets.zero,
                                          counterText: '',
                                        ),
                                        validator: (value) {
                                          if (value == null || value.length < 5) {
                                            return 'Enter valid phone number.';
                                          }
                                          return null;
                                        },
                                      ),
                                    ),
                                    const Icon(Icons.smartphone, color: Colors.grey),
                                  ],
                                ),
                              ),
                              
                              const SizedBox(height: 20),
                              
                              // Send OTP Button
                              ElevatedButton(
                                onPressed: _isLoading ? null : _sendOtp,
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: customPrimary,
                                  foregroundColor: Colors.white,
                                  minimumSize: const Size(double.infinity, 56),
                                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(50)),
                                  elevation: 5,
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
                                          Text('Send OTP', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                                          SizedBox(width: 8),
                                          Icon(Icons.arrow_forward_ios, size: 16),
                                        ],
                                      ),
                              ),
                            ],
                          ),
                        ),
                      ),
                      
                      // --- Error Message Display ---
                      if (_errorMessage.isNotEmpty)
                        Padding(
                          padding: const EdgeInsets.only(top: 16),
                          child: Text(
                            _errorMessage,
                            style: const TextStyle(color: Colors.red, fontWeight: FontWeight.bold),
                            textAlign: TextAlign.center,
                          ),
                        ),
                      
                      const SizedBox(height: 30),

                      // --- Divider & Google Button ---
                      Row(
                        children: [
                          const Expanded(child: Divider(color: Colors.grey, height: 1)),
                          Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 16.0),
                            child: Text('or continue with', style: TextStyle(color: Colors.grey.shade600, fontSize: 13)),
                          ),
                          const Expanded(child: Divider(color: Colors.grey, height: 1)),
                        ],
                      ),
                      
                      const SizedBox(height: 20),
                      
                      // Google Sign-In Button
                      OutlinedButton.icon(
                        onPressed: _isLoading ? null : _signInWithGoogle,
                        icon: Image.asset('assets/images/google_logo.png', height: 24.0), 
                        label: const Text('Signup with Google', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                        style: OutlinedButton.styleFrom(
                          minimumSize: const Size(double.infinity, 56),
                          foregroundColor: Colors.black87,
                          side: BorderSide(color: customPrimary, width: 2),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(50)),
                          backgroundColor: Colors.white,
                        ),
                      ),
                      
                      const SizedBox(height: 30),

                      // --- Register Link (Fixed Navigation) ---
                      TextButton(
                        onPressed: () {
                          // FIX: Using the correct class name 'RegistrationPage'
                          Navigator.of(context).push(
                            MaterialPageRoute(builder: (context) => const RegistrationPage()),
                          );
                        },
                        child: Text(
                          'New to Daanveer? Register',
                          style: TextStyle(color: Colors.grey.shade600, fontSize: 14),
                        ),
                      ),

                      // --- Terms & Policy (Cleaned of U+00A0) ---
                      SizedBox(height: screenHeight * 0.05),

                      Padding(
                        padding: const EdgeInsets.only(bottom: 20.0),
                        child: Text.rich(
                          TextSpan(
                            text: 'By continuing, you agree to our ',
                            style: TextStyle(color: Colors.grey.shade500, fontSize: 11),
                            children: [
                              TextSpan(
                                text: 'Terms',
                                style: TextStyle(decoration: TextDecoration.underline, color: customPrimary),
                              ),
                              const TextSpan(text: ' & '),
                              TextSpan(
                                text: 'Privacy Policy',
                                style: TextStyle(decoration: TextDecoration.underline, color: customPrimary),
                              ),
                            ],
                          ),
                          textAlign: TextAlign.center,
                        ),
                      ),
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