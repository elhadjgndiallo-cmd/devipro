import 'package:flutter/material.dart';

import '../../models/models.dart';
import '../../services/api_service.dart';
import '../../theme/app_theme.dart';

String _ymd(DateTime d) =>
    '${d.year.toString().padLeft(4, '0')}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';

String _prettyDate(DateTime d) => '${d.day}/${d.month}/${d.year}';

Future<bool> showAdminAccountActions(BuildContext context, CompanyAccount company) async {
  final changed = await showModalBottomSheet<bool>(
    context: context,
    isScrollControlled: true,
    backgroundColor: AppColors.paper,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(18)),
    ),
    builder: (ctx) => _AdminAccountSheet(company: company),
  );
  return changed == true;
}

class _AdminAccountSheet extends StatefulWidget {
  final CompanyAccount company;
  const _AdminAccountSheet({required this.company});

  @override
  State<_AdminAccountSheet> createState() => _AdminAccountSheetState();
}

class _AdminAccountSheetState extends State<_AdminAccountSheet> {
  late CompanyAccount _company = widget.company;
  bool _busy = false;
  bool _changed = false;

  Future<void> _run(Future<void> Function() action, {String? success}) async {
    if (_busy) return;
    setState(() => _busy = true);
    try {
      await action();
      _changed = true;
      if (!mounted) return;
      if (success != null) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(success)));
      }
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('$e')));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _suspend() async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Suspendre ce compte ?'),
        content: Text('${_company.companyName} ne pourra plus utiliser l’application.'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Annuler')),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Suspendre', style: TextStyle(color: AppColors.terracotta)),
          ),
        ],
      ),
    );
    if (ok != true) return;
    await _run(() async {
      final raw = await ApiService.instance.suspendCompany(_company.id);
      if (raw is Map) {
        setState(() => _company = CompanyAccount.fromJson(Map<String, dynamic>.from(raw)));
      } else {
        setState(() => _company = _company.copyWith(status: CompanyStatus.suspended));
      }
    }, success: 'Compte suspendu');
  }

  Future<void> _activate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: DateTime.now().add(const Duration(days: 365)),
      firstDate: DateTime.now(),
      lastDate: DateTime.now().add(const Duration(days: 365 * 5)),
      helpText: 'Date de fin d’activation',
      cancelText: 'Annuler',
      confirmText: 'Valider',
    );
    if (picked == null) return;
    if (!mounted) return;
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Activer ce compte ?'),
        content: Text(
          '${_company.companyName} sera actif jusqu’au ${_prettyDate(picked)}.',
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Annuler')),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Activer', style: TextStyle(color: AppColors.green)),
          ),
        ],
      ),
    );
    if (ok != true) return;
    if (!mounted) return;
    await _run(() async {
      final raw = await ApiService.instance.activateCompany(_company.id, activeUntil: _ymd(picked));
      if (raw is Map) {
        setState(() => _company = CompanyAccount.fromJson(Map<String, dynamic>.from(raw)));
      } else {
        setState(() => _company = _company.copyWith(status: CompanyStatus.active, activeUntil: picked));
      }
    }, success: 'Compte activé jusqu’au ${_prettyDate(picked)}');
  }

  Future<void> _delete() async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Supprimer ce compte ?'),
        content: Text(
          'Cette action est définitive. ${_company.companyName}, ses devis et ses factures seront supprimés.',
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Annuler')),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Supprimer', style: TextStyle(color: AppColors.terracotta)),
          ),
        ],
      ),
    );
    if (ok != true) return;
    await _run(() async {
      await ApiService.instance.deleteCompany(_company.id);
      if (!mounted) return;
      Navigator.pop(context, true);
    }, success: 'Compte supprimé');
  }

  Future<void> _modify() async {
    final updated = await showDialog<CompanyAccount>(
      context: context,
      builder: (ctx) => _ModifyAccountDialog(company: _company),
    );
    if (updated == null) return;
    setState(() {
      _company = updated;
      _changed = true;
    });
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Compte modifié')));
  }

  @override
  Widget build(BuildContext context) {
    final bottom = MediaQuery.of(context).viewPadding.bottom;
    final until = _company.activeUntil;
    return SafeArea(
      child: Padding(
        padding: EdgeInsets.fromLTRB(20, 12, 20, bottom + 16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Center(
              child: Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(color: AppColors.line, borderRadius: BorderRadius.circular(4)),
              ),
            ),
            const SizedBox(height: 16),
            Text(_company.companyName, style: AppFonts.display(size: 20, weight: FontWeight.w600, color: AppColors.navy)),
            const SizedBox(height: 4),
            Text(
              '${_company.ownerName} · ${_company.email}',
              style: AppFonts.body(size: 12.5, color: AppColors.inkSoft),
            ),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 6,
              children: [
                _chip(_company.status.label, _company.status == CompanyStatus.suspended
                    ? AppColors.terracotta
                    : _company.status == CompanyStatus.active
                        ? AppColors.green
                        : AppColors.gold),
                if (_company.isStaff) _chip('Admin', AppColors.navy),
                if (until != null) _chip('Fin ${_prettyDate(until)}', AppColors.inkSoft),
              ],
            ),
            const SizedBox(height: 18),
            if (_busy) const LinearProgressIndicator(minHeight: 2, color: AppColors.terracotta),
            if (_busy) const SizedBox(height: 12),
            _action(
              icon: Icons.pause_circle_outline,
              label: 'Suspendre',
              color: AppColors.terracotta,
              onTap: _busy ? null : _suspend,
            ),
            _action(
              icon: Icons.delete_outline,
              label: 'Supprimer',
              color: AppColors.terracotta,
              onTap: _busy ? null : _delete,
            ),
            _action(
              icon: Icons.edit_outlined,
              label: 'Modifier',
              color: AppColors.navy,
              onTap: _busy ? null : _modify,
            ),
            _action(
              icon: Icons.check_circle_outline,
              label: 'Activer (date de fin)',
              color: AppColors.green,
              onTap: _busy ? null : _activate,
            ),
            const SizedBox(height: 8),
            TextButton(
              onPressed: () => Navigator.pop(context, _changed),
              child: const Text('Fermer'),
            ),
          ],
        ),
      ),
    );
  }

  Widget _chip(String label, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: color.withOpacity(0.12),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(label, style: AppFonts.mono(size: 10, color: color)),
    );
  }

  Widget _action({
    required IconData icon,
    required String label,
    required Color color,
    required VoidCallback? onTap,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: OutlinedButton.icon(
        onPressed: onTap,
        icon: Icon(icon, size: 18, color: color),
        label: Align(
          alignment: Alignment.centerLeft,
          child: Text(label, style: AppFonts.body(size: 14, weight: FontWeight.w600, color: color)),
        ),
        style: OutlinedButton.styleFrom(
          foregroundColor: color,
          side: BorderSide(color: color.withOpacity(0.35)),
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
          alignment: Alignment.centerLeft,
        ),
      ),
    );
  }
}

