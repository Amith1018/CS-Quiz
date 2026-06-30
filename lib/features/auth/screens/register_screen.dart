import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:provider/provider.dart';

import '../../../core/state/auth_state.dart';
import '../widgets/neon_auth_widgets.dart';

class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final _formKey = GlobalKey<FormState>();
  final _name = TextEditingController();
  final _email = TextEditingController();
  final _phone = TextEditingController();
  final _password = TextEditingController();
  bool _hidePassword = true;

  @override
  void dispose() {
    _name.dispose();
    _email.dispose();
    _phone.dispose();
    _password.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final authState = context.watch<AuthState>();

    return NeonAuthShell(
      showBack: true,
      title: 'Start',
      accent: 'Smart',
      subtitle:
          'Create your account and unlock quizzes, mock interviews, coding drills, and ranks',
      form: NeonFormCard(
        icon: Icons.person_add_alt_1,
        title: 'Create Account',
        subtitle: 'Build your placement preparation profile',
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              NeonTextField(
                controller: _name,
                label: 'Name',
                hint: 'Enter your name',
                icon: Icons.person_outline,
                textInputAction: TextInputAction.next,
                validator: _validateName,
                autofillHints: const [],
                enableInteractiveSelection: false,
                showContextMenu: false,
              ).animate().fadeIn(delay: 100.ms).slideX(begin: -.04),
              const SizedBox(height: 14),
              NeonTextField(
                controller: _email,
                label: 'Email',
                hint: 'Enter your email',
                icon: Icons.mail_outline,
                keyboardType: TextInputType.emailAddress,
                textInputAction: TextInputAction.next,
                validator: _validateEmail,
                autofillHints: const [],
                enableInteractiveSelection: false,
                showContextMenu: false,
              ).animate().fadeIn(delay: 150.ms).slideX(begin: .04),
              const SizedBox(height: 14),
              NeonTextField(
                controller: _phone,
                label: 'Phone number',
                hint: 'Enter your mobile number',
                icon: Icons.phone_outlined,
                keyboardType: TextInputType.phone,
                textInputAction: TextInputAction.next,
                validator: _validatePhone,
                autofillHints: const [],
                enableInteractiveSelection: false,
                showContextMenu: false,
              ).animate().fadeIn(delay: 180.ms).slideX(begin: -.04),
              const SizedBox(height: 14),
              NeonTextField(
                controller: _password,
                label: 'Password',
                hint: 'Create password',
                icon: Icons.lock_outline,
                obscureText: _hidePassword,
                textInputAction: TextInputAction.next,
                validator: _validatePassword,
                autofillHints: const [],
                enableInteractiveSelection: false,
                showContextMenu: false,
                suffixIcon: IconButton(
                  onPressed: () {
                    setState(() => _hidePassword = !_hidePassword);
                  },
                  icon: Icon(
                    _hidePassword ? Icons.visibility : Icons.visibility_off,
                    color: Colors.white70,
                  ),
                ),
              ).animate().fadeIn(delay: 220.ms).slideX(begin: .04),
              const SizedBox(height: 20),
              NeonPrimaryButton(
                    onPressed: _register,
                    icon: Icons.person_add_alt,
                    label: 'Create account',
                    loading: authState.isLoading,
                  )
                  .animate()
                  .fadeIn(delay: 300.ms)
                  .scale(begin: const Offset(.98, .98)),
              const SizedBox(height: 16),
              const NeonDividerLabel(label: 'or continue with'),
              const SizedBox(height: 16),
              FilledButton.icon(
                style: FilledButton.styleFrom(
                  backgroundColor: Colors.white,
                  foregroundColor: const Color(0xFF1E293B),
                  padding: const EdgeInsets.symmetric(vertical: 15),
                ),
                onPressed: authState.isLoading ? null : _registerWithGoogle,
                icon: const Icon(Icons.g_mobiledata, size: 32),
                label: const Text('Sign up with Google'),
              ),
              const SizedBox(height: 14),
              NeonOutlineButton(
                onPressed: authState.isLoading
                    ? null
                    : () => Navigator.of(context).pop(),
                icon: Icons.login,
                label: 'Already have an account',
              ),
            ],
          ),
        ),
      ).animate().fadeIn(delay: 160.ms).slideY(begin: .08),
    );
  }

  String? _validateName(String? value) {
    if ((value?.trim() ?? '').isEmpty) return 'Enter your name';
    return null;
  }

  String? _validateEmail(String? value) {
    final email = value?.trim() ?? '';
    if (email.isEmpty) return 'Enter your email';
    if (!email.contains('@')) return 'Enter a valid email';
    return null;
  }

  String? _validatePhone(String? value) {
    final phone = value?.trim() ?? '';
    final digits = phone.replaceAll(RegExp(r'\D'), '');
    if (phone.isEmpty) return 'Enter your phone number';
    if (digits.length < 10 || digits.length > 15) {
      return 'Enter a valid phone number';
    }
    return null;
  }

  String? _validatePassword(String? value) {
    if ((value ?? '').length < 6) {
      return 'Password must be at least 6 characters';
    }
    return null;
  }

  Future<void> _register() async {
    if (!_formKey.currentState!.validate()) return;
    try {
      await context.read<AuthState>().register(
        displayName: _name.text,
        email: _email.text,
        phone: _phone.text,
        password: _password.text,
      );
      if (!mounted) return;
      await _showAuthPopup(
        title: 'Account created',
        message: 'Your account is ready. Start your placement preparation now.',
        icon: Icons.check_circle,
        color: Colors.green,
      );
      if (!mounted) return;
      Navigator.of(context).pushNamedAndRemoveUntil('/home', (_) => false);
    } on FirebaseAuthException catch (error) {
      _showErrorPopup(_authMessage(error));
    } catch (_) {
      _showErrorPopup('Unable to create account right now');
    }
  }

  Future<void> _registerWithGoogle() async {
    try {
      await context.read<AuthState>().signInWithGoogle();
      if (!mounted) return;
      if (context.read<AuthState>().user == null) return;
      await _showAuthPopup(
        title: 'Google account connected',
        message: 'Your account is ready. Start your placement preparation now.',
        icon: Icons.check_circle,
        color: Colors.green,
      );
      if (!mounted) return;
      Navigator.of(context).pushNamedAndRemoveUntil('/home', (_) => false);
    } on FirebaseAuthException catch (error) {
      if (_isAuthCancel(error.code)) return;
      _showErrorPopup(_authMessage(error));
    } on GoogleSignInException catch (error) {
      if (error.code == GoogleSignInExceptionCode.canceled) return;
      _showErrorPopup(_googleMessage(error));
    } catch (_) {
      _showErrorPopup('Unable to continue with Google right now');
    }
  }

  String _googleMessage(GoogleSignInException error) {
    if (error.code == GoogleSignInExceptionCode.canceled) {
      return 'Google sign-up was cancelled';
    }
    return 'Google sign-in needs Firebase Google provider and SHA setup';
  }

  String _authMessage(FirebaseAuthException error) {
    switch (error.code) {
      case 'email-already-in-use':
        return 'An account already exists for this email';
      case 'phone-already-in-use':
        return 'An account already exists for this phone number';
      case 'invalid-email':
        return 'Enter a valid email address';
      case 'weak-password':
        return 'Choose a stronger password';
      case 'operation-not-allowed':
        return 'Email registration is not enabled in Firebase';
      default:
        return error.message ?? 'Unable to create account right now';
    }
  }

  bool _isAuthCancel(String code) {
    return code == 'canceled' ||
        code == 'cancelled' ||
        code == 'web-context-cancelled' ||
        code == 'user-cancelled' ||
        code == 'missing-google-token';
  }

  void _showErrorPopup(String message) {
    if (!mounted) return;
    _showAuthPopup(
      title: 'Registration failed',
      message: message,
      icon: Icons.error_outline,
      color: Theme.of(context).colorScheme.error,
    );
  }

  Future<void> _showAuthPopup({
    required String title,
    required String message,
    required IconData icon,
    required Color color,
  }) {
    return showDialog<void>(
      context: context,
      builder: (context) {
        return AlertDialog(
          icon: Icon(icon, color: color, size: 34),
          title: Text(title),
          content: Text(message),
          actions: [
            FilledButton(
              onPressed: () => Navigator.of(context).pop(),
              child: const Text('OK'),
            ),
          ],
        );
      },
    );
  }
}
