import 'dart:typed_data';

import 'package:http/http.dart' as http;
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';

import '../models/models.dart';
import '../widgets/common_widgets.dart';
import '../widgets/rich_markup.dart';

class QuotePdf {
  QuotePdf._();

  static Future<void> share({
    required Quote quote,
    required CompanyProfile company,
    bool isInvoice = false,
    String? invoiceNumber,
    bool paid = false,
  }) async {
    final bytes = await buildBytes(
      quote: quote,
      company: company,
      isInvoice: isInvoice,
      invoiceNumber: invoiceNumber,
      paid: paid,
    );
    final name = (isInvoice ? (invoiceNumber ?? quote.number) : quote.number).replaceAll(' ', '_');
    await Printing.sharePdf(bytes: bytes, filename: '$name.pdf');
  }

  static Future<Uint8List> buildBytes({
    required Quote quote,
    required CompanyProfile company,
    bool isInvoice = false,
    String? invoiceNumber,
    bool paid = false,
  }) async {
    final brand = _pdfColor(company.brandColor, PdfColor.fromInt(0xFF1B2A4A));
    final accent = _pdfColor(company.accentColor, PdfColor.fromInt(0xFFC68A1F));
    pw.MemoryImage? logo;
    final logoUrl = company.logoUrl;
    if (logoUrl.isNotEmpty) {
      try {
        final res = await http.get(Uri.parse(logoUrl));
        if (res.statusCode == 200 && res.bodyBytes.isNotEmpty) {
          logo = pw.MemoryImage(res.bodyBytes);
        }
      } catch (_) {}
    }

    final title = quote.heading(isInvoice: isInvoice);
    final number = isInvoice ? (invoiceNumber ?? quote.number) : quote.number;
    var doc = pw.Document();
    final shape = company.docShape;

    if (quote.isOffer && !isInvoice) {
      try {
        doc.addPage(
          pw.MultiPage(
            pageFormat: PdfPageFormat.a4,
            margin: const pw.EdgeInsets.fromLTRB(36, 28, 36, 36),
            header: (ctx) => pw.Column(
              mainAxisSize: pw.MainAxisSize.min,
              children: [
                _header(shape, brand, accent, company, logo, title, number),
                pw.SizedBox(height: 8),
              ],
            ),
            footer: (ctx) => pw.Text(
              [
                if (company.address.isNotEmpty) company.address,
                if (company.phone.isNotEmpty) company.phone,
                if (company.email.isNotEmpty) company.email,
                if (company.rccmNif.isNotEmpty) company.rccmNif,
              ].join('  |  '),
              style: const pw.TextStyle(fontSize: 7.5, color: PdfColors.grey600),
            ),
            build: (ctx) => _offerPages(quote, company, brand, accent),
          ),
        );
        return doc.save();
      } catch (_) {
        doc = pw.Document();
      }
    }

    doc.addPage(
      pw.Page(
        pageFormat: PdfPageFormat.a4,
        margin: const pw.EdgeInsets.all(36),
        build: (ctx) {
          return pw.Column(
            crossAxisAlignment: pw.CrossAxisAlignment.start,
            children: [
              _header(shape, brand, accent, company, logo, title, number),
              pw.SizedBox(height: 18),
              pw.Text(quote.clientLabel(isInvoice: isInvoice, english: company.language == 'en'),
                  style: const pw.TextStyle(fontSize: 9, color: PdfColors.grey700)),
              pw.SizedBox(height: 3),
              pw.Text(quote.client.name, style: pw.TextStyle(fontSize: 13, fontWeight: pw.FontWeight.bold)),
              if (quote.client.phone.trim().isNotEmpty) ...[
                pw.SizedBox(height: 2),
                pw.Text(quote.client.phone, style: const pw.TextStyle(fontSize: 10, color: PdfColors.grey800)),
              ],
              if (quote.client.address.trim().isNotEmpty) ...[
                pw.SizedBox(height: 2),
                pw.Text(quote.client.address, style: const pw.TextStyle(fontSize: 10, color: PdfColors.grey800)),
              ],
              pw.SizedBox(height: 16),
              _tableHeader(brand),
              ...quote.items.map((line) => _tableRow(line, company.currency)),
              pw.SizedBox(height: 12),
              pw.Align(
                alignment: pw.Alignment.centerRight,
                child: pw.Column(
                  crossAxisAlignment: pw.CrossAxisAlignment.end,
                  children: [
                    if (quote.taxRate > 0)
                      pw.Text(
                        'TVA (${quote.taxRate.toStringAsFixed(0)}%) : ${formatMoney(quote.taxAmount, currency: company.currency)}',
                        style: const pw.TextStyle(fontSize: 10, color: PdfColors.grey700),
                      ),
                    pw.SizedBox(height: 4),
                    pw.Text(
                      'Total : ${formatMoney(quote.total, currency: company.currency)}',
                      style: pw.TextStyle(fontSize: 16, fontWeight: pw.FontWeight.bold, color: brand),
                    ),
                  ],
                ),
              ),
              if (paid || quote.status == QuoteStatus.paye) ...[
                pw.SizedBox(height: 16),
                pw.Center(
                  child: pw.Text('PAYÉ',
                      style: pw.TextStyle(fontSize: 22, fontWeight: pw.FontWeight.bold, color: PdfColor.fromInt(0xFF3F7D58))),
                ),
              ],
              pw.Spacer(),
              pw.Divider(color: PdfColors.grey400),
              pw.SizedBox(height: 6),
              if (isInvoice)
                pw.Text(
                  paid
                      ? 'Merci de votre confiance. Facture réglée.'
                      : 'Merci de votre confiance. Facture à régler à réception.',
                  style: const pw.TextStyle(fontSize: 9, color: PdfColors.grey700),
                )
              else
                pw.Center(
                  child: pw.Text(
                    'Merci de votre Confirmation',
                    textAlign: pw.TextAlign.center,
                    style: pw.TextStyle(fontSize: 12, fontWeight: pw.FontWeight.bold),
                  ),
                ),
            ],
          );
        },
      ),
    );
    return doc.save();
  }

