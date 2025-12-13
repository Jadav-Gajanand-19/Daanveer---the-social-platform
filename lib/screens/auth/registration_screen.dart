// lib/screens/auth/registration_screen.dart
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:image_picker/image_picker.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:geolocator/geolocator.dart';

import '../../widgets/success_dialog.dart';
import '../../services/supabase_auth_service.dart';
import '../../services/supabase_database_service.dart';
import '../donor/donor_home.dart';
import '../ngo/ngo_dashboard.dart';

// Helper Color similar to design
const kPrimaryGreen = Color(0xFF63C69C);
const kDarkGreen = Color(0xFF2E7D32);

class RegistrationPage extends ConsumerStatefulWidget {
  const RegistrationPage({super.key});

  @override
  ConsumerState<RegistrationPage> createState() => _RegistrationPageState();
}

class _RegistrationPageState extends ConsumerState<RegistrationPage> {
  // Role Toggle
  bool _isDonor = true;

  // Global Key for Form
  final _formKey = GlobalKey<FormState>();

  // Donor Controllers
  final TextEditingController _donorNameController = TextEditingController();
  final TextEditingController _donorEmailController = TextEditingController();
  final TextEditingController _donorPhoneController = TextEditingController();
  final TextEditingController _donorPasswordController =
      TextEditingController();
  final TextEditingController _donorConfirmPasswordController =
      TextEditingController();

  // NGO Controllers
  final TextEditingController _ngoNameController = TextEditingController();
  final TextEditingController _ngoEmailController = TextEditingController();
  final TextEditingController _ngoPhoneController = TextEditingController();
  final TextEditingController _ngoRegNumberController = TextEditingController();
  final TextEditingController _ngoAddressController = TextEditingController();
  final TextEditingController _ngoMissionController = TextEditingController();
  final TextEditingController _ngoPasswordController = TextEditingController();
  final TextEditingController _ngoConfirmPasswordController =
      TextEditingController();

  // NGO Documents
  XFile? _regCertificate;
  XFile? _addressProof;
  XFile? _identityProof;

  // Password Visibility
  bool _obscurePassword = true;
  bool _obscureConfirmPassword = true;

  // Loading State
  bool _isLoading = false;

  // Supabase Auth Service for OTP
  final _supabaseAuth = SupabaseAuthService();

  final ImagePicker _picker = ImagePicker();

  @override
  void dispose() {
    _donorNameController.dispose();
    _donorEmailController.dispose();
    _donorPhoneController.dispose();
    _donorPasswordController.dispose();
    _donorConfirmPasswordController.dispose();

    _ngoNameController.dispose();
    _ngoEmailController.dispose();
    _ngoPhoneController.dispose();
    _ngoRegNumberController.dispose();
    _ngoAddressController.dispose();
    _ngoMissionController.dispose();
    _ngoPasswordController.dispose();
    _ngoConfirmPasswordController.dispose();
    super.dispose();
  }

  // Pick Image
  Future<void> _pickImage(String type) async {
    final XFile? pickedFile = await _picker.pickImage(
      source: ImageSource.gallery,
    );
    if (pickedFile != null) {
      setState(() {
        if (type == 'reg') {
          _regCertificate = pickedFile;
        } else if (type == 'address') {
          _addressProof = pickedFile;
        } else if (type == 'identity') {
          _identityProof = pickedFile;
        }
      });
    }
  }

  // Submit Handler - Send OTP for verification
  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;

