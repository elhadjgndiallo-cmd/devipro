import 'package:flutter/material.dart';

import '../../theme/app_theme.dart';
import '../../widgets/common_widgets.dart';

class ForgotPasswordScreen extends StatefulWidget {
  const ForgotPasswordScreen({super.key});

  @override
  State<ForgotPasswordScreen> createState() => _ForgotPasswordScreenState();
}

class _ForgotPasswordScreenState extends State<ForgotPasswordScreen> {
  final _formKey = GlobalKey<FormState>();
  final _emailCtrl = TextEditingController();
  bool _sent = false;

  @override
  void dispose() {
    _emailCtrl.dispose();
    super.dispose();
  }

  void _submit() {
    if (!_formKey.currentState!.validate()) return;
    // Par sécurité, on affiche toujours le même message de confirmation,
    // que l'email existe ou non (pas d'énumération de comptes).
    setState(() => _sent = true);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: const DpTopBar(title: ''),
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 28),
            child: _sent ? _confirmation() : _form(),
          ),
        ),
      ),
    );
  }

  Widget _form() {
    return Form(
      key: _formKey,
      autovalidateMode: AutovalidateMode.onUserInteraction,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text('Mot de passe oublié',
              textAlign: TextAlign.center,
              style: AppFonts.display(size: 22, weight: FontWeight.w600, color: AppColors.navy)),
          const SizedBox(height: 6),
          Text('Recevez un lien de réinitialisation par email',
              textAlign: TextAlign.center, style: AppFonts.body(size: 13, color: AppColors.inkSoft)),
          const SizedBox(height: 30),
          Text('EMAIL', style: AppFonts.mono(size: 10.5, weight: FontWeight.w600).copyWith(letterSpacing: 1)),
          const SizedBox(height: 6),
          TextFormField(
            controller: _emailCtrl,
            keyboardType: TextInputType.emailAddress,
            decoration: const InputDecoration(hintText: 'vous@exemple.com'),
            validator: (v) {
              if (v == null || v.trim().isEmpty) return 'Champ requis';
              final ok = RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$').hasMatch(v.trim());
              return ok ? null : 'Email invalide';
            },
          ),
          const SizedBox(height: 20),
          ElevatedButton(onPressed: _submit, child: const Text('Envoyer le lien')),
        ],
      ),
    );
  }

  Widget _confirmation() {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        const Icon(Icons.mark_email_read_outlined, size: 48, color: AppColors.green),
        const SizedBox(height: 16),
        Text('Email envoyé',
            style: AppFonts.display(size: 20, weight: FontWeight.w600, color: AppColors.navy)),
        const SizedBox(height: 8),
        Text(
          "Si un compte existe pour ${_emailCtrl.text.trim()}, un lien de réinitialisation vient d'être envoyé.",
          textAlign: TextAlign.center,
          style: AppFonts.body(size: 13, color: AppColors.inkSoft),
        ),
        const SizedBox(height: 24),
        OutlinedButton(onPressed: () => Navigator.pop(context), child: const Text('Retour à la connexion')),
      ],
    );
  }
}