  static List<pw.Widget> _offerPages(Quote quote, CompanyProfile company, PdfColor brand, PdfColor accent) {
    final widgets = <pw.Widget>[
      pw.Text(quote.clientLabel(english: company.language == 'en'), style: const pw.TextStyle(fontSize: 9, color: PdfColors.grey700)),
      pw.SizedBox(height: 2),
      pw.Text(quote.client.name, style: pw.TextStyle(fontSize: 12, fontWeight: pw.FontWeight.bold)),
      pw.SizedBox(height: 12),
      if (quote.offerTitle.trim().isNotEmpty)
        pw.Center(
          child: pw.Padding(
            padding: const pw.EdgeInsets.only(bottom: 14),
            child: pw.Text(
              quote.offerTitle.trim(),
              textAlign: pw.TextAlign.center,
              style: pw.TextStyle(fontSize: 13, fontWeight: pw.FontWeight.bold, color: brand),
            ),
          ),
        ),
    ];
    for (final section in quote.sections) {
      if (section.heading.trim().isNotEmpty) {
        widgets.add(pw.Text(
          section.heading.trim(),
          style: pw.TextStyle(fontSize: 11, fontWeight: pw.FontWeight.bold, decoration: pw.TextDecoration.underline),
        ));
        widgets.add(pw.SizedBox(height: 4));
      }
      widgets.addAll(RichMarkup.toPdf(section.body));
      widgets.add(pw.SizedBox(height: 10));
    }
    if (quote.items.isNotEmpty) {
      widgets.add(pw.Text(
        'Formule de partenariat proposée',
        style: pw.TextStyle(fontSize: 11, fontWeight: pw.FontWeight.bold, decoration: pw.TextDecoration.underline),
      ));
      widgets.add(pw.SizedBox(height: 6));
      widgets.add(
        pw.Table(
          border: pw.TableBorder.all(color: PdfColors.grey400, width: 0.6),
          columnWidths: {
            0: const pw.FlexColumnWidth(2.2),
            1: const pw.FlexColumnWidth(4.2),
            2: const pw.FlexColumnWidth(2.2),
          },
          children: [
            pw.TableRow(
              decoration: pw.BoxDecoration(color: accent),
              children: [
                _cell('Type de licence', header: true),
                _cell('Description', header: true),
                _cell('Prix', header: true, align: pw.TextAlign.right),
              ],
            ),
            for (final line in quote.items)
              pw.TableRow(children: [
                _cell(line.label.isEmpty ? RichMarkup.plain(line.description) : line.label, bold: true),
                pw.Padding(
                  padding: const pw.EdgeInsets.all(6),
                  child: pw.Column(
                    mainAxisSize: pw.MainAxisSize.min,
                    crossAxisAlignment: pw.CrossAxisAlignment.start,
                    children: RichMarkup.toPdf(line.description.isEmpty ? ' ' : line.description, baseSize: 9),
                  ),
                ),
                _cell(
                  '${formatMoney(line.unitPrice, currency: company.currency)}${line.unit.isEmpty ? '' : ' ${line.unit}'}',
                  align: pw.TextAlign.right,
                  bold: true,
                ),
              ]),
          ],
        ),
      );
    }
    return widgets;
  }

