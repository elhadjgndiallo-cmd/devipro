import 'package:flutter/material.dart';

import '../../models/models.dart';
import '../../services/api_service.dart';
import '../../services/app_settings.dart';
import '../../services/quote_pdf.dart';
import '../../theme/app_theme.dart';
import '../../widgets/document_sheet.dart';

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
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(8),
                  boxShadow: const [BoxShadow(color: Colors.black45, blurRadius: 30, offset: Offset(0, 10))],
                ),
                child: DocumentSheet(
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
