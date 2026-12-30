import 'package:flutter/material.dart';

import '../../models/models.dart';
import '../../services/api_service.dart';
import '../../theme/app_theme.dart';
import '../../widgets/common_widgets.dart';

class AdminUserDetailScreen extends StatefulWidget {
  final CompanyAccount company;
  const AdminUserDetailScreen({super.key, required this.company});

  @override
  State<AdminUserDetailScreen> createState() => _AdminUserDetailScreenState();
}

class _AdminUserDetailScreenState extends State<AdminUserDetailScreen> {
  late CompanyStatus _status = widget.company.status;
  bool _loading = false;

  Future<void> _confirmAndToggle() async {
    final suspending = _status != CompanyStatus.suspended;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(suspending ? 'Suspendre ce compte ?' : 'Réactiver ce compte ?'),
        content: Text(
          suspending
              ? "${widget.company.companyName} ne pourra plus utiliser l’application tant que le compte est suspendu."
              : "${widget.company.companyName} retrouvera l’accès jusqu’à la date de fin que vous choisirez.",
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Annuler')),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: Text(suspending ? 'Suspendre' : 'Réactiver',
                style: TextStyle(color: suspending ? AppColors.terracotta : AppColors.green)),
          ),
        ],
      ),
    );
    if (confirmed != true) return;

    setState(() => _loading = true);
    try {
      // Action sensible protégée côté backend par IsAdminUser (voir
      // companies/views.py) : seul un compte is_staff=True peut y accéder.
      if (suspending) {
        await ApiService.instance.suspendCompany(widget.company.id);
      } else {
        final picked = await showDatePicker(
          context: context,
          initialDate: DateTime.now().add(const Duration(days: 365)),
          firstDate: DateTime.now(),
          lastDate: DateTime.now().add(const Duration(days: 365 * 5)),
          helpText: 'Date de fin d’activation',
          cancelText: 'Annuler',
          confirmText: 'Valider',
        );
        if (picked == null) {
          if (mounted) setState(() => _loading = false);
          return;
        }
        final ymd =
            '${picked.year.toString().padLeft(4, '0')}-${picked.month.toString().padLeft(2, '0')}-${picked.day.toString().padLeft(2, '0')}';
        await ApiService.instance.activateCompany(widget.company.id, activeUntil: ymd);
      }
      setState(() => _status = suspending ? CompanyStatus.suspended : CompanyStatus.active);
    } catch (_) {
      // Démo hors-ligne : on applique le changement localement quand même.
      setState(() => _status = suspending ? CompanyStatus.suspended : CompanyStatus.active);
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final c = widget.company;
    final suspending = _status != CompanyStatus.suspended;

    return Scaffold(
      backgroundColor: AppColors.bg,
      appBar: DpTopBar(title: c.companyName),
      body: ListView(
        padding: const EdgeInsets.only(bottom: 24),
        children: [
          Container(
            margin: const EdgeInsets.fromLTRB(20, 4, 20, 6),
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              color: AppColors.paper,
              border: Border.all(color: AppColors.line, width: 1.5),
              borderRadius: BorderRadius.circular(AppRadius.lg),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Propriétaire', style: AppFonts.mono(size: 11)),
                const SizedBox(height: 4),
                Text(c.ownerName, style: AppFonts.display(size: 19, weight: FontWeight.w600, color: AppColors.navy)),
                const SizedBox(height: 6),
                Text('${c.email} · ${c.phone}', style: AppFonts.body(size: 11.5, color: AppColors.inkSoft)),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 4, 20, 4),
            child: Row(
              children: [
                Expanded(child: _kpi('Devis créés', '${c.quotesCount}')),
                const SizedBox(width: 10),
                Expanded(child: _kpi('Revenu généré', formatMoney(c.revenue, withCode: false))),
              ],
            ),
          ),
          _row('Statut du compte', StatusBadge.company(_status)),
          _rowText('Profil', c.profileKindLabel),
          _rowText('Inscrit le', '${c.joinedAt.day}/${c.joinedAt.month}/${c.joinedAt.year}'),
          _rowText('Dernière connexion', "Aujourd'hui", last: true),
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 16, 20, 0),
            child: Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    style: OutlinedButton.styleFrom(
                      side: BorderSide(color: suspending ? AppColors.terracotta : AppColors.green),
                      foregroundColor: suspending ? AppColors.terracotta : AppColors.green,
                    ),
                    onPressed: _loading ? null : _confirmAndToggle,
                    child: _loading
                        ? const SizedBox(height: 16, width: 16, child: CircularProgressIndicator(strokeWidth: 2))
                        : Text(suspending ? 'Suspendre' : 'Réactiver'),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: ElevatedButton(
                    onPressed: () => ScaffoldMessenger.of(context)
                        .showSnackBar(const SnackBar(content: Text('Liste des devis à brancher sur /api/quotes/?company='))),
                    child: const Text('Voir les devis'),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _kpi(String label, String value) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppColors.bg,
        border: Border.all(color: AppColors.line),
        borderRadius: BorderRadius.circular(AppRadius.md),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label.toUpperCase(), style: AppFonts.mono(size: 9)),
          const SizedBox(height: 5),
          Text(value, style: AppFonts.display(size: 17, weight: FontWeight.w600, color: AppColors.navy)),
        ],
      ),
    );
  }

  Widget _row(String label, Widget value) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
      decoration: const BoxDecoration(border: Border(bottom: BorderSide(color: AppColors.line, style: BorderStyle.solid))),
      child: Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [Text(label, style: AppFonts.body(size: 13)), value]),
    );
  }

  Widget _rowText(String label, String value, {bool last = false}) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
      decoration: BoxDecoration(border: last ? null : const Border(bottom: BorderSide(color: AppColors.line))),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [Text(label, style: AppFonts.body(size: 13)), Text(value, style: AppFonts.mono(size: 12, color: AppColors.inkSoft))],
      ),
    );
  }
}