  static pw.Widget _cell(String text, {bool header = false, bool bold = false, pw.TextAlign align = pw.TextAlign.left}) {
    return pw.Padding(
      padding: const pw.EdgeInsets.all(6),
      child: pw.Text(
        text,
        textAlign: align,
        style: pw.TextStyle(
          fontSize: header ? 8 : 9,
          fontWeight: header || bold ? pw.FontWeight.bold : pw.FontWeight.normal,
          color: header ? PdfColors.white : PdfColors.grey900,
        ),
      ),
    );
  }

  static pw.Widget _header(
    DocShape shape,
    PdfColor brand,
    PdfColor accent,
    CompanyProfile company,
    pw.MemoryImage? logo,
    String title,
    String number,
  ) {
    final onBrand = shape == DocShape.modern || shape == DocShape.bold;
    final nameColor = onBrand ? PdfColors.white : brand;
    final muted = onBrand ? PdfColors.white : PdfColors.grey700;
    final identity = pw.Row(
      crossAxisAlignment: pw.CrossAxisAlignment.start,
      children: [
        if (logo != null) ...[
          pw.Container(width: 46, height: 46, child: pw.Image(logo, fit: pw.BoxFit.contain)),
          pw.SizedBox(width: 10),
        ],
        pw.Expanded(
          child: pw.Column(
            crossAxisAlignment: pw.CrossAxisAlignment.start,
            children: [
              pw.Text(company.companyName.isEmpty ? 'DEVI PRO' : company.companyName,
                  style: pw.TextStyle(fontSize: 16, fontWeight: pw.FontWeight.bold, color: nameColor)),
              if (company.address.isNotEmpty || company.phone.isNotEmpty)
                pw.Text(
                  [company.address, company.phone].where((e) => e.isNotEmpty).join('\n'),
                  style: pw.TextStyle(fontSize: 9, color: muted),
                ),
              if (company.rccmNif.isNotEmpty)
                pw.Text(company.rccmNif, style: pw.TextStyle(fontSize: 8, color: muted)),
            ],
          ),
        ),
        pw.Column(
          crossAxisAlignment: pw.CrossAxisAlignment.end,
          children: [
            pw.Text(title, style: pw.TextStyle(fontSize: 14, fontWeight: pw.FontWeight.bold, color: onBrand ? PdfColors.white : accent)),
            pw.Text(number, style: pw.TextStyle(fontSize: 9, color: onBrand ? PdfColors.white : PdfColors.grey800)),
          ],
        ),
      ],
    );

    switch (shape) {
      case DocShape.modern:
        return pw.Container(
          width: double.infinity,
          padding: const pw.EdgeInsets.all(14),
          color: brand,
          child: identity,
        );
      case DocShape.stripe:
        return pw.Row(
          crossAxisAlignment: pw.CrossAxisAlignment.start,
          children: [
            pw.Container(width: 8, height: 72, color: brand),
            pw.SizedBox(width: 12),
            pw.Expanded(child: identity),
          ],
        );
      case DocShape.rounded:
        return pw.Container(
          padding: const pw.EdgeInsets.only(bottom: 12),
          decoration: pw.BoxDecoration(
            border: pw.Border(bottom: pw.BorderSide(color: brand, width: 1.5)),
          ),
          child: identity,
        );
      case DocShape.elegant:
        return pw.Column(children: [
          pw.Container(height: 4, color: accent),
          pw.SizedBox(height: 10),
          identity,
          pw.SizedBox(height: 10),
          pw.Container(height: 1, color: accent),
        ]);
      case DocShape.minimal:
        return pw.Padding(padding: const pw.EdgeInsets.only(bottom: 8), child: identity);
      case DocShape.bold:
        return pw.Column(children: [
          pw.Container(width: double.infinity, padding: const pw.EdgeInsets.all(14), color: brand, child: identity),
          pw.Container(height: 6, color: accent),
        ]);
      case DocShape.frame:
        return pw.Container(
          padding: const pw.EdgeInsets.all(12),
          decoration: pw.BoxDecoration(border: pw.Border.all(color: brand, width: 1.6)),
          child: identity,
        );
      case DocShape.split:
        return pw.Row(children: [
          pw.Expanded(
            child: pw.Container(
              padding: const pw.EdgeInsets.all(12),
              color: brand,
              child: pw.Text(
                company.companyName.isEmpty ? 'DEVI PRO' : company.companyName,
                style: pw.TextStyle(fontSize: 14, fontWeight: pw.FontWeight.bold, color: PdfColors.white),
              ),
            ),
          ),
          pw.Expanded(
            child: pw.Container(
              padding: const pw.EdgeInsets.all(12),
              color: accent,
              child: pw.Column(
                crossAxisAlignment: pw.CrossAxisAlignment.end,
                children: [
                  pw.Text(title, style: pw.TextStyle(fontSize: 14, fontWeight: pw.FontWeight.bold, color: PdfColors.white)),
                  pw.Text(number, style: const pw.TextStyle(fontSize: 9, color: PdfColors.white)),
                ],
              ),
            ),
          ),
        ]);
      case DocShape.stamp:
        return pw.Row(
          crossAxisAlignment: pw.CrossAxisAlignment.start,
          children: [
            pw.Expanded(
              child: pw.Container(
                padding: const pw.EdgeInsets.only(bottom: 12),
                decoration: pw.BoxDecoration(border: pw.Border(bottom: pw.BorderSide(color: brand, width: 2))),
                child: identity,
              ),
            ),
            pw.SizedBox(width: 10),
            pw.Container(
              width: 52,
              height: 52,
              alignment: pw.Alignment.center,
              decoration: pw.BoxDecoration(
                shape: pw.BoxShape.circle,
                border: pw.Border.all(color: accent, width: 2),
              ),
              child: pw.Text(title.substring(0, 1),
                  style: pw.TextStyle(fontSize: 16, fontWeight: pw.FontWeight.bold, color: accent)),
            ),
          ],
        );
      case DocShape.classic:
        return pw.Container(
          padding: const pw.EdgeInsets.only(bottom: 12),
          decoration: pw.BoxDecoration(
            border: pw.Border(bottom: pw.BorderSide(color: brand, width: 2)),
          ),
          child: identity,
        );
    }
  }

