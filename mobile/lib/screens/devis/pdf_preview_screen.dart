import 'package:flutter/material.dart';

import '../../models/models.dart';
import '../../services/api_service.dart';
import '../../services/app_settings.dart';
import '../../services/quote_pdf.dart';
import '../../theme/app_theme.dart';
import '../../widgets/common_widgets.dart';
import '../../widgets/company_logo.dart';
import '../../widgets/rich_markup.dart';

class PdfPreviewScreen extends StatefulWidget {
  final Quote quote;
  final bool isInvoice;
  final String? invoiceNumber;
  final bool paid;
  const PdfPreviewScreen({
    super.key,
    required this.quote,
    this.isInvoice = false,
    this.invoiceNumber,
    this.paid = false,
  });

  @override
  State<PdfPreviewScreen> createState() => _PdfPreviewScreenState();
}

class _PdfPreviewScreenState extends State<PdfPreviewScreen> {
  CompanyProfile _company = const CompanyProfile();
  bool _downloading = false;

  @override
  void initState() {
    super.initState();
    _loadCompany();
  }

  Future<void> _loadCompany() async {
    try {
      final raw = await ApiService.instance.myCompany();
      if (!mounted || raw is! Map) return;
      final company = CompanyProfile.fromJson(Map<String, dynamic>.from(raw));
      setState(() {
        _company = CompanyProfile(
          id: company.id,
          companyName: company.companyName,
          logoUrl: ApiService.instance.resolveMedia(company.logoUrl),
          address: company.address,
          phone: company.phone,
          email: company.email,
          rccmNif: company.rccmNif,
          currency: AppSettings.instance.currency,
          language: AppSettings.instance.language,
          brandColor: company.brandColor,
          accentColor: company.accentColor,
          docShape: company.docShape,
          ownerName: company.ownerName,
        );
      });
    } catch (_) {}
  }

