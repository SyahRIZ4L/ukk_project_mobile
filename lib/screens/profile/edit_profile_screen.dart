import 'package:flutter/material.dart';
import 'package:fluttertoast/fluttertoast.dart';
import '../../services/auth_service.dart';
import '../../services/storage_service.dart';
import '../../utils/theme.dart';
import '../../widgets/custom_button.dart';
import '../../widgets/custom_text_field.dart';

class EditProfileScreen extends StatefulWidget {
  const EditProfileScreen({super.key});

  @override
  State<EditProfileScreen> createState() => _EditProfileScreenState();
}

class _EditProfileScreenState extends State<EditProfileScreen> {
  final _formKey = GlobalKey<FormState>();
  final StorageService _storage = StorageService();
  final AuthService _authService = AuthService();

  late TextEditingController _fullNameController;
  late TextEditingController _emailController;
  late TextEditingController _usernameController;
  final _passwordController = TextEditingController();
  final _confirmPasswordController = TextEditingController();

  bool _isLoading = false;
  bool _obscurePassword = true;
  bool _obscureConfirmPassword = true;

  @override
  void initState() {
    super.initState();
    _fullNameController = TextEditingController(text: _storage.getFullName());
    _emailController = TextEditingController(text: _storage.getEmail());
    _usernameController = TextEditingController(text: _storage.getUsername());
  }

  @override
  void dispose() {
    _fullNameController.dispose();
    _emailController.dispose();
    _usernameController.dispose();
    _passwordController.dispose();
    _confirmPasswordController.dispose();
    super.dispose();
  }

  Future<void> _updateProfile() async {
    if (!_formKey.currentState!.validate()) return;

    // Check password match if provided
    if (_passwordController.text.isNotEmpty &&
        _passwordController.text != _confirmPasswordController.text) {
      Fluttertoast.showToast(
        msg: 'Passwords do not match',
        backgroundColor: AppTheme.errorColor,
        textColor: Colors.white,
      );
      return;
    }

    setState(() => _isLoading = true);

    final result = await _authService.updateProfile(
      fullName: _fullNameController.text.trim(),
      email: _emailController.text.trim(),
      username:
          _usernameController.text.isNotEmpty
              ? _usernameController.text.trim()
              : null,
      password:
          _passwordController.text.isNotEmpty ? _passwordController.text : null,
    );

    setState(() => _isLoading = false);

    if (!mounted) return;

    if (result['success'] == true) {
      Fluttertoast.showToast(
        msg: 'Profile updated successfully!',
        backgroundColor: AppTheme.successColor,
        textColor: Colors.white,
      );

      Navigator.pop(context);
    } else {
      Fluttertoast.showToast(
        msg: result['message'] ?? 'Failed to update profile',
        backgroundColor: AppTheme.errorColor,
        textColor: Colors.white,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.backgroundColor,
      appBar: AppBar(title: const Text('Edit Profile')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Full Name
              CustomTextField(
                label: 'Full Name',
                controller: _fullNameController,
                prefixIcon: Icons.person,
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Please enter full name';
                  }
                  return null;
                },
              ),

              const SizedBox(height: 16),

              // Email
              CustomTextField(
                label: 'Email',
                controller: _emailController,
                keyboardType: TextInputType.emailAddress,
                prefixIcon: Icons.email,
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Please enter email';
                  }
                  if (!value.contains('@')) {
                    return 'Please enter a valid email';
                  }
                  return null;
                },
              ),

              const SizedBox(height: 16),

              // Username
              CustomTextField(
                label: 'Username (optional)',
                controller: _usernameController,
                prefixIcon: Icons.account_circle,
              ),

              const SizedBox(height: 24),

              const Text(
                'Change Password (optional)',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
              ),

              const SizedBox(height: 16),

              // New Password
              CustomTextField(
                label: 'New Password',
                hint: 'Leave blank to keep current password',
                controller: _passwordController,
                obscureText: _obscurePassword,
                prefixIcon: Icons.lock,
                suffixIcon: IconButton(
                  icon: Icon(
                    _obscurePassword ? Icons.visibility : Icons.visibility_off,
                  ),
                  onPressed: () {
                    setState(() => _obscurePassword = !_obscurePassword);
                  },
                ),
              ),

              const SizedBox(height: 16),

              // Confirm Password
              CustomTextField(
                label: 'Confirm New Password',
                controller: _confirmPasswordController,
                obscureText: _obscureConfirmPassword,
                prefixIcon: Icons.lock_outline,
                suffixIcon: IconButton(
                  icon: Icon(
                    _obscureConfirmPassword
                        ? Icons.visibility
                        : Icons.visibility_off,
                  ),
                  onPressed: () {
                    setState(
                      () => _obscureConfirmPassword = !_obscureConfirmPassword,
                    );
                  },
                ),
              ),

              const SizedBox(height: 24),

              // Update Button
              SizedBox(
                height: 48,
                child: CustomButton(
                  text: 'UPDATE PROFILE',
                  isLoading: _isLoading,
                  onPressed: _updateProfile,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
