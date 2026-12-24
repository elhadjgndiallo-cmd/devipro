import 'package:flutter/material.dart';

import '../../models/models.dart';
import '../../services/api_service.dart';
import '../../theme/app_theme.dart';
import '../../widgets/common_widgets.dart';

class AdminSupportScreen extends StatefulWidget {
  const AdminSupportScreen({super.key});

  @override
  State<AdminSupportScreen> createState() => _AdminSupportScreenState();
}

class _AdminSupportScreenState extends State<AdminSupportScreen> {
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
      final raw = await ApiService.instance.tickets();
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

  Future<void> _open(SupportTicket ticket) async {
    final changed = await showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppColors.paper,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(18)),
      ),
      builder: (ctx) => _TicketSheet(ticket: ticket),
    );
    if (changed == true) _load();
  }

  @override
  Widget build(BuildContext context) {
    final open = _tickets.where((t) => t.status == TicketStatus.ouvert).length;

    return Scaffold(
      backgroundColor: AppColors.bg,
      appBar: AppBar(
        backgroundColor: AppColors.bg,
        elevation: 0,
        automaticallyImplyLeading: false,
        title: Text('Support', style: AppFonts.display(size: 20, weight: FontWeight.w600, color: AppColors.terracotta)),
      ),
      body: RefreshIndicator(
        onRefresh: _load,
        child: ListView(
          children: [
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
            SectionLabel('Signalements ouverts ($open)'),
            if (!_loading && _tickets.isEmpty)
              Padding(
                padding: const EdgeInsets.all(20),
                child: Text(
                  'Aucun signalement pour le moment.',
                  style: AppFonts.body(size: 13, color: AppColors.inkSoft),
                ),
              ),
            ..._tickets.map((t) => InkWell(
                  onTap: () => _open(t),
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 13),
                    decoration: const BoxDecoration(border: Border(bottom: BorderSide(color: AppColors.line))),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Expanded(child: Text(t.subject, style: AppFonts.body(size: 13, weight: FontWeight.w600))),
                            StatusBadge(
                              label: t.status == TicketStatus.ouvert ? 'Ouvert' : 'Résolu',
                              color: t.status == TicketStatus.ouvert ? AppColors.gold : AppColors.green,
                            ),
                          ],
                        ),
                        const SizedBox(height: 4),
                        Text('${t.company} · ${t.timeAgo}', style: AppFonts.mono(size: 10.5)),
                      ],
                    ),
                  ),
                )),
            const SizedBox(height: 24),
          ],
        ),
      ),
    );
  }
}

class _TicketSheet extends StatefulWidget {
  final SupportTicket ticket;
  const _TicketSheet({required this.ticket});

  @override
  State<_TicketSheet> createState() => _TicketSheetState();
}

class _TicketSheetState extends State<_TicketSheet> {
  bool _busy = false;

  Future<void> _resolve() async {
    setState(() => _busy = true);
    try {
      await ApiService.instance.resolveTicket(widget.ticket.id);
      if (!mounted) return;
      Navigator.pop(context, true);
    } catch (e) {
      if (!mounted) return;
      setState(() => _busy = false);
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('$e')));
    }
  }

  @override
  Widget build(BuildContext context) {
    final t = widget.ticket;
    final bottom = MediaQuery.of(context).viewPadding.bottom;
    return Padding(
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
          Text(t.subject, style: AppFonts.display(size: 18, weight: FontWeight.w600, color: AppColors.navy)),
          const SizedBox(height: 6),
          Text('${t.company} · ${t.timeAgo}', style: AppFonts.mono(size: 11, color: AppColors.inkSoft)),
          const SizedBox(height: 14),
          Text(
            t.message.isEmpty ? 'Aucun message.' : t.message,
            style: AppFonts.body(size: 14, color: AppColors.navy),
          ),
          const SizedBox(height: 18),
          if (t.status == TicketStatus.ouvert)
            ElevatedButton(
              onPressed: _busy ? null : _resolve,
              child: _busy
                  ? const SizedBox(height: 18, width: 18, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white))
                  : const Text('Marquer comme résolu'),
            )
          else
            Text('Ce signalement est déjà résolu.', style: AppFonts.body(size: 13, color: AppColors.green)),
          TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('Fermer')),
        ],
      ),
    );
  }
}
