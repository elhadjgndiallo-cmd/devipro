import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

import '../services/pwa_install.dart';
import '../theme/app_theme.dart';

class InstallAppButton extends StatefulWidget {
  final bool outlined;
  final bool onDark;

  const InstallAppButton({super.key, this.outlined = true, this.onDark = false});

  @override
  State<InstallAppButton> createState() => _InstallAppButtonState();
}

class _InstallAppButtonState extends State<InstallAppButton> {
  Timer? _poll;
  bool _standalone = true;
  bool _canPrompt = false;

  @override
  void initState() {
    super.initState();
    if (!kIsWeb) return;
    _refresh();
    _poll = Timer.periodic(const Duration(milliseconds: 800), (_) {
      if (!mounted) return;
      _refresh();
    });
  }

  void _refresh() {
    final standalone = pwaIsStandalone;
    final canPrompt = pwaCanInstall;
    if (standalone != _standalone || canPrompt != _canPrompt) {
      setState(() {
        _standalone = standalone;
        _canPrompt = canPrompt;
      });
    }
    if (standalone) _poll?.cancel();
  }

  @override
  void dispose() {
    _poll?.cancel();
    super.dispose();
  }

  Future<void> _install() async {
    if (_canPrompt) {
      final ok = await promptPwaInstall();
      if (!mounted) return;
      _refresh();
      if (ok) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Application installée')),
        );
        return;
      }
    }

    if (!mounted) return;
    await showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text('Installer DEVI PRO', style: AppFonts.display(size: 18)),
        content: Text(
          pwaIsIos
              ? 'Sur iPhone ou iPad : appuyez sur Partager (carré avec flèche), puis « Sur l’écran d’accueil ».'
              : 'Ouvrez le menu du navigateur (⋮ ou ⋯) puis choisissez « Installer l’application » ou « Ajouter à l’écran d’accueil ».',
          style: AppFonts.body(size: 13.5),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Compris'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (!kIsWeb || _standalone) return const SizedBox.shrink();

    final color = widget.onDark ? AppColors.goldLight : AppColors.navy;
    final child = Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Icon(Icons.download_rounded, size: 18, color: color),
        const SizedBox(width: 8),
        Text(
          'Installer l’application',
          style: AppFonts.body(size: 13.5, weight: FontWeight.w600, color: color),
        ),
      ],
    );

    if (widget.outlined) {
      return OutlinedButton(
        onPressed: _install,
        style: OutlinedButton.styleFrom(
          foregroundColor: color,
          side: BorderSide(color: color, width: 1.2),
          padding: const EdgeInsets.symmetric(vertical: 14),
        ),
        child: child,
      );
    }

    return ListTile(
      contentPadding: const EdgeInsets.symmetric(horizontal: 20),
      leading: const Icon(Icons.download_rounded, color: AppColors.navy),
      title: Text('Installer l’application', style: AppFonts.body(size: 13.5)),
      trailing: Text('→', style: AppFonts.mono(size: 11.5, color: AppColors.inkSoft)),
      onTap: _install,
    );
  }
}
