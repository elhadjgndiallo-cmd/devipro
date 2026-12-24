import 'package:flutter/material.dart';
import 'package:flutter/gestures.dart';

import '../../l10n/app_strings.dart';
import '../../services/api_service.dart';
import '../../services/app_settings.dart';
import 'access_blocked_screen.dart';
import '../../theme/app_theme.dart';
import '../../widgets/brand_logo.dart';
import '../../widgets/install_app_button.dart';
import 'forgot_password_screen.dart';
import 'signup_screen.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _formKey = GlobalKey<FormState>();
  final _emailCtrl = TextEditingController();
  final _passwordCtrl = TextEditingController();
  bool _obscure = true;
  bool _loading = false;
  String? _error;

  @override
  void dispose() {
    _emailCtrl.dispose();
    _passwordCtrl.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      await ApiService.instance.login(
        email: _emailCtrl.text.trim(),
        password: _passwordCtrl.text,
      );
      AppSettings.instance.applyFromMap(ApiService.instance.lastMe);
      if (!mounted) return;
      Navigator.of(context).pushAndRemoveUntil(
        MaterialPageRoute(builder: (_) => homeAfterAuth()),
        (route) => false,
      );
    } catch (e) {
      final msg = e.toString();
      final unreachable = msg.contains('SocketException') ||
          msg.contains('Failed host lookup') ||
          msg.contains('Connection refused') ||
          msg.contains('Connection timed out') ||
          msg.contains('ClientException') ||
          msg.contains('Network is unreachable');
      setState(() {
        _error = unreachable
            ? 'Impossible de joindre le serveur. Vérifiez que le téléphone et le PC sont sur le même Wi-Fi.'
            : msg;
      });
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 28),
            child: Form(
              key: _formKey,
              autovalidateMode: AutovalidateMode.onUserInteraction,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const SizedBox(height: 24),
                  const Center(child: BrandLogo(size: 84, radius: 20)),
                  const SizedBox(height: 18),
                  Text(S.t('welcomeBack'),
                      textAlign: TextAlign.center,
                      style: AppFonts.display(size: 26, weight: FontWeight.w700, color: AppColors.navy)),
                  const SizedBox(height: 6),
                  Text(S.t('loginSubtitle'),
                      textAlign: TextAlign.center, style: AppFonts.body(size: 13, color: AppColors.inkSoft)),
                  const SizedBox(height: 34),
                  if (_error != null) ...[
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: AppColors.terracotta.withOpacity(0.08),
                        borderRadius: BorderRadius.circular(AppRadius.sm),
                        border: Border.all(color: AppColors.terracotta.withOpacity(0.3)),
                      ),
                      child: Text(_error!, style: AppFonts.body(size: 12.5, color: AppColors.terracotta)),
                    ),
                    const SizedBox(height: 14),
                  ],
                  Text(S.t('email'), style: AppFonts.mono(size: 10.5, weight: FontWeight.w600).copyWith(letterSpacing: 1)),
                  const SizedBox(height: 6),
                  TextFormField(
                    controller: _emailCtrl,
                    keyboardType: TextInputType.emailAddress,
                    autocorrect: false,
                    decoration: const InputDecoration(hintText: 'vous@exemple.com'),
                    validator: (v) {
                      if (v == null || v.trim().isEmpty) return S.t('required');
                      final ok = RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$').hasMatch(v.trim());
                      if (!ok) return S.t('invalidEmail');
                      return null;
                    },
                  ),
                  const SizedBox(height: 16),
                  Text(S.t('password'),
                      style: AppFonts.mono(size: 10.5, weight: FontWeight.w600).copyWith(letterSpacing: 1)),
                  const SizedBox(height: 6),
                  TextFormField(
                    controller: _passwordCtrl,
                    obscureText: _obscure,
                    autocorrect: false,
                    decoration: InputDecoration(
                      hintText: '••••••••',
                      suffixIcon: IconButton(
                        icon: Icon(_obscure ? Icons.visibility_outlined : Icons.visibility_off_outlined, size: 20),
                        onPressed: () => setState(() => _obscure = !_obscure),
                      ),
                    ),
                    validator: (v) => (v == null || v.isEmpty) ? S.t('required') : null,
                    onFieldSubmitted: (_) => _submit(),
                  ),
                  Align(
                    alignment: Alignment.centerRight,
                    child: TextButton(
                      onPressed: () => Navigator.of(context)
                          .push(MaterialPageRoute(builder: (_) => const ForgotPasswordScreen())),
                      child: Text(S.t('forgotPassword'),
                          style: AppFonts.body(size: 11.5, weight: FontWeight.w600, color: AppColors.gold)),
                    ),
                  ),
                  const SizedBox(height: 6),
                  ElevatedButton(
                    onPressed: _loading ? null : _submit,
                    child: _loading
                        ? const SizedBox(
                            height: 18, width: 18,
                            child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
                          )
                        : Text(S.t('signIn')),
                  ),
                  const SizedBox(height: 12),
                  const InstallAppButton(),
                  const SizedBox(height: 16),
                  Center(
                    child: RichText(
                      text: TextSpan(
                        style: AppFonts.body(size: 12.5, color: AppColors.inkSoft),
                        children: [
                          TextSpan(text: S.t('noAccount')),
                          TextSpan(
                            text: S.t('createAccount'),
                            style: AppFonts.body(size: 12.5, weight: FontWeight.w600, color: AppColors.gold),
                            recognizer: TapGestureRecognizer()
                              ..onTap = () => Navigator.of(context)
                                  .push(MaterialPageRoute(builder: (_) => const SignupScreen())),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      TextButton(
                        onPressed: () => AppSettings.instance.setLanguage('fr'),
                        child: Text('FR', style: AppFonts.mono(size: 12, weight: FontWeight.w700, color: AppSettings.instance.language == 'fr' ? AppColors.navy : AppColors.inkSoft)),
                      ),
                      TextButton(
                        onPressed: () => AppSettings.instance.setLanguage('en'),
                        child: Text('EN', style: AppFonts.mono(size: 12, weight: FontWeight.w700, color: AppSettings.instance.language == 'en' ? AppColors.navy : AppColors.inkSoft)),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