  Future<void> _download() async {
    setState(() => _downloading = true);
    try {
      await QuotePdf.share(
        quote: widget.quote,
        company: _company,
        isInvoice: widget.isInvoice,
        invoiceNumber: widget.invoiceNumber,
        paid: widget.paid,
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Impossible de générer le PDF : $e')));
    } finally {
      if (mounted) setState(() => _downloading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final quote = widget.quote;
    final brand = colorFromHex(_company.brandColor);
    final accent = colorFromHex(_company.accentColor, fallback: AppColors.gold);
    final radius = widget.isInvoice || _company.docShape == DocShape.rounded || _company.docShape == DocShape.modern
        ? 10.0
        : 6.0;
    final paid = widget.paid || quote.status == QuoteStatus.paye;

    return Scaffold(
      backgroundColor: const Color(0xFF3A3A3A),
      appBar: AppBar(
        backgroundColor: const Color(0xFF3A3A3A),
        elevation: 0,
        title: Text('Aperçu PDF', style: AppFonts.display(size: 18, weight: FontWeight.w600, color: Colors.white)),
        leading: IconButton(icon: const Icon(Icons.arrow_back, color: Colors.white), onPressed: () => Navigator.pop(context)),
        actions: [
          IconButton(
            tooltip: 'Télécharger le PDF',
            onPressed: _downloading ? null : _download,
            icon: _downloading
                ? const SizedBox(width: 18, height: 18, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white))
                : const Icon(Icons.download_rounded, color: Colors.white),
          ),
        ],
      ),
      body: Column(
        children: [
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(18),
              child: Container(
                clipBehavior: Clip.antiAlias,
                decoration: BoxDecoration(
                  color: AppColors.paper,
                  borderRadius: BorderRadius.circular(radius),
                  boxShadow: const [BoxShadow(color: Colors.black45, blurRadius: 30, offset: Offset(0, 10))],
                ),
                child: _DocumentBody(
                  quote: quote,
                  company: _company,
                  brand: brand,
                  accent: accent,
                  isInvoice: widget.isInvoice,
                  invoiceNumber: widget.invoiceNumber,
                  paid: paid,
                ),
              ),
            ),
          ),
          SafeArea(
            top: false,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(18, 8, 18, 12),
              child: SizedBox(
                width: double.infinity,
                child: ElevatedButton.icon(
                  onPressed: _downloading ? null : _download,
                  icon: const Icon(Icons.download_rounded, size: 20),
                  label: Text(_downloading ? 'Préparation…' : 'Télécharger le PDF'),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _DocumentBody extends StatelessWidget {
  final Quote quote;
  final CompanyProfile company;
  final Color brand;
  final Color accent;
  final bool isInvoice;
  final String? invoiceNumber;
  final bool paid;

  const _DocumentBody({
    required this.quote,
    required this.company,
    required this.brand,
    required this.accent,
    required this.isInvoice,
    required this.invoiceNumber,
    required this.paid,
  });

  @override
  Widget build(BuildContext context) {
    final shape = company.docShape;
    final header = _header();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (shape == DocShape.modern || shape == DocShape.bold || shape == DocShape.split)
          header
        else
          Padding(padding: const EdgeInsets.fromLTRB(20, 20, 20, 0), child: header),
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(quote.clientLabel(isInvoice: isInvoice, english: company.language == 'en'), style: AppFonts.mono(size: 9.5)),
              const SizedBox(height: 4),
              Text(quote.client.name, style: AppFonts.body(size: 13, weight: FontWeight.w600)),
              if (quote.client.phone.trim().isNotEmpty) ...[
                const SizedBox(height: 3),
                Text(quote.client.phone, style: AppFonts.mono(size: 10.5)),
              ],
              if (quote.client.address.trim().isNotEmpty) ...[
                const SizedBox(height: 2),
                Text(quote.client.address, style: AppFonts.mono(size: 10.5)),
              ],
              if (quote.isOffer && !isInvoice) ..._offerBody() else ...[
                const SizedBox(height: 16),
                _tableHeader(),
                ...quote.items.map(_tableRow),
                const SizedBox(height: 10),
                Align(
                  alignment: Alignment.centerRight,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      if (quote.taxRate > 0)
                        Text('TVA (${quote.taxRate.toStringAsFixed(0)}%) : ${formatMoney(quote.taxAmount, currency: company.currency)}',
                            style: AppFonts.mono(size: 10.5)),
                      const SizedBox(height: 4),
                      Text('Total : ${formatMoney(quote.total, currency: company.currency)}',
                          style: AppFonts.display(size: 16, weight: FontWeight.w700, color: brand)),
                    ],
                  ),
                ),
              ],
              if (paid) ...[
                const SizedBox(height: 16),
                Center(child: SealStamp(text: 'PAYÉ', size: 56)),
              ],
              const SizedBox(height: 14),
              const Divider(height: 1, color: AppColors.line),
              const SizedBox(height: 8),
              if (isInvoice)
                Text(
                  paid ? 'Merci de votre confiance. Facture réglée.' : 'Merci de votre confiance. Facture à régler à réception.',
                  style: AppFonts.mono(size: 9, color: AppColors.inkSoft),
                )
              else
                Center(
                  child: Text(
                    'Merci de votre Confirmation',
                    textAlign: TextAlign.center,
                    style: AppFonts.body(size: 13, weight: FontWeight.w700),
                  ),
                ),
            ],
          ),
        ),
      ],
    );
  }

  List<Widget> _offerBody() {
    return [
      if (quote.offerTitle.trim().isNotEmpty) ...[
        const SizedBox(height: 14),
        Center(
          child: Text(
            quote.offerTitle.trim(),
            textAlign: TextAlign.center,
            style: AppFonts.display(size: 14, weight: FontWeight.w700, color: brand),
          ),
        ),
      ],
      const SizedBox(height: 12),
      for (final section in quote.sections) ...[
        if (section.heading.trim().isNotEmpty)
          Padding(
            padding: const EdgeInsets.only(bottom: 4, top: 6),
            child: Text(
              section.heading.trim(),
              style: AppFonts.body(size: 12.5, weight: FontWeight.w700).copyWith(decoration: TextDecoration.underline),
            ),
          ),
        RichMarkup.toWidget(section.body, baseSize: 11.5),
        const SizedBox(height: 8),
      ],
      if (quote.items.isNotEmpty) ...[
        Padding(
          padding: const EdgeInsets.only(top: 6, bottom: 6),
          child: Text(
            'Formule de partenariat proposée',
            style: AppFonts.body(size: 12.5, weight: FontWeight.w700).copyWith(decoration: TextDecoration.underline),
          ),
        ),
        Container(
          decoration: BoxDecoration(border: Border.all(color: AppColors.line)),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Container(
                color: accent,
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
                child: Row(
                  children: [
                    Expanded(flex: 2, child: Text('Type de licence', style: AppFonts.mono(size: 9.5, weight: FontWeight.w700, color: Colors.white))),
                    Expanded(flex: 4, child: Text('Description', style: AppFonts.mono(size: 9.5, weight: FontWeight.w700, color: Colors.white))),
                    Expanded(flex: 2, child: Text('Prix', textAlign: TextAlign.right, style: AppFonts.mono(size: 9.5, weight: FontWeight.w700, color: Colors.white))),
                  ],
                ),
              ),
              for (final line in quote.items)
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: const BoxDecoration(border: Border(top: BorderSide(color: AppColors.line))),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        flex: 2,
                        child: Text(line.label.isEmpty ? RichMarkup.plain(line.description) : line.label,
                            style: AppFonts.body(size: 11, weight: FontWeight.w700)),
                      ),
                      Expanded(flex: 4, child: RichMarkup.toWidget(line.description, baseSize: 10.5)),
                      Expanded(
                        flex: 2,
                        child: Text(
                          '${formatMoney(line.unitPrice, currency: company.currency)}${line.unit.isEmpty ? '' : ' ${line.unit}'}',
                          textAlign: TextAlign.right,
                          style: AppFonts.mono(size: 10.5, weight: FontWeight.w600),
                        ),
                      ),
                    ],
                  ),
                ),
            ],
          ),
        ),
      ],
    ];
  }

  Widget _header() {
    final onBrand = company.docShape == DocShape.modern || company.docShape == DocShape.bold;
    final nameColor = onBrand ? Colors.white : brand;
    final muted = onBrand ? Colors.white70 : AppColors.inkSoft;
    final identity = Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(right: 10),
          child: company.logoUrl.isNotEmpty
              ? CompanyLogo(
                  url: company.logoUrl,
                  initials: company.initials,
                  size: 44,
                  radius: company.docShape == DocShape.rounded ? 12 : 4,
                  background: onBrand ? Colors.white24 : accent,
                  foreground: onBrand ? Colors.white : brand,
                )
              : _initialsBox(onBrand),
        ),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                company.companyName.isEmpty ? 'DEVI PRO' : company.companyName,
                style: AppFonts.display(size: 16, weight: FontWeight.w700, color: nameColor),
              ),
              const SizedBox(height: 3),
              Text(
                [
                  if (company.address.isNotEmpty) company.address,
                  if (company.phone.isNotEmpty) company.phone,
                ].join('\n'),
                style: AppFonts.mono(size: 9.5, color: muted),
              ),
            ],
          ),
        ),
        Column(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Text(
              quote.heading(isInvoice: isInvoice),
              style: AppFonts.display(size: 15, weight: FontWeight.w700, color: onBrand ? Colors.white : accent),
            ),
            Text(
              isInvoice ? (invoiceNumber ?? quote.number) : quote.number,
              style: AppFonts.mono(size: 9.5, color: muted),
            ),
          ],
        ),
      ],
    );

    switch (company.docShape) {
      case DocShape.modern:
        return Container(width: double.infinity, color: brand, padding: const EdgeInsets.all(16), child: identity);
      case DocShape.stripe:
        return Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(width: 8, height: 72, color: brand),
            const SizedBox(width: 12),
            Expanded(child: identity),
          ],
        );
      case DocShape.elegant:
        return Column(children: [
          Container(height: 4, color: accent),
          const SizedBox(height: 10),
          identity,
          const SizedBox(height: 10),
          Container(height: 1, color: accent),
        ]);
      case DocShape.minimal:
        return Padding(padding: const EdgeInsets.only(bottom: 8), child: identity);
      case DocShape.bold:
        return Column(children: [
          Container(width: double.infinity, color: brand, padding: const EdgeInsets.all(16), child: identity),
          Container(height: 6, color: accent),
        ]);
      case DocShape.frame:
        return Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(border: Border.all(color: brand, width: 1.6)),
          child: identity,
        );
      case DocShape.split:
        return Row(children: [
          Expanded(
            child: Container(
              padding: const EdgeInsets.all(14),
              color: brand,
              child: Text(
                company.companyName.isEmpty ? 'DEVI PRO' : company.companyName,
                style: AppFonts.display(size: 15, weight: FontWeight.w700, color: Colors.white),
              ),
            ),
          ),
          Expanded(
            child: Container(
              padding: const EdgeInsets.all(14),
              color: accent,
              alignment: Alignment.centerRight,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(quote.heading(isInvoice: isInvoice),
                      style: AppFonts.display(size: 15, weight: FontWeight.w700, color: Colors.white)),
                  Text(isInvoice ? (invoiceNumber ?? quote.number) : quote.number,
                      style: AppFonts.mono(size: 9.5, color: Colors.white70)),
                ],
              ),
            ),
          ),
        ]);
      case DocShape.stamp:
        return Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: Container(
                padding: const EdgeInsets.only(bottom: 14),
                decoration: BoxDecoration(border: Border(bottom: BorderSide(color: brand, width: 2))),
                child: identity,
              ),
            ),
            const SizedBox(width: 10),
            Container(
              width: 52,
              height: 52,
              alignment: Alignment.center,
              decoration: BoxDecoration(shape: BoxShape.circle, border: Border.all(color: accent, width: 2)),
              child: Text(isInvoice ? 'F' : (quote.isOffer ? 'O' : 'D'),
                  style: AppFonts.display(size: 16, weight: FontWeight.w700, color: accent)),
            ),
          ],
        );
      case DocShape.rounded:
      case DocShape.classic:
        return Container(
          padding: const EdgeInsets.only(bottom: 14),
          decoration: BoxDecoration(border: Border(bottom: BorderSide(color: brand, width: company.docShape == DocShape.classic ? 2 : 1.5))),
          child: identity,
        );
    }
  }

  Widget _initialsBox(bool onBrand) {
    return Container(
      width: 44,
      height: 44,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: onBrand ? Colors.white24 : accent,
        borderRadius: BorderRadius.circular(company.docShape == DocShape.rounded ? 12 : 6),
      ),
      child: Text(company.initials, style: AppFonts.display(size: 14, weight: FontWeight.w700, color: onBrand ? Colors.white : brand)),
    );
  }

  Widget _tableHeader() {
    return Container(
      padding: const EdgeInsets.only(bottom: 6),
      decoration: const BoxDecoration(border: Border(bottom: BorderSide(color: AppColors.line))),
      child: Row(
        children: [
          Expanded(flex: 5, child: Text('DESCRIPTION', style: AppFonts.mono(size: 8.5, color: AppColors.inkSoft))),
          SizedBox(width: 36, child: Text('QTÉ', textAlign: TextAlign.center, style: AppFonts.mono(size: 8.5, color: AppColors.inkSoft))),
          SizedBox(width: 72, child: Text('P.U.', textAlign: TextAlign.right, style: AppFonts.mono(size: 8.5, color: AppColors.inkSoft))),
          SizedBox(width: 78, child: Text('MONTANT', textAlign: TextAlign.right, style: AppFonts.mono(size: 8.5, color: AppColors.inkSoft))),
        ],
      ),
    );
  }

  Widget _tableRow(QuoteLine line) {
    String qty() {
      if (line.quantity == line.quantity.roundToDouble()) return line.quantity.toStringAsFixed(0);
      return line.quantity.toStringAsFixed(2).replaceFirst(RegExp(r'0+$'), '').replaceFirst(RegExp(r'\.$'), '');
    }

    String money(num v) => formatMoney(v, currency: company.currency, withCode: false);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 7),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(flex: 5, child: Text(line.description, style: AppFonts.body(size: 11.5))),
          SizedBox(width: 36, child: Text(qty(), textAlign: TextAlign.center, style: AppFonts.mono(size: 11, color: AppColors.ink))),
          SizedBox(width: 72, child: Text(money(line.unitPrice), textAlign: TextAlign.right, style: AppFonts.mono(size: 10.5, color: AppColors.ink))),
          SizedBox(width: 78, child: Text(money(line.amount), textAlign: TextAlign.right, style: AppFonts.body(size: 11.5))),
        ],
      ),
    );
  }
}