class _ModifyAccountDialog extends StatefulWidget {
  final CompanyAccount company;
  const _ModifyAccountDialog({required this.company});

  @override
  State<_ModifyAccountDialog> createState() => _ModifyAccountDialogState();
}

class _ModifyAccountDialogState extends State<_ModifyAccountDialog> {
  late final TextEditingController _name = TextEditingController(text: widget.company.companyName);
  late final TextEditingController _owner = TextEditingController(text: widget.company.ownerName);
  late final TextEditingController _phone = TextEditingController(text: widget.company.phone);
  late final TextEditingController _email = TextEditingController(text: widget.company.email);
  late bool _isStaff = widget.company.isStaff;
  bool _saving = false;
  String? _error;

  @override
  void dispose() {
    _name.dispose();
    _owner.dispose();
    _phone.dispose();
    _email.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    setState(() {
      _saving = true;
      _error = null;
    });
    try {
      final raw = await ApiService.instance.updateCompany(widget.company.id, {
        'company_name': _name.text.trim(),
        'owner_name': _owner.text.trim(),
        'owner_phone': _phone.text.trim(),
        'email': _email.text.trim(),
        'is_staff': _isStaff,
      });
      if (!mounted) return;
      if (raw is Map) {
        Navigator.pop(context, CompanyAccount.fromJson(Map<String, dynamic>.from(raw)));
      } else {
        Navigator.pop(context, widget.company.copyWith(
          companyName: _name.text.trim(),
          ownerName: _owner.text.trim(),
          phone: _phone.text.trim(),
          email: _email.text.trim(),
          isStaff: _isStaff,
        ));
      }
    } catch (e) {
      setState(() {
        _error = '$e';
        _saving = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Modifier le compte'),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (_error != null) ...[
              Text(_error!, style: AppFonts.body(size: 12, color: AppColors.terracotta)),
              const SizedBox(height: 10),
            ],
            TextField(
              controller: _name,
              decoration: const InputDecoration(labelText: 'Entreprise'),
            ),
            const SizedBox(height: 10),
            TextField(
              controller: _owner,
              decoration: const InputDecoration(labelText: 'Propriétaire'),
            ),
            const SizedBox(height: 10),
            TextField(
              controller: _phone,
              keyboardType: TextInputType.phone,
              decoration: const InputDecoration(labelText: 'Téléphone'),
            ),
            const SizedBox(height: 10),
            TextField(
              controller: _email,
              keyboardType: TextInputType.emailAddress,
              decoration: const InputDecoration(labelText: 'Email entreprise'),
            ),
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              title: Text('Rôle administrateur', style: AppFonts.body(size: 13.5)),
              subtitle: Text(
                'Peut gérer les autres comptes',
                style: AppFonts.mono(size: 10),
              ),
              value: _isStaff,
              activeColor: AppColors.terracotta,
              onChanged: (v) => setState(() => _isStaff = v),
            ),
          ],
        ),
      ),
      actions: [
        TextButton(onPressed: _saving ? null : () => Navigator.pop(context), child: const Text('Annuler')),
        TextButton(
          onPressed: _saving ? null : _save,
          child: _saving
              ? const SizedBox(width: 16, height: 16, child: CircularProgressIndicator(strokeWidth: 2))
              : const Text('Enregistrer'),
        ),
      ],
    );
  }
}
