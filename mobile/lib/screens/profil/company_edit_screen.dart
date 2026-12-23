import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

import '../../models/models.dart';
import '../../services/api_service.dart';
import '../../theme/app_theme.dart';
import '../../widgets/common_widgets.dart';

class CompanyEditScreen extends StatefulWidget {
  const CompanyEditScreen({super.key});

  @override
  State<CompanyEditScreen> createState() => _CompanyEditScreenState();
}

class _CompanyEditScreenState extends State<CompanyEditScreen> {
  static const _brandPresets = [
    Color(0xFF1B2A4A),
    Color(0xFF0F766E),
    Color(0xFF3F7D58),
    Color(0xFF3730A3),
    Color(0xFFC1502E),
    Color(0xFF1B1A17),
  ];
  static const _accentPresets = [
    Color(0xFFC68A1F),
    Color(0xFFD97706),
    Color(0xFF2563EB),
    Color(0xFF16A34A),
    Color(0xFFDC2626),
    Color(0xFF7C3AED),
  ];

  final _nameCtrl = TextEditingController();
  final _addressCtrl = TextEditingController();
  final _phoneCtrl = TextEditingController();
  final _emailCtrl = TextEditingController();
  final _rccmCtrl = TextEditingController();
  Color _brand = AppColors.navy;
  Color _accent = AppColors.gold;
  DocShape _shape = DocShape.classic;
  String _logoUrl = '';
  Uint8List? _logoBytes;
  String _logoName = 'logo.png';
  bool _loading = true;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    _addressCtrl.dispose();
    _phoneCtrl.dispose();
    _emailCtrl.dispose();
    _rccmCtrl.dispose();
    super.dispose();
  }

  Future<void> _load() async {
    try {
      final raw = await ApiService.instance.myCompany();
      if (!mounted || raw is! Map) return;
      final c = CompanyProfile.fromJson(Map<String, dynamic>.from(raw));
      setState(() {
        _nameCtrl.text = c.companyName;
        _addressCtrl.text = c.address;
        _phoneCtrl.text = c.phone;
        _emailCtrl.text = c.email;
        _rccmCtrl.text = c.rccmNif;
        _brand = colorFromHex(c.brandColor);
        _accent = colorFromHex(c.accentColor, fallback: AppColors.gold);
        _shape = c.docShape;
        _logoUrl = ApiService.instance.resolveMedia(c.logoUrl);
        _loading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() => _loading = false);
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(e.toString())));
    }
  }

  Future<void> _pickLogo() async {
    final picked = await ImagePicker().pickImage(source: ImageSource.gallery, maxWidth: 1200, imageQuality: 85);
    if (picked == null) return;
    final bytes = await picked.readAsBytes();
    setState(() {
      _logoBytes = bytes;
      _logoName = picked.name.isEmpty ? 'logo.png' : picked.name;
    });
  }

  Future<void> _save() async {
    if (_nameCtrl.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Le nom de l’entreprise est requis.')));
      return;
    }
    setState(() => _saving = true);
    try {
      await ApiService.instance.updateMyCompany(
        {
          'company_name': _nameCtrl.text.trim(),
          'address': _addressCtrl.text.trim(),
          'phone': _phoneCtrl.text.trim(),
          'email': _emailCtrl.text.trim(),
          'rccm_nif': _rccmCtrl.text.trim(),
          'brand_color': colorToHex(_brand),
          'accent_color': colorToHex(_accent),
          'doc_shape': _shape.apiValue,
        },
        logoBytes: _logoBytes,
        logoName: _logoName,
      );
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Entreprise mise à jour.')));
      Navigator.of(context).pop(true);
    } catch (e) {
      if (!mounted) return;
      setState(() => _saving = false);
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(e.toString())));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.bg,
      appBar: const DpTopBar(title: 'Devis & factures'),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : ListView(
              padding: const EdgeInsets.fromLTRB(20, 8, 20, 120),
              children: [
                const SectionLabel('Logo'),
                Center(
                  child: InkWell(
                    onTap: _pickLogo,
                    borderRadius: BorderRadius.circular(16),
                    child: Container(
                      width: 92,
                      height: 92,
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        color: AppColors.paper,
                        borderRadius: BorderRadius.circular(_shape == DocShape.rounded ? 24 : 12),
                        border: Border.all(color: AppColors.line, width: 1.5),
                      ),
                      child: _logoBytes != null
                          ? ClipRRect(
                              borderRadius: BorderRadius.circular(10),
                              child: Image.memory(_logoBytes!, width: 92, height: 92, fit: BoxFit.cover),
                            )
                          : (_logoUrl.isNotEmpty
                              ? ClipRRect(
                                  borderRadius: BorderRadius.circular(10),
                                  child: Image.network(_logoUrl, width: 92, height: 92, fit: BoxFit.cover,
                                      errorBuilder: (_, __, ___) => const Icon(Icons.add_a_photo_outlined)),
                                )
                              : const Icon(Icons.add_a_photo_outlined, color: AppColors.inkSoft)),
                    ),
                  ),
                ),
                const SizedBox(height: 6),
                Center(child: Text('Touchez pour changer le logo', style: AppFonts.mono(size: 10.5))),
                const SectionLabel('Informations'),
                TextField(controller: _nameCtrl, decoration: const InputDecoration(labelText: 'NOM DE L’ENTREPRISE')),
                const SizedBox(height: 10),
                TextField(controller: _addressCtrl, decoration: const InputDecoration(labelText: 'ADRESSE')),
                const SizedBox(height: 10),
                TextField(controller: _phoneCtrl, keyboardType: TextInputType.phone, decoration: const InputDecoration(labelText: 'TÉLÉPHONE')),
                const SizedBox(height: 10),
                TextField(controller: _emailCtrl, keyboardType: TextInputType.emailAddress, decoration: const InputDecoration(labelText: 'EMAIL')),
                const SizedBox(height: 10),
                TextField(controller: _rccmCtrl, decoration: const InputDecoration(labelText: 'RCCM / NIF')),
                const SectionLabel('Couleur principale'),
                _swatches(_brandPresets, _brand, (c) => setState(() => _brand = c)),
                const SectionLabel('Couleur d’accent'),
                _swatches(_accentPresets, _accent, (c) => setState(() => _accent = c)),
                const SectionLabel('Forme du document'),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: DocShape.values
                      .map((s) => ChoiceChip(
                            label: Text(s.label),
                            selected: _shape == s,
                            selectedColor: _accent.withOpacity(0.35),
                            onSelected: (_) => setState(() => _shape = s),
                          ))
                      .toList(),
                ),
                const SizedBox(height: 18),
                Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: AppColors.paper,
                    borderRadius: BorderRadius.circular(_shape == DocShape.rounded ? 16 : 8),
                    border: Border.all(color: _brand, width: _shape == DocShape.classic ? 2 : 1),
                  ),
                  child: Row(
                    children: [
                      Container(width: _shape == DocShape.stripe ? 8 : 0, height: 40, color: _brand),
                      if (_shape == DocShape.stripe) const SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          'Aperçu ${ _nameCtrl.text.trim().isEmpty ? "DEVI PRO" : _nameCtrl.text.trim()}',
                          style: AppFonts.body(size: 13, weight: FontWeight.w600, color: _shape == DocShape.modern ? Colors.white : _brand),
                        ),
                      ),
                      Text('DEVIS', style: AppFonts.display(size: 12, weight: FontWeight.w700, color: _accent)),
                    ],
                  ),
                ),
              ],
            ),
      bottomNavigationBar: SafeArea(
        minimum: const EdgeInsets.fromLTRB(16, 8, 16, 12),
        child: ElevatedButton(
          onPressed: _saving ? null : _save,
          child: _saving
              ? const SizedBox(width: 18, height: 18, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white))
              : const Text('Enregistrer'),
        ),
      ),
    );
  }

  Widget _swatches(List<Color> colors, Color selected, ValueChanged<Color> onPick) {
    return Wrap(
      spacing: 10,
      runSpacing: 10,
      children: colors
          .map((c) => GestureDetector(
                onTap: () => onPick(c),
                child: Container(
                  width: 36,
                  height: 36,
                  decoration: BoxDecoration(
                    color: c,
                    shape: BoxShape.circle,
                    border: Border.all(color: selected == c ? AppColors.ink : Colors.transparent, width: 2),
                  ),
                ),
              ))
          .toList(),
    );
  }
}
