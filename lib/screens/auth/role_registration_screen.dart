// lib/screens/auth/role_registration_screen.dart
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../providers/user_provider.dart';
import '../../../models/user_model.dart';
import 'login_screen.dart' show customPrimary;

class RoleRegistrationScreen extends ConsumerStatefulWidget {
  const RoleRegistrationScreen({super.key});

  @override
  ConsumerState<RoleRegistrationScreen> createState() =>
      _RoleRegistrationScreenState();
}

class _RoleRegistrationScreenState
    extends ConsumerState<RoleRegistrationScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _confirmPasswordController = TextEditingController();

  UserRole _selectedRole = UserRole.donor; // Default to Donor

  bool _isLoading = false;
  String _errorMessage = '';

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    _confirmPasswordController.dispose();
    super.dispose();
  }

  // --- Email/Password Registration & Role Assignment Logic ---
  Future<void> _registerUser() async {
    if (!_formKey.currentState!.validate()) return;

    if (_passwordController.text != _confirmPasswordController.text) {
      setState(() {
        _errorMessage = 'Passwords do not match.';
      });
      return;
    }

    setState(() {
      _isLoading = true;
      _errorMessage = '';
    });

    try {
      // 1. Create user in Firebase Auth
      final UserCredential userCredential = await FirebaseAuth.instance
          .createUserWithEmailAndPassword(
            email: _emailController.text.trim(),
            password: _passwordController.text.trim(),
          );

      // 2. Update display name
      await userCredential.user!.updateDisplayName(_nameController.text.trim());

      // 3. Create Firestore user profile with the SELECTED role
      final userService = ref.read(userServiceProvider);

      // Create the initial model with the selected role
      final newUserModel = UserModel(
        uid: userCredential.user!.uid,
        email: _emailController.text.trim(),
        name: _nameController.text.trim(),
        role: _selectedRole, // Use the selected role directly
        profileImageUrl: userCredential.user!.photoURL,
      );

      // Explicitly write the user with the chosen role (instead of 'unassigned' default)
      await userService.updateUserRole(
        userCredential.user!.uid,
        _selectedRole.name,
      );

      // 4. Success: AuthChecker handles navigation based on the new UserModel state
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              'Registration successful as ${_selectedRole.toString().split('.').last}!',
            ),
          ),
        );
        Navigator.of(
          context,
        ).popUntil((route) => route.isFirst); // Go back to AuthChecker
      }
    } on FirebaseAuthException catch (e) {
      setState(() {
        _isLoading = false;
        _errorMessage = e.message ?? 'Registration failed.';
      });
    } catch (e) {
      setState(() {
        _isLoading = false;
        _errorMessage = 'An unexpected error occurred: ${e.toString()}';
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    const surfaceColor = Colors.white;
    const textColor = Color(0xFF111A22);
    final hintColor = Colors.grey.shade400;

    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              // --- Header/Back Button ---
              Align(
                alignment: Alignment.centerLeft,
                child: IconButton(
                  icon: const Icon(
                    Icons.arrow_back,
                    size: 24,
                    color: Colors.black87,
                  ),
                  onPressed: () => Navigator.of(context).pop(),
                  style: IconButton.styleFrom(
                    backgroundColor: Colors.grey.shade100,
                  ),
                ),
              ),
              const SizedBox(height: 16),

              Text(
                'Create Your Account',
                style: Theme.of(context).textTheme.headlineMedium!.copyWith(
                  fontWeight: FontWeight.w900,
                  letterSpacing: -0.5,
                  color: Colors.black87,
                ),
              ),
              const SizedBox(height: 8),
              const Text(
                'Join the community of changemakers today!',
                style: TextStyle(fontSize: 16, color: Colors.grey),
              ),

              const SizedBox(height: 30),

              // --- Registration Form ---
              Form(
                key: _formKey,
                child: Column(
                  children: [
                    // Full Name
                    _buildTextField(
                      controller: _nameController,
                      hintText: 'Enter your full name',
                      keyboardType: TextInputType.name,
                      surfaceColor: surfaceColor,
                      textColor: textColor,
                      hintColor: hintColor,
                      validator: (value) => value == null || value.isEmpty
                          ? 'Please enter your full name.'
                          : null,
                    ),
                    const SizedBox(height: 16),

                    // Email Address
                    _buildTextField(
                      controller: _emailController,
                      hintText: 'Enter your email address',
                      keyboardType: TextInputType.emailAddress,
                      surfaceColor: surfaceColor,
                      textColor: textColor,
                      hintColor: hintColor,
                      validator: (value) =>
                          (value == null ||
                              !value.contains('@') ||
                              !value.contains('.'))
                          ? 'Enter a valid email address.'
                          : null,
                    ),
                    const SizedBox(height: 16),

                    // Password
                    _buildPasswordField(
                      controller: _passwordController,
                      hintText: 'Create a password',
                      surfaceColor: surfaceColor,
                      textColor: textColor,
                      hintColor: hintColor,
                      validator: (value) => (value == null || value.length < 6)
                          ? 'Password must be at least 6 characters.'
                          : null,
                    ),
                    const SizedBox(height: 16),

                    // Confirm Password
                    _buildPasswordField(
                      controller: _confirmPasswordController,
                      hintText: 'Confirm your password',
                      surfaceColor: surfaceColor,
                      textColor: textColor,
                      hintColor: hintColor,
                      validator: (value) {
                        if (value == null || value.isEmpty)
                          return 'Please confirm your password.';
                        if (value != _passwordController.text)
                          return 'Passwords do not match.';
                        return null;
                      },
                    ),
                    const SizedBox(height: 30),

                    // --- Role Selection ---
                    const Align(
                      alignment: Alignment.centerLeft,
                      child: Text(
                        'Registering as:',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                    const SizedBox(height: 10),
                    Row(
                      children: [
                        Expanded(
                          child: _buildRoleChip(UserRole.donor, 'Donor'),
                        ),
                        const SizedBox(width: 15),
                        Expanded(
                          child: _buildRoleChip(
                            UserRole.ngo,
                            'NGO/Organization',
                          ),
                        ),
                      ],
                    ),

                    const SizedBox(height: 30),

                    // Error Message Display
                    if (_errorMessage.isNotEmpty)
                      Padding(
                        padding: const EdgeInsets.only(bottom: 20),
                        child: Text(
                          _errorMessage,
                          style: const TextStyle(
                            color: Colors.red,
                            fontWeight: FontWeight.bold,
                          ),
                          textAlign: TextAlign.center,
                        ),
                      ),

                    // Sign Up Now Button
                    ElevatedButton(
                      onPressed: _isLoading ? null : _registerUser,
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
                          ? const CircularProgressIndicator(color: Colors.white)
                          : const Text(
                              'Sign Up Now',
                              style: TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 20),

              // --- Login Link ---
              TextButton(
                onPressed: () => Navigator.of(context).pop(),
                child: Text.rich(
                  TextSpan(
                    text: 'Already have an account? ',
                    style: TextStyle(color: Colors.grey.shade600, fontSize: 14),
                    children: [
                      TextSpan(
                        text: 'Login',
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          color: customPrimary,
                          decoration: TextDecoration.underline,
                        ),
                      ),
                    ],
                  ),
                ),
              ),

              const SizedBox(height: 40),

              // Footer (Terms & Privacy Policy)
            ],
          ),
        ),
      ),
    );
  }

  // --- Helper Widgets (FIXED IMPLEMENTATION) ---

  Widget _buildRoleChip(UserRole role, String label) {
    final isSelected = _selectedRole == role;
    return InkWell(
      onTap: () {
        setState(() {
          _selectedRole = role;
        });
      },
      child: Container(
        height: 50,
        decoration: BoxDecoration(
          color: isSelected
              ? customPrimary.withOpacity(0.1)
              : Colors.grey.shade100,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: isSelected ? customPrimary : Colors.grey.shade300,
            width: isSelected ? 2.0 : 1.0,
          ),
        ),
        alignment: Alignment.center,
        child: Text(
          label,
          style: TextStyle(
            color: isSelected ? customPrimary : Colors.grey.shade700,
            fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
          ),
        ),
      ),
    );
  }

  Widget _buildTextField({
    required TextEditingController controller,
    required String hintText,
    required TextInputType keyboardType,
    required Color surfaceColor,
    required Color textColor,
    required Color hintColor,
    String? Function(String?)? validator,
  }) {
    return TextFormField(
      controller: controller,
      keyboardType: keyboardType,
      style: TextStyle(color: textColor),
      decoration: InputDecoration(
        hintText: hintText,
        hintStyle: TextStyle(color: hintColor),
        filled: true,
        fillColor: surfaceColor,
        prefixIcon: const Icon(Icons.person_outline, color: customPrimary),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16.0),
          borderSide: BorderSide(color: Colors.grey.shade300),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16.0),
          borderSide: BorderSide(color: Colors.grey.shade300),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16.0),
          borderSide: BorderSide(color: customPrimary, width: 2),
        ),
        contentPadding: const EdgeInsets.symmetric(
          vertical: 18.0,
          horizontal: 16.0,
        ),
      ),
      validator: validator,
    );
  }

  Widget _buildPasswordField({
    required TextEditingController controller,
    required String hintText,
    required Color surfaceColor,
    required Color textColor,
    required Color hintColor,
    String? Function(String?)? validator,
  }) {
    bool isVisible = false;

    return StatefulBuilder(
      builder: (context, setState) {
        return TextFormField(
          controller: controller,
          obscureText: !isVisible,
          style: TextStyle(color: textColor),
          decoration: InputDecoration(
            hintText: hintText,
            hintStyle: TextStyle(color: hintColor),
            filled: true,
            fillColor: surfaceColor,
            prefixIcon: const Icon(Icons.lock_outline, color: customPrimary),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(16.0),
              borderSide: BorderSide(color: Colors.grey.shade300),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(16.0),
              borderSide: BorderSide(color: Colors.grey.shade300),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(16.0),
              borderSide: BorderSide(color: customPrimary, width: 2),
            ),
            contentPadding: const EdgeInsets.symmetric(
              vertical: 18.0,
              horizontal: 16.0,
            ),
            suffixIcon: IconButton(
              icon: Icon(
                isVisible ? Icons.visibility : Icons.visibility_off,
                color: Colors.grey,
              ),
              onPressed: () {
                setState(() {
                  isVisible = !isVisible;
                });
              },
            ),
          ),
          validator: validator,
        );
      },
    );
  }
}
