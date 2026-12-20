import 'package:flutter/material.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter_platform_widgets/flutter_platform_widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:go_router/go_router.dart';
import 'package:venuemate_app/features/auth/providers/auth_controller.dart';

class LoginScreen extends ConsumerStatefulWidget {
  const LoginScreen({super.key});

  @override
  ConsumerState<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends ConsumerState<LoginScreen> {
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _nameController = TextEditingController();
  bool _isLogin = true;

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    _nameController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    final email = _emailController.text.trim();
    final password = _passwordController.text.trim();
    final name = _nameController.text.trim();

    if (email.isEmpty || password.isEmpty) return;
    if (!_isLogin && name.isEmpty) return;

    final controller = ref.read(authControllerProvider.notifier);
    bool success;
    if (_isLogin) {
      success = await controller.login(email, password);
    } else {
      success = await controller.register(email, password, name);
    }

    if (success && mounted) {
      context.go('/');
    } else if (!success && mounted) {
      _showError(ref.read(authControllerProvider).error.toString());
    }
  }

  void _showError(String error) {
    final cleanError = error.contains('invalid_credentials') 
      ? 'Invalid email or password. Please try again.' 
      : error.replaceAll('Exception: ', '').split(',')[0].replaceAll('AuthApiException(message: ', '');
      
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(cleanError, style: GoogleFonts.jost(fontWeight: FontWeight.w500)),
        backgroundColor: Colors.red[800],
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        margin: const EdgeInsets.all(20),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final authState = ref.watch(authControllerProvider);
    const primaryColor = Color(0xFF064E3B);
    const accentColor = Color(0xFFB45309);

    return PlatformScaffold(
      iosContentPadding: true,
      body: Container(
        decoration: const BoxDecoration(
          color: Color(0xFFF9FAFB),
        ),
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 40),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              const SizedBox(height: 100),
              // Enhanced Brand Section
              Hero(
                tag: 'logo',
                child: Container(
                  width: 90,
                  height: 90,
                  decoration: BoxDecoration(
                    color: primaryColor,
                    borderRadius: BorderRadius.circular(24),
                    boxShadow: [
                      BoxShadow(
                        color: primaryColor.withOpacity(0.2),
                        blurRadius: 20,
                        offset: const Offset(0, 10),
                      ),
                    ],
                  ),
                  child: const Icon(Icons.castle_rounded, 
                                   color: Color(0xFFFDE68A), size: 48),
                ),
              ),
              const SizedBox(height: 40),
              Text(
                'VenueMate',
                style: GoogleFonts.bodoniModa(
                  fontSize: 36,
                  fontWeight: FontWeight.w900,
                  color: primaryColor,
                  letterSpacing: 1.5,
                ),
              ),
              const SizedBox(height: 12),
              Text(
                'PREMIUM EVENT SPACES',
                style: GoogleFonts.jost(
                  fontSize: 12,
                  letterSpacing: 6,
                  fontWeight: FontWeight.w500,
                  color: Colors.grey[500],
                ),
              ),
              const SizedBox(height: 60),
              if (!_isLogin) ...[
                _buildInput(
                  controller: _nameController,
                  label: 'Full Name',
                  icon: Icons.person_outline_rounded,
                  hasError: authState.hasError,
                ),
                const SizedBox(height: 20),
              ],
              _buildInput(
                controller: _emailController,
                label: 'Email',
                icon: Icons.email_outlined,
                hasError: authState.hasError,
              ),
              const SizedBox(height: 20),
              _buildInput(
                controller: _passwordController,
                label: 'Password',
                icon: Icons.lock_outline_rounded,
                obscureText: true,
                hasError: authState.hasError,
              ),
              const SizedBox(height: 48),
              SizedBox(
                width: double.infinity,
                child: PlatformElevatedButton(
                  onPressed: authState.isLoading ? null : _submit,
                  material: (_, __) => MaterialElevatedButtonData(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: primaryColor,
                      foregroundColor: Colors.white,
                      elevation: 4,
                      shadowColor: primaryColor.withOpacity(0.4),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16),
                      ),
                      padding: const EdgeInsets.symmetric(vertical: 22),
                    ),
                  ),
                  cupertino: (_, __) => CupertinoElevatedButtonData(
                    padding: const EdgeInsets.symmetric(vertical: 20),
                    borderRadius: BorderRadius.circular(16),
                    color: primaryColor,
                  ),
                  child: authState.isLoading
                      ? const PlatformCircularProgressIndicator()
                      : Text(
                          _isLogin ? 'Sign In' : 'Join VenueMate',
                          style: const TextStyle(fontWeight: FontWeight.bold, letterSpacing: 1.1),
                        ),
                ),
              ),
              const SizedBox(height: 32),
              PlatformTextButton(
                onPressed: () => setState(() {
                  _isLogin = !_isLogin;
                  _emailController.clear();
                  _passwordController.clear();
                  _nameController.clear();
                }),
                child: RichText(
                  text: TextSpan(
                    style: GoogleFonts.jost(color: Colors.grey[600], fontSize: 14),
                    children: [
                      TextSpan(text: _isLogin ? "Don't have an account? " : "Already signed up? "),
                      TextSpan(
                        text: _isLogin ? 'Sign Up' : 'Log In',
                        style: const TextStyle(
                          color: primaryColor,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildInput({
    required TextEditingController controller,
    required String label,
    required IconData icon,
    bool obscureText = false,
    bool hasError = false,
  }) {
    const primaryColor = Color(0xFF064E3B);
    
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: hasError ? Colors.red.withOpacity(0.5) : Colors.transparent,
          width: 1.5,
        ),
        boxShadow: [
          BoxShadow(
            color: hasError 
              ? Colors.red.withOpacity(0.05) 
              : Colors.black.withOpacity(0.04),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: PlatformTextField(
        controller: controller,
        obscureText: obscureText,
        hintText: label,
        material: (_, __) => MaterialTextFieldData(
          decoration: InputDecoration(
            prefixIcon: Icon(icon, color: hasError ? Colors.red[300] : Colors.grey[400]),
            border: InputBorder.none,
            contentPadding: const EdgeInsets.symmetric(vertical: 20, horizontal: 20),
          ),
        ),
        cupertino: (_, __) => CupertinoTextFieldData(
          prefix: Padding(
            padding: const EdgeInsets.only(left: 16),
            child: Icon(icon, color: hasError ? Colors.red[300] : Colors.grey[400], size: 20),
          ),
          padding: const EdgeInsets.all(20),
          decoration: const BoxDecoration(
            border: Border.fromBorderSide(BorderSide.none),
          ),
        ),
      ),
    );
  }
}
