import 'dart:typed_data';

import 'package:http/http.dart' as http;
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';

import '../models/models.dart';
import '../models/shop_models.dart';
import '../widgets/common_widgets.dart';

class ShopsReportPdf {
  ShopsReportPdf._();

  static Future<void> share({
    required ShopReport report,
    required CompanyProfile company,
    String shopName = '',
  }) async {
    final bytes = await buildBytes(report: report, company: company, shopName: shopName);
    final from = report.from.replaceAll('-', '');
    final to = report.to.replaceAll('-', '');
    await Printing.sharePdf(bytes: bytes, filename: 'rapport_${from}_$to.pdf');
  }

  static Future<Uint8List> buildBytes({
    required ShopReport report,
    required CompanyProfile company,
    String shopName = '',
  }) async {
    final brand = _color(company.brandColor, PdfColor.fromInt(0xFF1B2A4A));
    final accent = _color(company.accentColor, PdfColor.fromInt(0xFFC68A1F));
    pw.MemoryImage? logo;
    if (company.logoUrl.isNotEmpty) {
      try {
        final res = await http.get(Uri.parse(company.logoUrl));
        if (res.statusCode == 200 && res.bodyBytes.isNotEmpty) {
          logo = pw.MemoryImage(res.bodyBytes);
        }
      } catch (_) {}
    }

    final currency = company.currency;
    String money(num n) => formatMoney(n, currency: currency);
    final en = company.language == 'en';
    final title = en ? 'PERIOD REPORT' : 'RAPPORT DE PÉRIODE';
    final shopLabel = shopName.isNotEmpty ? shopName : (report.shopName ?? '');

    final rows = <(String, String)>[
      (en ? 'Revenue' : 'Chiffre d’affaires', money(report.revenue)),
      (en ? 'Cost of goods sold' : 'Coût des marchandises vendues', money(report.cogs)),
      (en ? 'Margin' : 'Marge', money(report.margin)),
      (en ? 'Purchases / stock in' : 'Achats / entrées', money(report.purchases)),
      (en ? 'Cash expenses' : 'Dépenses de caisse', money(report.expenses)),
      (en ? 'Cash in' : 'Encaissements', money(report.cashIn)),
      (en ? 'Cash out' : 'Décaissements', money(report.cashOut)),
      (en ? 'Cash balance' : 'Solde de caisse', money(report.cashBalance)),
      (en ? 'Stock value' : 'Stock valorisé', money(report.stockValue)),
      (en ? 'Sales count' : 'Nombre de ventes', '${report.salesCount}'),
    ];

    final doc = pw.Document();
    doc.addPage(
      pw.MultiPage(
        pageFormat: PdfPageFormat.a4,
        margin: const pw.EdgeInsets.fromLTRB(36, 32, 36, 36),
        build: (ctx) => [
          pw.Container(
            padding: const pw.EdgeInsets.only(bottom: 14),
            decoration: pw.BoxDecoration(
              border: pw.Border(bottom: pw.BorderSide(color: accent, width: 3)),
            ),
            child: pw.Row(
              crossAxisAlignment: pw.CrossAxisAlignment.center,
              children: [
                if (logo != null)
                  pw.Container(
                    width: 52,
                    height: 52,
                    margin: const pw.EdgeInsets.only(right: 12),
                    child: pw.Image(logo, fit: pw.BoxFit.contain),
                  )
                else
                  pw.Container(
                    width: 52,
                    height: 52,
                    margin: const pw.EdgeInsets.only(right: 12),
                    decoration: pw.BoxDecoration(color: brand, borderRadius: pw.BorderRadius.circular(8)),
                    alignment: pw.Alignment.center,
                    child: pw.Text(
                      company.initials,
                      style: pw.TextStyle(color: PdfColors.white, fontSize: 16, fontWeight: pw.FontWeight.bold),
                    ),
                  ),
                pw.Expanded(
                  child: pw.Column(
                    crossAxisAlignment: pw.CrossAxisAlignment.start,
                    children: [
                      pw.Text(
                        company.companyName.isEmpty ? 'DEVI PRO' : company.companyName,
                        style: pw.TextStyle(color: brand, fontSize: 18, fontWeight: pw.FontWeight.bold),
                      ),
                      if (company.address.isNotEmpty)
                        pw.Text(company.address, style: const pw.TextStyle(fontSize: 9, color: PdfColors.grey700)),
                      if (company.phone.isNotEmpty || company.email.isNotEmpty)
                        pw.Text(
                          [company.phone, company.email].where((e) => e.isNotEmpty).join(' · '),
                          style: const pw.TextStyle(fontSize: 9, color: PdfColors.grey700),
                        ),
                    ],
                  ),
                ),
                pw.Column(
                  crossAxisAlignment: pw.CrossAxisAlignment.end,
                  children: [
                    pw.Text(title, style: pw.TextStyle(color: brand, fontSize: 13, fontWeight: pw.FontWeight.bold)),
                    pw.SizedBox(height: 4),
                    pw.Text('${report.from} → ${report.to}', style: const pw.TextStyle(fontSize: 10)),
                    if (shopLabel.isNotEmpty)
                      pw.Text(shopLabel, style: const pw.TextStyle(fontSize: 9, color: PdfColors.grey700)),
                  ],
                ),
              ],
            ),
          ),
          pw.SizedBox(height: 18),
          pw.Table(
            border: pw.TableBorder.all(color: PdfColor.fromInt(0xFFE1D9C6), width: 0.6),
            children: [
              for (var i = 0; i < rows.length; i++)
                pw.TableRow(
                  decoration: i.isEven ? pw.BoxDecoration(color: PdfColor.fromInt(0xFFF6F2E9)) : null,
                  children: [
                    pw.Padding(
                      padding: const pw.EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                      child: pw.Text(rows[i].$1, style: const pw.TextStyle(fontSize: 11)),
                    ),
                    pw.Padding(
                      padding: const pw.EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                      child: pw.Align(
                        alignment: pw.Alignment.centerRight,
                        child: pw.Text(
                          rows[i].$2,
                          style: pw.TextStyle(fontSize: 11, fontWeight: pw.FontWeight.bold, color: brand),
                        ),
                      ),
                    ),
                  ],
                ),
            ],
          ),
          if (report.lowStock.isNotEmpty) ...[
            pw.SizedBox(height: 22),
            pw.Text(
              en ? 'Low stock alerts' : 'Alertes stock bas',
              style: pw.TextStyle(color: brand, fontSize: 13, fontWeight: pw.FontWeight.bold),
            ),
            pw.SizedBox(height: 8),
            pw.Table(
              border: pw.TableBorder.all(color: PdfColor.fromInt(0xFFE1D9C6), width: 0.6),
              children: [
                pw.TableRow(
                  decoration: pw.BoxDecoration(color: brand),
                  children: [
                    _head(en ? 'Product' : 'Produit'),
                    _head(en ? 'Stock' : 'Stock'),
                    _head(en ? 'Min.' : 'Min.'),
                  ],
                ),
                for (final p in report.lowStock)
                  pw.TableRow(
                    children: [
                      _cell(p.name),
                      _cell('${p.stock}'),
                      _cell('${p.minStock}'),
                    ],
                  ),
              ],
            ),
          ],
          pw.SizedBox(height: 28),
          pw.Text(
            en
                ? 'This report is a shop snapshot for the selected period. It is not a statutory accounting statement.'
                : 'Ce rapport est un aperçu boutique pour la période choisie. Ce n’est pas un état comptable officiel.',
            style: const pw.TextStyle(fontSize: 8, color: PdfColors.grey600),
          ),
        ],
      ),
    );
    return doc.save();
  }

  static pw.Widget _head(String text) => pw.Padding(
        padding: const pw.EdgeInsets.symmetric(horizontal: 8, vertical: 6),
        child: pw.Text(text, style: pw.TextStyle(color: PdfColors.white, fontSize: 9, fontWeight: pw.FontWeight.bold)),
      );

  static pw.Widget _cell(String text) => pw.Padding(
        padding: const pw.EdgeInsets.symmetric(horizontal: 8, vertical: 6),
        child: pw.Text(text, style: const pw.TextStyle(fontSize: 10)),
      );

  static PdfColor _color(String hex, PdfColor fallback) {
    var h = hex.trim().replaceAll('#', '');
    if (h.length == 6) h = 'FF$h';
    if (h.length != 8) return fallback;
    final value = int.tryParse(h, radix: 16);
    if (value == null) return fallback;
    return PdfColor.fromInt(value);
  }
}
