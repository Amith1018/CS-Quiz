import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:provider/provider.dart';

import '../../../core/state/auth_state.dart';
import '../widgets/neon_auth_widgets.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _formKey = GlobalKey<FormState>();
  final _identifier = TextEditingController();
  final _password = TextEditingController();
  bool _hidePassword = true;
  bool _rememberMe = true;

  @override
  void dispose() {
    _identifier.dispose();
    _password.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final authState = context.watch<AuthState>();
    final compact = MediaQuery.sizeOf(context).height < 760;
    final fieldGap = compact ? 10.0 : 16.0;
    final sectionGap = compact ? 10.0 : 18.0;

    return NeonAuthShell(
      title: 'Welcome',
      accent: 'Back',
      subtitle: 'Placement prep sharpened for your next session',
      cinematic: true,
      form: NeonFormCard(
        icon: Icons.shield_rounded,
        title: 'Secure Login',
        subtitle: 'Login to continue your preparation',
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              NeonTextField(
                    controller: _identifier,
                    label: 'Email or phone',
                    hint: 'Enter your email or mobile number',
                    icon: Icons.account_circle_outlined,
                    keyboardType: TextInputType.emailAddress,
                    textInputAction: TextInputAction.next,
                    validator: _validateIdentifier,
                    autofillHints: const [],
                  )
                  .animate()
                  .fadeIn(delay: 120.ms)
                  .slideX(begin: -.08)
                  .then()
                  .shimmer(duration: 900.ms),
              SizedBox(height: fieldGap),
              NeonTextField(
                    controller: _password,
                    label: 'Password',
                    hint: 'Enter your password',
                    icon: Icons.lock_outline,
                    obscureText: _hidePassword,
                    validator: _validatePassword,
                    autofillHints: const [],
                    suffixIcon: IconButton(
                      onPressed: () {
                        setState(() => _hidePassword = !_hidePassword);
                      },
                      icon: Icon(
                        _hidePassword ? Icons.visibility : Icons.visibility_off,
                        color: Colors.white70,
                      ),
                    ),
                  )
                  .animate()
                  .fadeIn(delay: 180.ms)
                  .slideX(begin: .08)
                  .then()
                  .shimmer(duration: 900.ms),
              SizedBox(height: compact ? 6 : 12),
              Row(
                children: [
                  Checkbox(
                    value: _rememberMe,
                    onChanged: (value) {
                      setState(() => _rememberMe = value ?? true);
                    },
                  ),
                  const Expanded(
                    child: Text(
                      'Remember me',
                      style: TextStyle(color: Colors.white),
                    ),
                  ),
                  TextButton(
                    onPressed: null,
                    child: const Text('Forgot Password?'),
                  ),
                ],
              ),
              SizedBox(height: compact ? 8 : 12),
              NeonPrimaryButton(
                    onPressed: _login,
                    icon: Icons.login,
                    label: 'Login',
                    loading: authState.isLoading,
                  )
                  .animate()
                  .fadeIn(delay: 240.ms)
                  .scale(begin: const Offset(.98, .98)),
              SizedBox(height: sectionGap),
              const NeonDividerLabel(label: 'or continue with'),
              SizedBox(height: sectionGap),
              FilledButton.icon(
                style: FilledButton.styleFrom(
                  backgroundColor: Colors.white,
                  foregroundColor: const Color(0xFF1E293B),
                  padding: const EdgeInsets.symmetric(vertical: 15),
                ),
                onPressed: authState.isLoading ? null : _loginWithGoogle,
                icon: const Icon(Icons.g_mobiledata, size: 32),
                label: const Text('Continue with Google'),
              ),
              SizedBox(height: fieldGap),
              NeonOutlineButton(
                onPressed: authState.isLoading
                    ? null
                    : () => Navigator.of(context).pushNamed('/register'),
                icon: Icons.person_add_alt,
                label: 'Create new account',
              ),
            ],
          ),
        ),
      ).animate().fadeIn(delay: 160.ms).slideY(begin: .08),
    );
  }

  String? _validateIdentifier(String? value) {
    final identifier = value?.trim() ?? '';
    if (identifier.isEmpty) return 'Enter your email or phone number';
    if (identifier.contains('@')) {
      if (!identifier.contains('.')) return 'Enter a valid email';
      return null;
    }
    final digits = identifier.replaceAll(RegExp(r'\D'), '');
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

  Future<void> _login() async {
    if (!_formKey.currentState!.validate()) return;
    try {
      await context.read<AuthState>().signIn(
        identifier: _identifier.text,
        password: _password.text,
      );
      if (!mounted) return;
      await _showAuthPopup(
        title: 'Login successful',
        message: 'Welcome back to Amith\'s Quiz Center.',
        icon: Icons.check_circle,
        color: Colors.green,
      );
      if (!mounted) return;
      Navigator.of(context).pushReplacementNamed('/home');
    } on FirebaseAuthException catch (error) {
      _showErrorPopup(_authMessage(error));
    } catch (_) {
      _showErrorPopup('Unable to login right now');
    }
  }

  Future<void> _loginWithGoogle() async {
    try {
      await context.read<AuthState>().signInWithGoogle();
      if (!mounted) return;
      if (context.read<AuthState>().user == null) return;
      await _showAuthPopup(
        title: 'Google login successful',
        message: 'Your Google account is connected.',
        icon: Icons.check_circle,
        color: Colors.green,
      );
      if (!mounted) return;
      Navigator.of(context).pushReplacementNamed('/home');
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
      return 'Google sign-in was cancelled';
    }
    return 'Google sign-in needs Firebase Google provider and SHA setup';
  }

  String _authMessage(FirebaseAuthException error) {
    switch (error.code) {
      case 'invalid-email':
        return 'Enter a valid email address';
      case 'user-disabled':
        return 'This account has been disabled';
      case 'user-not-found':
      case 'wrong-password':
      case 'invalid-credential':
      case 'phone-not-found':
        return 'Email/phone or password is incorrect';
      default:
        return error.message ?? 'Unable to login right now';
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
      title: 'Login failed',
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