    // Password validation
    if (_isDonor) {
      if (_donorPasswordController.text !=
          _donorConfirmPasswordController.text) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Passwords do not match.')),
        );
        return;
      }
    } else {
      if (_ngoPasswordController.text != _ngoConfirmPasswordController.text) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Passwords do not match.')),
        );
        return;
      }
      // Extra validation for NGO documents
      if (_regCertificate == null ||
          _addressProof == null ||
          _identityProof == null) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text(
              'Please upload all required NGO verification documents.',
            ),
          ),
        );
        return;
      }
    }

    setState(() {
      _isLoading = true;
    });

    try {
      // Request location permission and get current location
      Position? position;
      try {
        bool serviceEnabled = await Geolocator.isLocationServiceEnabled();
        if (!serviceEnabled) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Please enable location services')),
          );
        } else {
          LocationPermission permission = await Geolocator.checkPermission();
          if (permission == LocationPermission.denied) {
            permission = await Geolocator.requestPermission();
          }

          if (permission == LocationPermission.whileInUse ||
              permission == LocationPermission.always) {
            position = await Geolocator.getCurrentPosition(
              desiredAccuracy: LocationAccuracy.high,
            );
          }
        }
      } catch (e) {
        // Location permission denied or error - continue without location
        print('Location error: $e');
      }

      final String phone = _isDonor
          ? "+91${_donorPhoneController.text.trim()}"
          : "+91${_ngoPhoneController.text.trim()}";

      final String email = _isDonor
          ? _donorEmailController.text.trim()
          : _ngoEmailController.text.trim();

      // Check for duplicate phone number
      final supabaseDb = SupabaseDatabaseService();
      final phoneExists = await supabaseDb.isPhoneNumberExists(phone);
      if (phoneExists) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text(
              'This phone number is already registered. Please login instead.',
            ),
            backgroundColor: Colors.red,
          ),
        );
        setState(() => _isLoading = false);
        return;
      }

      // Check for duplicate email
      final emailExists = await supabaseDb.isEmailExists(email);
      if (emailExists) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text(
              'This email is already registered. Please login instead.',
            ),
            backgroundColor: Colors.red,
          ),
        );
        setState(() => _isLoading = false);
        return;
      }

      // Send OTP via Supabase
      await _supabaseAuth.sendOtp(phone);

      if (!mounted) return;

      setState(() {
        _isLoading = false;
      });

      // Navigate to OTP verification with registration data including location
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) => RegistrationOtpScreen(
            phoneNumber: phone,
            isDonor: _isDonor,
            registrationData: _collectRegistrationData(position),
          ),
        ),
      );
    } catch (e) {
      String errorMessage = 'Failed to send OTP. Please try again.';
      if (e.toString().contains('unverified')) {
        errorMessage =
            'Phone number not verified in Twilio. Please contact support.';
      }
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(errorMessage)));
      setState(() {
        _isLoading = false;
      });
    }
  }

  Map<String, dynamic> _collectRegistrationData(Position? position) {
    if (_isDonor) {
      return {
        'name': _donorNameController.text.trim(),
        'email': _donorEmailController.text.trim(),
        'phone': "+91${_donorPhoneController.text.trim()}",
        'password': _donorPasswordController.text.trim(),
        'role': 'donor',
        'latitude': position?.latitude,
        'longitude': position?.longitude,
      };
    } else {
      return {
        'name': _ngoNameController.text.trim(),
        'email': _ngoEmailController.text.trim(),
        'phone': "+91${_ngoPhoneController.text.trim()}",
        'password': _ngoPasswordController.text.trim(),
        'role': 'ngo',
        'ngoName': _ngoNameController.text.trim(),
        'registrationNumber': _ngoRegNumberController.text.trim(),
        'address': _ngoAddressController.text.trim(),
        'mission': _ngoMissionController.text.trim(),
        'latitude': position?.latitude,
        'longitude': position?.longitude,
        // Document files for later upload
        'regCertificate': _regCertificate,
        'addressProof': _addressProof,
        'identityProof': _identityProof,
      };
    }
  }

  // Validators
  String? _validateRequired(String? value, String fieldName) {
    if (value == null || value.trim().isEmpty) return '$fieldName is required';
    return null;
  }

  String? _validateEmail(String? value, {bool required = true}) {
    if ((value == null || value.trim().isEmpty)) {
      if (required) return 'Email is required';
      return null;
    }
    final emailRegex = RegExp(r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$');
    if (!emailRegex.hasMatch(value)) return 'Enter a valid email';
    return null;
  }

  String? _validatePhone(String? value) {
    if (value == null || value.trim().isEmpty)
      return 'Phone number is required';
    if (value.length != 10 || !RegExp(r'^[0-9]+$').hasMatch(value))
      return 'Enter a valid 10-digit phone number';
    return null;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        leading: Container(
          margin: const EdgeInsets.only(left: 16, top: 8, bottom: 8),
          decoration: BoxDecoration(
            color: Colors.grey.shade100,
            shape: BoxShape.circle,
          ),
          child: IconButton(
            icon: const Icon(Icons.arrow_back, color: Colors.black, size: 20),
            onPressed: () => Navigator.of(context).pop(),
          ),
        ),
        backgroundColor: Colors.white,
        elevation: 0,
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 10.0),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (_isDonor) _buildDonorHeader() else _buildNGOHeader(),
                const SizedBox(height: 30),

                // Role Toggle
                _buildRoleToggle(),
                const SizedBox(height: 30),

                if (_isDonor) _buildDonorForm() else _buildNGOForm(),

                const SizedBox(height: 30),

                // Submit Button
                SizedBox(
                  width: double.infinity,
                  height: 56,
                  child: ElevatedButton(
                    onPressed: _isLoading ? null : _submit,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: kPrimaryGreen,
                      disabledBackgroundColor: kPrimaryGreen.withOpacity(0.6),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16),
                      ),
                      elevation: 0,
                    ),
                    child: _isLoading
                        ? const CircularProgressIndicator(color: Colors.white)
                        : Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Text(
                                _isDonor
                                    ? "Continue to Verify"
                                    : "Verify & Register NGO",
                                style: const TextStyle(
                                  fontSize: 18,
                                  color: Colors.white,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              const SizedBox(width: 8),
                              const Icon(
                                Icons.arrow_forward,
                                color: Colors.white,
                              ),
                            ],
                          ),
                  ),
                ),

                const SizedBox(height: 16),

                // Info Card
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: kPrimaryGreen.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Row(
                    children: const [
                      Icon(Icons.verified_user, color: kPrimaryGreen, size: 24),
                      SizedBox(width: 12),
                      Expanded(
                        child: Text(
                          'An OTP will be sent to your phone number for verification.',
                          style: TextStyle(fontSize: 12, color: kDarkGreen),
                        ),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 24),

                // Footer (Login link)
                Center(
                  child: GestureDetector(
                    onTap: () {
                      Navigator.of(context).pop();
                    },
                    child: RichText(
                      text: TextSpan(
                        text: "Already have an account? ",
                        style: TextStyle(color: Colors.grey.shade600),
                        children: [
                          TextSpan(
                            text: "Login",
                            style: TextStyle(
                              color: kDarkGreen,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 10),
                Center(
                  child: Text(
                    "By registering, you agree to our Terms & Privacy Policy.",
                    style: TextStyle(color: Colors.grey.shade400, fontSize: 12),
                  ),
                ),
                const SizedBox(height: 20),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildDonorHeader() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          "Create Your Account",
          style: TextStyle(
            fontSize: 28,
            fontWeight: FontWeight.w900,
            color: Colors.black,
            letterSpacing: -0.5,
          ),
        ),
        const SizedBox(height: 8),
        Text(
          "Join the community of changemakers today!",
          style: TextStyle(fontSize: 16, color: Colors.grey[500]),
        ),
      ],
    );
  }

  Widget _buildNGOHeader() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          "Register Your NGO",
          style: TextStyle(
            fontSize: 28,
            fontWeight: FontWeight.w900,
            color: Colors.black,
            letterSpacing: -0.5,
          ),
        ),
        const SizedBox(height: 8),
        Text(
          "Join us to connect with donors and make a bigger impact!",
          style: TextStyle(fontSize: 16, color: Colors.grey[500]),
        ),
      ],
    );
  }

  Widget _buildRoleToggle() {
    return Row(
      children: [
        Expanded(
          child: _buildRoleCard(
            "Register as Donor",
            Icons.favorite,
            _isDonor,
            true,
          ),
        ),
        const SizedBox(width: 16),
        Expanded(
          child: _buildRoleCard(
            "Register as NGO",
            Icons.business,
            !_isDonor,
            false,
          ),
        ),
      ],
    );
  }

  Widget _buildRoleCard(
    String title,
    IconData icon,
    bool isSelected,
    bool isDonorSide,
  ) {
    return InkWell(
      onTap: () {
        if (_isDonor != isDonorSide) {
          _formKey.currentState?.reset();
          setState(() {
            _isDonor = isDonorSide;
          });
        }
      },
      child: Container(
        height: 120,
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white,
          border: Border.all(
            color: isSelected ? kDarkGreen : Colors.grey.shade300,
            width: isSelected ? 2.0 : 1.0,
          ),
          borderRadius: BorderRadius.circular(16),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            if (isSelected)
              const Align(
                alignment: Alignment.topRight,
                child: Icon(Icons.check_circle, color: kDarkGreen, size: 18),
              )
            else
              const SizedBox(height: 18),

            Icon(icon, size: 28, color: isSelected ? kDarkGreen : Colors.grey),
            const SizedBox(height: 8),
            Text(
              title,
              textAlign: TextAlign.center,
              style: TextStyle(
                color: isSelected ? kDarkGreen : Colors.grey.shade600,
                fontWeight: FontWeight.bold,
                fontSize: 14,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDonorForm() {
    return Column(
      children: [
        _buildTextField(
          "Full Name",
          _donorNameController,
          validator: (v) => _validateRequired(v, "Full Name"),
        ),
        const SizedBox(height: 16),
        _buildTextField(
          "Email Address",
          _donorEmailController,
          validator: _validateEmail,
        ),
        const SizedBox(height: 16),
        _buildPhoneField("Phone Number", _donorPhoneController),
        const SizedBox(height: 16),
        _buildPasswordField(
          "Password (Min. 6 chars)",
          _donorPasswordController,
          _obscurePassword,
          () {
            setState(() {
              _obscurePassword = !_obscurePassword;
            });
          },
        ),
        const SizedBox(height: 16),
        _buildPasswordField(
          "Confirm Password",
          _donorConfirmPasswordController,
          _obscureConfirmPassword,
          () {
            setState(() {
              _obscureConfirmPassword = !_obscureConfirmPassword;
            });
          },
          validator: (val) {
            if (val != _donorPasswordController.text)
              return "Passwords do not match";
            return _validateRequired(val, "Confirm Password");
          },
        ),
      ],
    );
  }

  Widget _buildNGOForm() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildTextField(
          "Enter NGO Name",
          _ngoNameController,
          validator: (v) => _validateRequired(v, "NGO Name"),
        ),
        const SizedBox(height: 16),
        _buildTextField(
          "Enter Official Email Address",
          _ngoEmailController,
          validator: _validateEmail,
        ),
        const SizedBox(height: 16),
        _buildPhoneField("Enter NGO Phone Number", _ngoPhoneController),
        const SizedBox(height: 16),
        _buildTextField(
          "Enter Registration Number (e.g., 80G, 12A)",
          _ngoRegNumberController,
          validator: (v) => _validateRequired(v, "Registration Number"),
        ),
        const SizedBox(height: 16),
        _buildTextField(
          "Enter NGO Legal Address",
          _ngoAddressController,
          validator: (v) => _validateRequired(v, "Address"),
        ),
        const SizedBox(height: 16),
        // Mission Field (Multiline)
        TextFormField(
          controller: _ngoMissionController,
          maxLines: 4,
          validator: (v) {
            if (v == null || v.length < 20)
              return "Mission must be at least 20 chars";
            return null;
          },
          decoration: InputDecoration(
            labelText: "Describe your NGO's mission (min. 20 chars)",
            alignLabelWithHint: true,
            labelStyle: TextStyle(color: Colors.grey.shade500),
            filled: true,
            fillColor: Colors.white,
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide(color: Colors.grey.shade300),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide(color: kPrimaryGreen),
            ),
            contentPadding: const EdgeInsets.symmetric(
              horizontal: 16,
              vertical: 16,
            ),
          ),
        ),
        const SizedBox(height: 24),

        const Text(
          "Upload Verification Documents",
          style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 16),

        _buildUploadSection(
          "Registration Certificate (80G/12A/FCRA or equivalent) *",
          "reg",
          _regCertificate,
        ),
        const SizedBox(height: 20),
        _buildUploadSection(
          "NGO Address Proof (utility bill / rental agreement) *",
          "address",
          _addressProof,
        ),
        const SizedBox(height: 20),
        _buildUploadSection(
          "Identity Proof of Authorized Person (Aadhaar/Passport/PAN) *",
          "identity",
          _identityProof,
        ),

        const SizedBox(height: 20),
        _buildPasswordField(
          "Create a password",
          _ngoPasswordController,
          _obscurePassword,
          () {
            setState(() {
              _obscurePassword = !_obscurePassword;
            });
          },
        ),
        const SizedBox(height: 16),
        _buildPasswordField(
          "Confirm your password",
          _ngoConfirmPasswordController,
          _obscureConfirmPassword,
          () {
            setState(() {
              _obscureConfirmPassword = !_obscureConfirmPassword;
            });
          },
          validator: (val) {
            if (val != _ngoPasswordController.text)
              return "Passwords do not match";
            return _validateRequired(val, "Confirm Password");
          },
        ),
      ],
    );
  }

  Widget _buildUploadSection(String label, String type, XFile? file) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(
            fontWeight: FontWeight.w600,
            fontSize: 13,
            color: Colors.black,
          ),
        ),
        const SizedBox(height: 8),
        _buildDashedUploadBox(file, () => _pickImage(type)),
      ],
    );
  }

  Widget _buildDashedUploadBox(XFile? file, VoidCallback onTap) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        height: 100,
        width: double.infinity,
        decoration: BoxDecoration(
          color: Colors.grey.shade50,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: Colors.grey.shade300,
            style: BorderStyle.solid,
          ),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            if (file != null) ...[
              const Icon(Icons.check_circle, color: kPrimaryGreen, size: 32),
              const SizedBox(height: 8),
              Text(
                file.path.split('/').last,
                style: const TextStyle(color: Colors.black, fontSize: 12),
                textAlign: TextAlign.center,
              ),
            ] else ...[
              Icon(
                Icons.cloud_upload_outlined,
                color: Colors.grey.shade400,
                size: 32,
              ),
              const SizedBox(height: 8),
              Text(
                "Click to upload or drag and drop",
                style: TextStyle(
                  color: Colors.grey.shade600,
                  fontWeight: FontWeight.bold,
                  fontSize: 12,
                ),
              ),
              Text(
                "PDF, PNG, JPG",
                style: TextStyle(color: Colors.grey.shade400, fontSize: 10),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildTextField(
    String label,
    TextEditingController controller, {
    TextInputType keyboardType = TextInputType.text,
    String? Function(String?)? validator,
  }) {
    return TextFormField(
      controller: controller,
      keyboardType: keyboardType,
      validator: validator,
      style: const TextStyle(color: Colors.black),
      decoration: InputDecoration(
        labelText: label,
        labelStyle: TextStyle(color: Colors.grey.shade500),
        filled: true,
        fillColor: Colors.white,
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: Colors.grey.shade300),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: kPrimaryGreen),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: Colors.red),
        ),
        focusedErrorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: Colors.red),
        ),
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 16,
          vertical: 16,
        ),
      ),
    );
  }

  Widget _buildPhoneField(String label, TextEditingController controller) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          height: 56,
          width: 80,
          decoration: BoxDecoration(
            border: Border.all(color: Colors.grey.shade300),
            borderRadius: BorderRadius.circular(12),
            color: Colors.grey.shade50,
          ),
          alignment: Alignment.center,
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Text("🇮🇳", style: TextStyle(fontSize: 16)),
              Text(
                "+91",
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  color: Colors.grey.shade800,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: TextFormField(
            controller: controller,
            keyboardType: TextInputType.phone,
            validator: _validatePhone,
            inputFormatters: [
              FilteringTextInputFormatter.digitsOnly,
              LengthLimitingTextInputFormatter(10),
            ],
            style: const TextStyle(color: Colors.black),
            decoration: InputDecoration(
              labelText: "10-digit Phone Number",
              labelStyle: TextStyle(color: Colors.grey.shade500),
              filled: true,
              fillColor: Colors.white,
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: BorderSide(color: Colors.grey.shade300),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: BorderSide(color: kPrimaryGreen),
              ),
              errorBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: const BorderSide(color: Colors.red),
              ),
              focusedErrorBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: const BorderSide(color: Colors.red),
              ),
              contentPadding: const EdgeInsets.symmetric(
                horizontal: 16,
                vertical: 16,
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildPasswordField(
    String label,
    TextEditingController controller,
    bool obscure,
    VoidCallback toggle, {
    String? Function(String?)? validator,
  }) {
    return TextFormField(
      controller: controller,
      obscureText: obscure,
      validator:
          validator ??
          (val) => val != null && val.length < 6
              ? "Password must be at least 6 characters"
              : null,
      style: const TextStyle(color: Colors.black),
      decoration: InputDecoration(
        labelText: label,
        labelStyle: TextStyle(color: Colors.grey.shade500),
        filled: true,
        fillColor: Colors.white,
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: Colors.grey.shade300),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: kPrimaryGreen),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: Colors.red),
        ),
        focusedErrorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: Colors.red),
        ),
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 16,
          vertical: 16,
        ),
        suffixIcon: IconButton(
          icon: Icon(
            obscure ? Icons.visibility_off : Icons.visibility,
            color: Colors.grey,
          ),
          onPressed: toggle,
        ),
      ),
    );
  }
}

