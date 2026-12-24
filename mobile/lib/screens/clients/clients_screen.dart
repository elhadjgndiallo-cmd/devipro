import 'package:flutter/material.dart';

import '../../l10n/app_strings.dart';
import '../../models/models.dart';
import '../../services/api_service.dart';
import '../../theme/app_theme.dart';
import '../../widgets/common_widgets.dart';

class ClientsScreen extends StatefulWidget {
  const ClientsScreen({super.key});

  @override
  State<ClientsScreen> createState() => _ClientsScreenState();
}

class _ClientsScreenState extends State<ClientsScreen> {
  String _query = '';
  List<Client> _clients = [];
  bool _loading = true;
  String? _error;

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
      final raw = await ApiService.instance.clients();
      final list = raw
          .whereType<Map>()
          .map((e) => Client.fromJson(Map<String, dynamic>.from(e)))
          .toList();
      if (!mounted) return;
      setState(() {
        _clients = list;
        _loading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _error = e.toString();
        _loading = false;
      });
    }
  }

  Future<void> _openNewClient() async {
    final created = await Navigator.of(context).push<Client>(
      MaterialPageRoute(builder: (_) => const NewClientScreen()),
    );
    if (created != null) {
      setState(() => _clients = [..._clients, created]);
    } else {
      await _load();
    }
  }

  @override
  Widget build(BuildContext context) {
    final clients = _clients
        .where((c) => _query.isEmpty || c.name.toLowerCase().contains(_query.toLowerCase()))
        .toList();

    return Scaffold(
      backgroundColor: AppColors.bg,
      appBar: AppBar(
        backgroundColor: AppColors.bg,
        elevation: 0,
        automaticallyImplyLeading: false,
        title: Text(S.t('clients'), style: AppFonts.display(size: 20, weight: FontWeight.w600)),
      ),
      body: RefreshIndicator(
        onRefresh: _load,
        child: ListView(
          padding: const EdgeInsets.only(bottom: 100),
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 4, 20, 4),
              child: TextField(
                onChanged: (v) => setState(() => _query = v),
                decoration: InputDecoration(
                  hintText: S.t('searchClient'),
                  prefixIcon: const Icon(Icons.search, size: 20, color: AppColors.inkSoft),
                ),
              ),
            ),
            if (_loading)
              const Padding(
                padding: EdgeInsets.all(40),
                child: Center(child: CircularProgressIndicator()),
              )
            else if (_error != null)
              Padding(
                padding: const EdgeInsets.all(20),
                child: Text(_error!, style: AppFonts.body(size: 13, color: AppColors.terracotta)),
              )
            else ...[
              SectionLabel(S.t('clientsCount').replaceAll('{n}', '${clients.length}')),
              if (clients.isEmpty)
                Padding(
                  padding: const EdgeInsets.all(20),
                  child: Text(S.t('noClients'),
                      style: AppFonts.body(size: 13, color: AppColors.inkSoft)),
                ),
              ...clients.map((c) => Container(
                    padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                    decoration: const BoxDecoration(border: Border(bottom: BorderSide(color: AppColors.line))),
                    child: Row(
                      children: [
                        InitialsAvatar(initials: c.initials, rounded: false, bg: AppColors.navy, fg: AppColors.paper, size: 40),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(c.name, style: AppFonts.body(size: 14, weight: FontWeight.w600)),
                              const SizedBox(height: 2),
                              Text(
                                c.phone.isEmpty ? (c.email.isEmpty ? '—' : c.email) : c.phone,
                                style: AppFonts.mono(size: 11.5),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  )),
            ],
          ],
        ),
      ),
      floatingActionButton: FloatingActionButton(
        backgroundColor: AppColors.gold,
        foregroundColor: AppColors.navy,
        onPressed: _openNewClient,
        child: const Icon(Icons.add),
      ),
    );
  }
}

class NewClientScreen extends StatefulWidget {
  const NewClientScreen({super.key});

  @override
  State<NewClientScreen> createState() => _NewClientScreenState();
}

class _NewClientScreenState extends State<NewClientScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameCtrl = TextEditingController();
  final _businessCtrl = TextEditingController();
  final _phoneCtrl = TextEditingController();
  final _emailCtrl = TextEditingController();
  final _addressCtrl = TextEditingController();
  bool _loading = false;
  String? _error;

  @override
  void dispose() {
    _nameCtrl.dispose();
    _businessCtrl.dispose();
    _phoneCtrl.dispose();
    _emailCtrl.dispose();
    _addressCtrl.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final payload = <String, dynamic>{
        'name': _nameCtrl.text.trim(),
        'business_name': _businessCtrl.text.trim(),
        'phone': _phoneCtrl.text.trim(),
        'address': _addressCtrl.text.trim(),
      };
      final email = _emailCtrl.text.trim();
      if (email.isNotEmpty) payload['email'] = email;
      final raw = await ApiService.instance.createClient(payload);
      if (!mounted) return;
      final client = Client.fromJson(Map<String, dynamic>.from(raw as Map));
      Navigator.of(context).pop(client);
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _error = e.toString();
        _loading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.bg,
      appBar: const DpTopBar(title: 'Nouveau client'),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
          child: Form(
            key: _formKey,
            autovalidateMode: AutovalidateMode.onUserInteraction,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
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
                _field('NOM', _nameCtrl, hint: 'Fatoumata Camara', requiredField: true),
                _field('ENTREPRISE (optionnel)', _businessCtrl, hint: 'Camara Trading'),
                _field('TÉLÉPHONE', _phoneCtrl, hint: '+224 6XX XX XX XX', keyboardType: TextInputType.phone),
                _field(
                  'EMAIL (optionnel)',
                  _emailCtrl,
                  hint: 'client@exemple.com',
                  keyboardType: TextInputType.emailAddress,
                  validator: (v) {
                    final t = v?.trim() ?? '';
                    if (t.isEmpty) return null;
                    final ok = RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$').hasMatch(t);
                    return ok ? null : 'Email invalide';
                  },
                ),
                _field('ADRESSE', _addressCtrl, hint: 'Kaloum, Conakry'),
                ElevatedButton(
                  onPressed: _loading ? null : _submit,
                  child: _loading
                      ? const SizedBox(
                          height: 18,
                          width: 18,
                          child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
                        )
                      : const Text('Enregistrer'),
                ),
              ],
            ),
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
    bool requiredField = false,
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
            validator: validator ??
                (v) => requiredField && (v == null || v.trim().isEmpty) ? 'Champ requis' : null,
          ),
        ],
      ),
    );
  }
}
