import 'package:flutter/material.dart';

import '../../l10n/app_strings.dart';
import '../../models/models.dart';
import '../../models/shop_models.dart';
import '../../services/api_service.dart';
import '../../services/app_settings.dart';
import '../../services/shop_session.dart';
import '../../services/shops_report_pdf.dart';
import '../../theme/app_theme.dart';
import '../../widgets/common_widgets.dart';

enum _Period { week, month, year, custom }

class ReportsScreen extends StatefulWidget {
  const ReportsScreen({super.key});

  @override
  State<ReportsScreen> createState() => _ReportsScreenState();
}

class _ReportsScreenState extends State<ReportsScreen> {
  _Period _period = _Period.month;
  DateTime _from = DateTime(DateTime.now().year, DateTime.now().month, 1);
  DateTime _to = DateTime.now();
  ShopReport? _report;
  CompanyProfile _company = const CompanyProfile();
  bool _loading = true;
  bool _exporting = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    ShopSession.instance.addListener(_onShopChanged);
    _applyPeriod(_Period.month);
    _loadCompany();
    _load();
  }

  @override
  void dispose() {
    ShopSession.instance.removeListener(_onShopChanged);
    super.dispose();
  }

  void _onShopChanged() {
    if (mounted && !ShopSession.instance.loading) _load();
  }

  Future<void> _loadCompany() async {
    try {
      final raw = await ApiService.instance.myCompany();
      if (!mounted || raw is! Map) return;
      final c = CompanyProfile.fromJson(Map<String, dynamic>.from(raw));
      setState(() {
        _company = CompanyProfile(
          id: c.id,
          companyName: c.companyName,
          logoUrl: ApiService.instance.resolveMedia(c.logoUrl),
          address: c.address,
          phone: c.phone,
          email: c.email,
          rccmNif: c.rccmNif,
          currency: c.currency,
          language: c.language,
          brandColor: c.brandColor,
          accentColor: c.accentColor,
          docShape: c.docShape,
          ownerName: c.ownerName,
        );
      });
    } catch (_) {}
  }

  void _applyPeriod(_Period period) {
    final now = DateTime.now();
    DateTime from;
    switch (period) {
      case _Period.week:
        from = now.subtract(Duration(days: now.weekday - 1));
        break;
      case _Period.month:
        from = DateTime(now.year, now.month, 1);
        break;
      case _Period.year:
        from = DateTime(now.year, 1, 1);
        break;
      case _Period.custom:
        from = _from;
        break;
    }
    _period = period;
    _from = DateTime(from.year, from.month, from.day);
    _to = DateTime(now.year, now.month, now.day);
  }

  String _iso(DateTime d) =>
      '${d.year.toString().padLeft(4, '0')}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';

  Future<void> _load() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final raw = await ApiService.instance.shopReport(
        from: _iso(_from),
        to: _iso(_to),
        shop: ShopSession.instance.selectedId,
      );
      if (!mounted) return;
      setState(() {
        _report = raw is Map ? ShopReport.fromJson(Map<String, dynamic>.from(raw)) : null;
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

  Future<void> _pickCustom() async {
    final from = await showDatePicker(
      context: context,
      initialDate: _from,
      firstDate: DateTime(2020),
      lastDate: DateTime.now(),
      helpText: S.t('dateFrom'),
    );
    if (from == null || !mounted) return;
    final to = await showDatePicker(
      context: context,
      initialDate: _to.isBefore(from) ? from : _to,
      firstDate: from,
      lastDate: DateTime.now(),
      helpText: S.t('dateTo'),
    );
    if (to == null || !mounted) return;
    setState(() {
      _period = _Period.custom;
      _from = from;
      _to = to;
    });
    _load();
  }

  Future<void> _export() async {
    final report = _report;
    if (report == null) return;
    setState(() => _exporting = true);
    try {
      await ShopsReportPdf.share(
        report: report,
        company: _company,
        shopName: ShopSession.instance.selected?.name ?? report.shopName ?? '',
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('$e')));
    } finally {
      if (mounted) setState(() => _exporting = false);
    }
  }

  Widget _chip(String label, _Period period) {
    final selected = _period == period;
    return Padding(
      padding: const EdgeInsets.only(right: 8),
      child: ChoiceChip(
        label: Text(label),
        selected: selected,
        onSelected: (_) {
          if (period == _Period.custom) {
            _pickCustom();
            return;
          }
          setState(() => _applyPeriod(period));
          _load();
        },
        selectedColor: AppColors.navy,
        labelStyle: AppFonts.mono(size: 11, color: selected ? AppColors.paper : AppColors.ink),
        backgroundColor: AppColors.paper,
        side: const BorderSide(color: AppColors.line),
      ),
    );
  }

  Widget _row(String label, String value, {Color? color}) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
      decoration: const BoxDecoration(border: Border(bottom: BorderSide(color: AppColors.line))),
      child: Row(
        children: [
          Expanded(child: Text(label, style: AppFonts.body(size: 13.5))),
          Text(value, style: AppFonts.mono(size: 13, weight: FontWeight.w600, color: color ?? AppColors.ink)),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final r = _report;
    String money(num n) => formatMoney(n, currency: AppSettings.instance.currency, withCode: false);

    return Scaffold(
      backgroundColor: AppColors.bg,
      appBar: AppBar(
        backgroundColor: AppColors.bg,
        elevation: 0,
        automaticallyImplyLeading: false,
        title: Text(S.t('shopReports'), style: AppFonts.display(size: 20, weight: FontWeight.w600)),
        actions: [
          IconButton(
            onPressed: (r == null || _exporting) ? null : _export,
            icon: _exporting
                ? const SizedBox(width: 18, height: 18, child: CircularProgressIndicator(strokeWidth: 2))
                : const Icon(Icons.picture_as_pdf_outlined),
            tooltip: S.t('exportPdf'),
          ),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: _load,
        child: ListView(
          padding: const EdgeInsets.only(bottom: 88),
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 4, 16, 8),
              child: SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  children: [
                    _chip(S.t('periodWeek'), _Period.week),
                    _chip(S.t('periodMonth'), _Period.month),
                    _chip(S.t('periodYear'), _Period.year),
                    _chip(S.t('periodCustom'), _Period.custom),
                  ],
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 0, 20, 8),
              child: Text(
                '${_iso(_from)} → ${_iso(_to)}',
                style: AppFonts.mono(size: 11.5, color: AppColors.inkSoft),
              ),
            ),
            if (_loading)
              const Padding(
                padding: EdgeInsets.all(32),
                child: Center(child: CircularProgressIndicator()),
              )
            else if (_error != null)
              Padding(
                padding: const EdgeInsets.all(20),
                child: Text(_error!, style: AppFonts.body(size: 13, color: AppColors.terracotta)),
              )
            else if (r != null) ...[
              _row(S.t('revenue'), money(r.revenue)),
              _row(S.t('cogs'), money(r.cogs)),
              _row(S.t('margin'), money(r.margin), color: r.margin >= 0 ? AppColors.green : AppColors.terracotta),
              _row(S.t('purchases'), money(r.purchases)),
              _row(S.t('expensesKpi'), money(r.expenses)),
              _row(S.t('cashIn'), money(r.cashIn), color: AppColors.green),
              _row(S.t('cashOut'), money(r.cashOut), color: AppColors.terracotta),
              _row(S.t('cashBalance'), money(r.cashBalance)),
              _row(S.t('stockValue'), money(r.stockValue)),
              _row(S.t('salesCount'), '${r.salesCount}'),
              if (r.lowStock.isNotEmpty) ...[
                SectionLabel(S.t('lowStock')),
                ...r.lowStock.map(
                  (p) => Container(
                    padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
                    decoration: const BoxDecoration(border: Border(bottom: BorderSide(color: AppColors.line))),
                    child: Row(
                      children: [
                        Expanded(child: Text(p.name, style: AppFonts.body(size: 13.5))),
                        Text('${p.stock} / ${p.minStock}', style: AppFonts.mono(size: 12, color: AppColors.terracotta)),
                      ],
                    ),
                  ),
                ),
              ],
            ],
          ],
        ),
      ),
    );
  }
}