// --- Registration OTP Verification Screen ---
class RegistrationOtpScreen extends ConsumerStatefulWidget {
  final String phoneNumber;
  final bool isDonor;
  final Map<String, dynamic> registrationData;

  const RegistrationOtpScreen({
    super.key,
    required this.phoneNumber,
    required this.isDonor,
    required this.registrationData,
  });

  @override
  ConsumerState<RegistrationOtpScreen> createState() =>
      _RegistrationOtpScreenState();
}

class _RegistrationOtpScreenState extends ConsumerState<RegistrationOtpScreen> {
  final _otpController = TextEditingController();
  final _formKey = GlobalKey<FormState>();

  bool _isLoading = false;
  String _errorMessage = '';

  final _supabaseAuth = SupabaseAuthService();

  int _resendSeconds = 60;

  @override
  void initState() {
    super.initState();
    _startTimer();
  }

  void _startTimer() {
    _resendSeconds = 60;
    Future.doWhile(() async {
      await Future.delayed(const Duration(seconds: 1));
      if (!mounted) return false;
      if (_resendSeconds > 0) {
        setState(() => _resendSeconds--);
        return true;
      }
      return false;
    });
  }

  @override
  void dispose() {
    _otpController.dispose();
    super.dispose();
  }

  Future<void> _verifyAndRegister() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() {
      _isLoading = true;
      _errorMessage = '';
    });

    String currentStep = 'Verifying OTP';

    try {
      // Step 1: Verify OTP via Supabase
      currentStep = 'Verifying OTP';
      print('Step 1: Verifying OTP for ${widget.phoneNumber}');
      final response = await _supabaseAuth.verifyOtp(
        phoneNumber: widget.phoneNumber,
        otpCode: _otpController.text.trim(),
      );

      if (response.user == null) {
        throw Exception('OTP verification failed - no user returned');
      }
      print('Step 1 Success: OTP verified');

      // Step 2: Create Supabase account with email/password
      currentStep = 'Creating account';
      final email = widget.registrationData['email'] as String;
      final password = widget.registrationData['password'] as String;

      print('Step 2: Creating Supabase account for $email');
      final supabase = Supabase.instance.client;
      final authResponse = await supabase.auth.signUp(
        email: email,
        password: password,
        data: {
          'phone': widget.phoneNumber,
          'name': widget.registrationData['name'],
          'role': widget.isDonor ? 'donor' : 'ngo',
        },
      );

      if (authResponse.user == null) {
        throw Exception('Failed to create account');
      }
      final supabaseUid = authResponse.user!.id;
      print('Step 2 Success: Supabase account created with UID: $supabaseUid');

      // Step 3: Create user profile in Supabase
      currentStep = 'Saving profile';
      final supabaseDb = SupabaseDatabaseService();

      print('Step 3: Creating Supabase profile');
      if (widget.isDonor) {
        // Create donor profile in donors table
        await supabaseDb.createDonorProfile(
          name: widget.registrationData['name'],
          email: email,
          phone: widget.phoneNumber,
          latitude: widget.registrationData['latitude']?.toDouble(),
          longitude: widget.registrationData['longitude']?.toDouble(),
        );
      } else {
        // NGO profile - Upload documents first
        String? regCertUrl;
        String? addressProofUrl;
        String? identityProofUrl;

        final supabaseUserId = authResponse.user!.id;

        // Upload documents if available
        if (widget.registrationData['regCertificate'] != null) {
          currentStep = 'Uploading registration certificate';
          final XFile file = widget.registrationData['regCertificate'];
          final bytes = await file.readAsBytes();
          regCertUrl = await supabaseDb.uploadDocument(
            fileBytes: bytes,
            fileName: 'reg_cert.jpg',
            userId: supabaseUserId,
            docType: 'reg_cert',
          );
        }

        if (widget.registrationData['addressProof'] != null) {
          currentStep = 'Uploading address proof';
          final XFile file = widget.registrationData['addressProof'];
          final bytes = await file.readAsBytes();
          addressProofUrl = await supabaseDb.uploadDocument(
            fileBytes: bytes,
            fileName: 'address_proof.jpg',
            userId: supabaseUserId,
            docType: 'address_proof',
          );
        }

        if (widget.registrationData['identityProof'] != null) {
          currentStep = 'Uploading identity proof';
          final XFile file = widget.registrationData['identityProof'];
          final bytes = await file.readAsBytes();
          identityProofUrl = await supabaseDb.uploadDocument(
            fileBytes: bytes,
            fileName: 'identity_proof.jpg',
            userId: supabaseUserId,
            docType: 'identity_proof',
          );
        }

        // Create NGO profile in ngos table
        currentStep = 'Saving NGO profile';
        await supabaseDb.createNgoProfile(
          name: widget.registrationData['name'],
          email: email,
          phone: widget.phoneNumber,
          ngoName: widget.registrationData['ngoName'],
          registrationNumber: widget.registrationData['registrationNumber'],
          address: widget.registrationData['address'],
          mission: widget.registrationData['mission'],
          latitude: widget.registrationData['latitude']?.toDouble(),
          longitude: widget.registrationData['longitude']?.toDouble(),
          regCertificateUrl: regCertUrl,
          addressProofUrl: addressProofUrl,
          identityProofUrl: identityProofUrl,
        );
      }
      print('Step 3 Success: Profile created in Supabase');

      if (!mounted) return;

      // Step 4: Show success and navigate
      showSuccessDialog(
        context,
        message: 'Registration Successful! Phone verified.',
        onCompleted: () {
          if (widget.isDonor) {
            Navigator.of(context).pushAndRemoveUntil(
              MaterialPageRoute(builder: (context) => const DonorHome()),
              (route) => false,
            );
          } else {
            Navigator.of(context).pushAndRemoveUntil(
              MaterialPageRoute(builder: (context) => const NgoDashboard()),
              (route) => false,
            );
          }
        },
      );
    } on AuthException catch (e) {
      print('Supabase Auth Error: ${e.message}');
      String message = 'Registration failed at: $currentStep';
      if (e.message.contains('already registered') ||
          e.message.contains('already been registered')) {
        message = 'This email is already registered. Please login instead.';
      } else if (e.message.contains('weak') || e.message.contains('password')) {
        message = 'Password is too weak. Use at least 6 characters.';
      } else if (e.message.contains('invalid') && e.message.contains('email')) {
        message = 'Invalid email address format.';
      } else {
        message = 'Error: ${e.message}';
      }
      setState(() {
        _isLoading = false;
        _errorMessage = message;
      });
    } catch (e) {
      print('Registration Error at $currentStep: $e');
      String errorDetail = e.toString();
      // Extract meaningful part of error
      if (errorDetail.contains('Token has expired')) {
        errorDetail = 'OTP has expired. Please request a new code.';
      } else if (errorDetail.contains('Invalid')) {
        errorDetail = 'Invalid OTP code. Please check and try again.';
      } else {
        errorDetail =
            '$currentStep failed: ${errorDetail.split(':').last.trim()}';
      }
      setState(() {
        _isLoading = false;
        _errorMessage = errorDetail;
      });
    }
  }

  Future<void> _resendCode() async {
    if (_resendSeconds > 0) return;

    setState(() {
      _isLoading = true;
      _errorMessage = '';
    });

    try {
      await _supabaseAuth.resendOtp(widget.phoneNumber);
      _startTimer();
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('OTP resent successfully!'),
            backgroundColor: kPrimaryGreen,
          ),
        );
      }
    } catch (e) {
      setState(() {
        _errorMessage = 'Failed to resend OTP.';
      });
    } finally {
      setState(() {
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.black),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Verify Your Phone',
                style: TextStyle(
                  fontSize: 28,
                  fontWeight: FontWeight.w900,
                  color: Colors.black,
                ),
              ),
              const SizedBox(height: 12),
              Text.rich(
                TextSpan(
                  text: 'Enter the 6-digit code sent to ',
                  style: TextStyle(fontSize: 16, color: Colors.grey.shade600),
                  children: [
                    TextSpan(
                      text: widget.phoneNumber,
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        color: Colors.black,
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 40),

              // OTP Input
              Form(
                key: _formKey,
                child: TextFormField(
                  controller: _otpController,
                  keyboardType: TextInputType.number,
                  textAlign: TextAlign.center,
                  maxLength: 6,
                  style: const TextStyle(
                    fontSize: 28,
                    fontWeight: FontWeight.bold,
                    letterSpacing: 16,
                  ),
                  inputFormatters: [
                    FilteringTextInputFormatter.digitsOnly,
                    LengthLimitingTextInputFormatter(6),
                  ],
                  decoration: InputDecoration(
                    hintText: '• • • • • •',
                    hintStyle: TextStyle(
                      letterSpacing: 16,
                      color: Colors.grey.shade400,
                    ),
                    counterText: '',
                    contentPadding: const EdgeInsets.symmetric(vertical: 20),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(16),
                      borderSide: BorderSide(color: Colors.grey.shade300),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(16),
                      borderSide: const BorderSide(
                        color: kPrimaryGreen,
                        width: 2,
                      ),
                    ),
                  ),
                  validator: (value) {
                    if (value == null || value.length != 6) {
                      return 'Please enter the 6-digit code';
                    }
                    return null;
                  },
                ),
              ),

              if (_errorMessage.isNotEmpty)
                Padding(
                  padding: const EdgeInsets.only(top: 16),
                  child: Text(
                    _errorMessage,
                    style: const TextStyle(
                      color: Colors.red,
                      fontWeight: FontWeight.w500,
                    ),
                    textAlign: TextAlign.center,
                  ),
                ),

              const SizedBox(height: 30),

              // Resend
              Center(
                child: Column(
                  children: [
                    Text(
                      "Didn't receive the code?",
                      style: TextStyle(color: Colors.grey.shade600),
                    ),
                    const SizedBox(height: 8),
                    GestureDetector(
                      onTap: _resendSeconds == 0 ? _resendCode : null,
                      child: Text(
                        _resendSeconds > 0
                            ? 'Resend in 0:${_resendSeconds.toString().padLeft(2, '0')}'
                            : 'Resend OTP',
                        style: TextStyle(
                          color: _resendSeconds == 0
                              ? kPrimaryGreen
                              : Colors.grey,
                          fontWeight: FontWeight.bold,
                          decoration: _resendSeconds == 0
                              ? TextDecoration.underline
                              : null,
                        ),
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 40),

              // Verify Button
              SizedBox(
                width: double.infinity,
                height: 56,
                child: ElevatedButton(
                  onPressed: _isLoading ? null : _verifyAndRegister,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: kPrimaryGreen,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                    ),
                  ),
                  child: _isLoading
                      ? const CircularProgressIndicator(color: Colors.white)
                      : const Text(
                          'Verify & Complete Registration',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                            color: Colors.white,
                          ),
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
