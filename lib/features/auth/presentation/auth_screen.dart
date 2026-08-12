import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/theme/app_theme.dart';
import '../providers/auth_provider.dart';

class AuthScreen extends ConsumerStatefulWidget {
  const AuthScreen({super.key});

  @override
  ConsumerState<AuthScreen> createState() => _AuthScreenState();
}

class _AuthScreenState extends ConsumerState<AuthScreen> {
  bool _isSignIn = true; // Toggle between Sign In and Sign Up
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _nameController = TextEditingController();

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    _nameController.dispose();
    super.dispose();
  }

  void _submit() async {
    final email = _emailController.text.trim();
    final password = _passwordController.text.trim();
    final name = _nameController.text.trim();

    if (email.isEmpty || password.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please enter email and password')),
      );
      return;
    }

    bool success = false;
    if (_isSignIn) {
      success = await ref.read(authProvider.notifier).login(email, password);
    } else {
      if (name.isEmpty) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Please enter your name')),
        );
        return;
      }
      success =
          await ref.read(authProvider.notifier).register(name, email, password);
    }

    if (success) {
      if (mounted) {
        context.go('/');
      }
    } else {
      final error = ref.read(authProvider).error;
      if (mounted && error != null) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(error)),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final authState = ref.watch(authProvider);

    return Scaffold(
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 32),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: 20),
              // Logo
              Container(
                width: 48,
                height: 48,
                decoration: const BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: LinearGradient(
                    colors: [Color(0xFFFFAA00), Color(0xFFF3BA2F)],
                  ),
                ),
                child: const Center(
                  child: Text('AT',
                      style: TextStyle(
                          fontWeight: FontWeight.w900,
                          color: Color(0xFF1E2329),
                          fontSize: 20)),
                ),
              ),
              const SizedBox(height: 32),
              Text(
                _isSignIn ? 'Welcome Back' : 'Create Account',
                style:
                    const TextStyle(fontSize: 28, fontWeight: FontWeight.w800),
              ),
              const SizedBox(height: 8),
              Text(
                _isSignIn
                    ? 'Sign in to access your dashboard'
                    : 'Join to start discovering premium setups',
                style: TextStyle(fontSize: 14, color: context.text2),
              ),
              const SizedBox(height: 40),

              // Inputs
              if (!_isSignIn) ...[
                _buildTextField(
                    'Full Name', Icons.person_outline, false, _nameController),
                const SizedBox(height: 16),
              ],
              _buildTextField('Email Address', Icons.email_outlined, false,
                  _emailController),
              const SizedBox(height: 16),
              _buildTextField(
                  'Password', Icons.lock_outline, true, _passwordController),

              if (_isSignIn) ...[
                const SizedBox(height: 12),
                Align(
                  alignment: Alignment.centerRight,
                  child: Text(
                    'Forgot Password?',
                    style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                        color: AppColors.yellow),
                  ),
                ),
              ],
              const SizedBox(height: 32),

              // Main Auth Button
              SizedBox(
                width: double.infinity,
                height: 54,
                child: ElevatedButton(
                  onPressed: authState.isLoading ? null : _submit,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.yellow,
                    foregroundColor: const Color(0xFF1E2329),
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12)),
                    elevation: 0,
                  ),
                  child: authState.isLoading
                      ? const CircularProgressIndicator(
                          color: Color(0xFF1E2329))
                      : Text(
                          _isSignIn ? 'Sign In' : 'Sign Up',
                          style: const TextStyle(
                              fontSize: 16, fontWeight: FontWeight.w700),
                        ),
                ),
              ),

              const SizedBox(height: 48),

              // Toggle
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    _isSignIn
                        ? "Don't have an account? "
                        : "Already have an account? ",
                    style: TextStyle(color: context.text2, fontSize: 14),
                  ),
                  GestureDetector(
                    onTap: () => setState(() {
                      _isSignIn = !_isSignIn;
                    }),
                    child: Text(
                      _isSignIn ? 'Sign Up' : 'Sign In',
                      style: const TextStyle(
                          color: AppColors.yellow,
                          fontWeight: FontWeight.w700,
                          fontSize: 14),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildTextField(String hint, IconData icon, bool obscure,
      TextEditingController controller) {
    return TextField(
      controller: controller,
      obscureText: obscure,
      style: TextStyle(color: context.text),
      decoration: InputDecoration(
        hintText: hint,
        hintStyle: TextStyle(color: context.text3, fontSize: 14),
        prefixIcon: Icon(icon, color: context.text2, size: 20),
        filled: true,
        fillColor: context.surface,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: context.border),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: context.border),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: AppColors.yellow, width: 1.5),
        ),
        contentPadding: const EdgeInsets.symmetric(vertical: 16),
      ),
    );
  }
}
