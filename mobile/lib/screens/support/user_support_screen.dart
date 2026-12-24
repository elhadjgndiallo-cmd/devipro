import 'package:flutter/material.dart';

import '../../models/models.dart';
import '../../services/api_service.dart';
import '../../theme/app_theme.dart';
import '../../widgets/bottom_nav.dart';
import '../../widgets/common_widgets.dart';

class UserSupportScreen extends StatefulWidget {
  const UserSupportScreen({super.key});

  @override
  State<UserSupportScreen> createState() => _UserSupportScreenState();
}

class _UserSupportScreenState extends State<UserSupportScreen> {
  bool _loading = true;
  String? _error;
  List<SupportTicket> _tickets = [];

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final raw = await ApiService.instance.tickets(mine: true);
      if (!mounted) return;
      setState(() {
        _tickets = raw
            .whereType<Map>()
            .map((e) => SupportTicket.fromJson(Map<String, dynamic>.from(e)))
            .toList();
        _loading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _loading = false;
        _error = e.toString();
      });
    }
  }

  Future<void> _create() async {
    final created = await Navigator.of(context).push<bool>(
      MaterialPageRoute(builder: (_) => const _NewTicketScreen()),
    );
    if (created == true) _load();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.bg,
      appBar: const DpTopBar(title: 'Signalements'),
      floatingActionButton: DpFab(onPressed: _create),
      body: RefreshIndicator(
        onRefresh: _load,
        child: ListView(
          padding: const EdgeInsets.only(bottom: 88),
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 8, 20, 4),
              child: Text(
                'Déclarez un problème. Un administrateur le verra dans l’espace Support.',
                style: AppFonts.body(size: 13, color: AppColors.inkSoft),
              ),
            ),
            if (_loading)
              const Padding(
                padding: EdgeInsets.all(24),
                child: Center(child: CircularProgressIndicator()),
              ),
            if (_error != null && !_loading)
              Padding(
                padding: const EdgeInsets.all(20),
                child: Text(_error!, style: AppFonts.body(size: 13, color: AppColors.terracotta)),
              ),
            const SectionLabel('Mes signalements'),
            if (!_loading && _tickets.isEmpty)
              Padding(
                padding: const EdgeInsets.all(20),
                child: Text(
                  'Aucun signalement. Appuyez sur + pour en créer un.',
                  style: AppFonts.body(size: 13, color: AppColors.inkSoft),
                ),
              ),
            ..._tickets.map((t) => Container(
                  padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 13),
                  decoration: const BoxDecoration(border: Border(bottom: BorderSide(color: AppColors.line))),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Expanded(child: Text(t.subject, style: AppFonts.body(size: 13.5, weight: FontWeight.w600))),
                          StatusBadge(
                            label: t.status == TicketStatus.ouvert ? 'Ouvert' : 'Résolu',
                            color: t.status == TicketStatus.ouvert ? AppColors.gold : AppColors.green,
                          ),
                        ],
                      ),
                      const SizedBox(height: 4),
                      if (t.message.isNotEmpty)
                        Text(t.message, maxLines: 3, overflow: TextOverflow.ellipsis, style: AppFonts.body(size: 12.5, color: AppColors.inkSoft)),
                      const SizedBox(height: 4),
                      Text(t.timeAgo, style: AppFonts.mono(size: 10.5)),
                    ],
                  ),
                )),
          ],
        ),
      ),
    );
  }
}

class _NewTicketScreen extends StatefulWidget {
  const _NewTicketScreen();

  @override
  State<_NewTicketScreen> createState() => _NewTicketScreenState();
}

class _NewTicketScreenState extends State<_NewTicketScreen> {
  final _formKey = GlobalKey<FormState>();
  final _subject = TextEditingController();
  final _message = TextEditingController();
  bool _saving = false;
  String? _error;

  @override
  void dispose() {
    _subject.dispose();
    _message.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() {
      _saving = true;
      _error = null;
    });
    try {
      await ApiService.instance.createTicket(
        subject: _subject.text.trim(),
        message: _message.text.trim(),
      );
      if (!mounted) return;
      Navigator.pop(context, true);
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _saving = false;
        _error = e.toString();
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.bg,
      appBar: const DpTopBar(title: 'Nouveau signalement'),
      body: SafeArea(
        child: Form(
          key: _formKey,
          child: ListView(
            padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
            children: [
              if (_error != null) ...[
                Text(_error!, style: AppFonts.body(size: 13, color: AppColors.terracotta)),
                const SizedBox(height: 12),
              ],
              Text('OBJET', style: AppFonts.mono(size: 10.5, weight: FontWeight.w600).copyWith(letterSpacing: 1)),
              const SizedBox(height: 6),
              TextFormField(
                controller: _subject,
                textCapitalization: TextCapitalization.sentences,
                decoration: const InputDecoration(hintText: 'Ex. PDF ne se génère pas'),
                validator: (v) => (v == null || v.trim().isEmpty) ? 'Champ requis' : null,
              ),
              const SizedBox(height: 16),
              Text('MESSAGE', style: AppFonts.mono(size: 10.5, weight: FontWeight.w600).copyWith(letterSpacing: 1)),
              const SizedBox(height: 6),
              TextFormField(
                controller: _message,
                minLines: 5,
                maxLines: 10,
                textCapitalization: TextCapitalization.sentences,
                decoration: const InputDecoration(hintText: 'Décrivez le problème…'),
                validator: (v) => (v == null || v.trim().isEmpty) ? 'Champ requis' : null,
              ),
              const SizedBox(height: 24),
              ElevatedButton(
                onPressed: _saving ? null : _submit,
                child: _saving
                    ? const SizedBox(
                        height: 18,
                        width: 18,
                        child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
                      )
                    : const Text('Envoyer'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