  static pw.Widget _tableHeader(PdfColor brand) {
    return pw.Container(
      padding: const pw.EdgeInsets.only(bottom: 6),
      decoration: const pw.BoxDecoration(
        border: pw.Border(bottom: pw.BorderSide(color: PdfColors.grey400)),
      ),
      child: pw.Row(children: [
        pw.Expanded(flex: 5, child: pw.Text('DESCRIPTION', style: const pw.TextStyle(fontSize: 8, color: PdfColors.grey700))),
        pw.SizedBox(width: 36, child: pw.Text('QTÉ', textAlign: pw.TextAlign.center, style: const pw.TextStyle(fontSize: 8, color: PdfColors.grey700))),
        pw.SizedBox(width: 70, child: pw.Text('P.U.', textAlign: pw.TextAlign.right, style: const pw.TextStyle(fontSize: 8, color: PdfColors.grey700))),
        pw.SizedBox(width: 78, child: pw.Text('MONTANT', textAlign: pw.TextAlign.right, style: const pw.TextStyle(fontSize: 8, color: PdfColors.grey700))),
      ]),
    );
  }

  static pw.Widget _tableRow(QuoteLine line, String currency) {
    String qty() {
      if (line.quantity == line.quantity.roundToDouble()) return line.quantity.toStringAsFixed(0);
      return line.quantity.toStringAsFixed(2);
    }

    String money(num v) => formatMoney(v, currency: currency, withCode: false);
    return pw.Padding(
      padding: const pw.EdgeInsets.symmetric(vertical: 6),
      child: pw.Row(
        crossAxisAlignment: pw.CrossAxisAlignment.start,
        children: [
          pw.Expanded(flex: 5, child: pw.Text(line.description, style: const pw.TextStyle(fontSize: 10))),
          pw.SizedBox(width: 36, child: pw.Text(qty(), textAlign: pw.TextAlign.center, style: const pw.TextStyle(fontSize: 10))),
          pw.SizedBox(width: 70, child: pw.Text(money(line.unitPrice), textAlign: pw.TextAlign.right, style: const pw.TextStyle(fontSize: 10))),
          pw.SizedBox(width: 78, child: pw.Text(money(line.amount), textAlign: pw.TextAlign.right, style: const pw.TextStyle(fontSize: 10))),
        ],
      ),
    );
  }

  static PdfColor _pdfColor(String hex, PdfColor fallback) {
    var h = hex.trim().replaceAll('#', '');
    if (h.length == 6) h = 'FF$h';
    if (h.length != 8) return fallback;
    final n = int.tryParse(h, radix: 16);
    return n == null ? fallback : PdfColor.fromInt(n);
  }
}
