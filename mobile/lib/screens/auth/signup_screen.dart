import 'package:flutter/material.dart';

import '../../services/api_service.dart';
import '../../services/app_settings.dart';
import 'access_blocked_screen.dart';
import '../../theme/app_theme.dart';
import '../../widgets/common_widgets.dart';

class SignupScreen extends StatefulWidget {
  const SignupScreen({super.key});

  @override
  State<SignupScreen> createState() => _SignupScreenState();
}

class _SignupScreenState extends State<SignupScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameCtrl = TextEditingController();
  final _companyCtrl = TextEditingController();
  final _emailCtrl = TextEditingController();
  final _phoneCtrl = TextEditingController();
  final _passwordCtrl = TextEditingController();
  bool _obscure = true;
  bool _loading = false;
  String? _error;
  String? _profileKind;

  /// Politique de mot de passe minimale (alignée avec les validators Django) :
  /// au moins 8 caractères, une lettre et un chiffre.
  String? _validatePassword(String? v) {
    if (v == null || v.isEmpty) return 'Champ requis';
    if (v.length < 8) return 'Au moins 8 caractères';
    if (!RegExp(r'[A-Za-z]').hasMatch(v) || !RegExp(r'[0-9]').hasMatch(v)) {
      return 'Doit contenir des lettres et des chiffres';
    }
    return null;
  }

  Future<void> _submit() async {
    if (_profileKind == null) {
      setState(() => _error = 'Choisissez Prestataire ou Commerçant.');
      return;
    }
    if (!_formKey.currentState!.validate()) return;
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      await ApiService.instance.register(
        email: _emailCtrl.text.trim(),
        username: _nameCtrl.text.trim(),
        phone: _phoneCtrl.text.trim(),
        password: _passwordCtrl.text,
        companyName: _companyCtrl.text.trim(),
        profileKind: _profileKind!,
      );
      AppSettings.instance.applyFromMap(ApiService.instance.lastMe);
      if (!mounted) return;
      Navigator.of(context).pushAndRemoveUntil(
        MaterialPageRoute(builder: (_) => homeAfterAuth()),
        (route) => false,
      );
    } catch (e) {
      setState(() => _error = e.toString());
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    _companyCtrl.dispose();
    _emailCtrl.dispose();
    _phoneCtrl.dispose();
    _passwordCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: const DpTopBar(title: 'Créer un compte'),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(28, 8, 28, 24),
          child: Form(
            key: _formKey,
            autovalidateMode: AutovalidateMode.onUserInteraction,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text('VOTRE MÉTIER', style: AppFonts.mono(size: 10.5, weight: FontWeight.w600).copyWith(letterSpacing: 1)),
                const SizedBox(height: 8),
                Row(
                  children: [
                    _kindCard(
                      value: 'prestataire',
                      title: 'Prestataire',
                      subtitle: 'Devis, offres, factures',
                      icon: Icons.description_outlined,
                    ),
                    const SizedBox(width: 10),
                    _kindCard(
                      value: 'commercant',
                      title: 'Commerçant',
                      subtitle: 'Boutiques, stock, caisse',
                      icon: Icons.storefront_outlined,
                    ),
                  ],
                ),
                const SizedBox(height: 18),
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
                _field('NOM COMPLET', _nameCtrl, hint: 'Mamadou Diallo'),
                _field('ENTREPRISE', _companyCtrl, hint: 'MEDO SARL'),
                _field(
                  'EMAIL', _emailCtrl,
                  hint: 'vous@exemple.com',
                  keyboardType: TextInputType.emailAddress,
                  validator: (v) {
                    if (v == null || v.trim().isEmpty) return 'Champ requis';
                    final ok = RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$').hasMatch(v.trim());
                    return ok ? null : 'Email invalide';
                  },
                ),
                _field('TÉLÉPHONE', _phoneCtrl, hint: '+224 6XX XX XX XX', keyboardType: TextInputType.phone),
                Text('MOT DE PASSE', style: AppFonts.mono(size: 10.5, weight: FontWeight.w600).copyWith(letterSpacing: 1)),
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
                  validator: _validatePassword,
                ),
                const SizedBox(height: 4),
                Padding(
                  padding: const EdgeInsets.only(bottom: 16),
                  child: Text('Minimum 8 caractères, avec lettres et chiffres.',
                      style: AppFonts.body(size: 11, color: AppColors.inkSoft)),
                ),
                ElevatedButton(
                  onPressed: _loading ? null : _submit,
                  child: _loading
                      ? const SizedBox(height: 18, width: 18, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white))
                      : const Text('Créer mon compte'),
                ),
                const SizedBox(height: 14),
                Center(
                  child: TextButton(
                    onPressed: () => Navigator.pop(context),
                    child: Text('Déjà inscrit ? Se connecter',
                        style: AppFonts.body(size: 12.5, weight: FontWeight.w600, color: AppColors.gold)),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _kindCard({
    required String value,
    required String title,
    required String subtitle,
    required IconData icon,
  }) {
    final selected = _profileKind == value;
    return Expanded(
      child: InkWell(
        onTap: () => setState(() {
          _profileKind = value;
          _error = null;
        }),
        borderRadius: BorderRadius.circular(AppRadius.md),
        child: Container(
          padding: const EdgeInsets.fromLTRB(12, 14, 12, 14),
          decoration: BoxDecoration(
            color: selected ? AppColors.navy : AppColors.paper,
            borderRadius: BorderRadius.circular(AppRadius.md),
            border: Border.all(color: selected ? AppColors.navy : AppColors.line, width: 1.5),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(icon, size: 22, color: selected ? AppColors.gold : AppColors.navy),
              const SizedBox(height: 10),
              Text(
                title,
                style: AppFonts.body(size: 13.5, weight: FontWeight.w600, color: selected ? AppColors.paper : AppColors.navy),
              ),
              const SizedBox(height: 4),
              Text(
                subtitle,
                style: AppFonts.mono(size: 10, color: selected ? AppColors.goldLight : AppColors.inkSoft),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _field(
    String label,
    TextEditingController ctrl, {
    String? hint,
    TextInputType? keyboardType,
    String? Function(String?)? validator,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: AppFonts.mono(size: 10.5, weight: FontWeight.w600).copyWith(letterSpacing: 1)),
          const SizedBox(height: 6),
          TextFormField(
            controller: ctrl,
            keyboardType: keyboardType,
            decoration: InputDecoration(hintText: hint),
            validator: validator ?? (v) => (v == null || v.trim().isEmpty) ? 'Champ requis' : null,
          ),
        ],
      ),
    );
  }
}
