import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

import '../../l10n/app_strings.dart';
import '../../models/models.dart';
import '../../services/api_service.dart';
import '../../theme/app_theme.dart';
import '../../widgets/common_widgets.dart';
import '../../widgets/company_logo.dart';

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

  Future<void> _selectShape(DocShape s) async {
    setState(() => _shape = s);
    try {
      await ApiService.instance.updateMyCompany({'doc_shape': s.apiValue});
    } catch (e) {
      if (!mounted) return;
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
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(S.t('companyNameRequired'))));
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
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(S.t('companyUpdated'))));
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
      appBar: DpTopBar(title: S.t('docsTitle')),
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
                              ? CompanyLogo(url: _logoUrl, size: 92, radius: 10)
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
                SectionLabel(S.t('templates')),
                GridView.count(
                  crossAxisCount: 2,
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  mainAxisSpacing: 10,
                  crossAxisSpacing: 10,
                  childAspectRatio: 1.35,
                  children: DocShape.values.map(_templateCard).toList(),
                ),
              ],
            ),
      bottomNavigationBar: SafeArea(
        minimum: const EdgeInsets.fromLTRB(16, 8, 16, 12),
        child: ElevatedButton(
          onPressed: _saving ? null : _save,
          child: _saving
              ? const SizedBox(width: 18, height: 18, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white))
              : Text(S.t('save')),
        ),
      ),
    );
  }

  Widget _templateCard(DocShape s) {
    final selected = _shape == s;
    return GestureDetector(
      onTap: () => _selectShape(s),
      child: Container(
        padding: const EdgeInsets.all(8),
        decoration: BoxDecoration(
          color: AppColors.paper,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: selected ? _accent : AppColors.line, width: selected ? 2 : 1),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Expanded(child: _miniPreview(s)),
            const SizedBox(height: 6),
            Text(
              S.t('tpl_${s.name}'),
              textAlign: TextAlign.center,
              style: AppFonts.mono(size: 10, weight: FontWeight.w600, color: selected ? _accent : AppColors.navy),
            ),
          ],
        ),
      ),
    );
  }

  Widget _miniPreview(DocShape s) {
    final alt = Color.alphaBlend(_brand.withValues(alpha: 0.12), Colors.white);
    Widget table() => Column(
          children: [
            Container(height: 8, color: _brand),
            Container(height: 5, color: alt),
            Container(height: 5, color: Colors.white),
            Container(height: 5, color: alt),
          ],
        );
    Widget header({required Widget child, Color? color}) => Container(
          height: 16,
          color: color,
          alignment: Alignment.centerLeft,
          padding: const EdgeInsets.symmetric(horizontal: 4),
          child: child,
        );
    switch (s) {
      case DocShape.classic:
        return Stack(children: [
          Positioned(left: 0, top: 0, child: CustomPaint(size: const Size(18, 18), painter: _MiniCorner(_accent))),
          Padding(
            padding: const EdgeInsets.only(top: 4),
            child: Column(children: [const SizedBox(height: 12), table()]),
          ),
        ]);
      case DocShape.stripe:
        return Column(children: [header(color: _brand, child: const SizedBox.shrink()), const SizedBox(height: 4), table()]);
      case DocShape.modern:
        return Column(children: [
          Container(width: 10, height: 10, decoration: BoxDecoration(color: _brand, shape: BoxShape.circle)),
          const SizedBox(height: 4),
          table(),
          const Spacer(),
          Container(height: 6, color: _brand),
        ]);
      case DocShape.rounded:
        return Column(children: [
          Align(alignment: Alignment.centerRight, child: Text('INV', style: AppFonts.mono(size: 7, color: _brand))),
          table(),
        ]);
      case DocShape.elegant:
        return Column(children: [
          Container(height: 2, color: _brand),
          const SizedBox(height: 4),
          table(),
        ]);
      case DocShape.minimal:
        return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text('INVOICE', style: AppFonts.mono(size: 7, color: AppColors.inkSoft)),
          const SizedBox(height: 4),
          table(),
        ]);
      case DocShape.bold:
        return Column(children: [header(color: _brand, child: const SizedBox.shrink()), Container(height: 3, color: _accent), const SizedBox(height: 3), table()]);
      case DocShape.frame:
        return Column(children: [
          Row(children: [Container(width: 10, height: 10, color: _brand), const Spacer(), Text('INV', style: AppFonts.mono(size: 7, color: _brand))]),
          const SizedBox(height: 3),
          table(),
        ]);
      case DocShape.split:
        return Column(children: [
          Row(children: [Expanded(child: Container(height: 14, color: _brand)), Expanded(child: Container(height: 14, color: _accent))]),
          const SizedBox(height: 3),
          table(),
        ]);
      case DocShape.stamp:
        return Column(children: [
          Container(width: 12, height: 12, decoration: BoxDecoration(color: _accent, shape: BoxShape.circle)),
          const SizedBox(height: 3),
          table(),
          const Spacer(),
          Container(height: 7, color: const Color(0xFF1A1A1A)),
        ]);
    }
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

class _MiniCorner extends CustomPainter {
  final Color color;
  _MiniCorner(this.color);

  @override
  void paint(Canvas canvas, Size size) {
    final path = Path()
      ..moveTo(0, 0)
      ..lineTo(size.width, 0)
      ..lineTo(0, size.height)
      ..close();
    canvas.drawPath(path, Paint()..color = color);
  }

  @override
  bool shouldRepaint(covariant _MiniCorner oldDelegate) => oldDelegate.color != color;
}
