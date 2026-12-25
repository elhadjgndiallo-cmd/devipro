import 'dart:typed_data';

import 'package:http/http.dart' as http;
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';

import '../models/models.dart';
import '../widgets/common_widgets.dart';
import '../widgets/rich_markup.dart';
import 'doc_labels.dart';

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
    final labels = DocLabels(company.language == 'en');
    final isPaid = paid || quote.status == QuoteStatus.paye;
    final shape = company.docShape;
    final alt = _tint(brand, 0.10);
    final soft = _tint(accent, 0.22);
    final doc = pw.Document();

    doc.addPage(
      pw.MultiPage(
        pageFormat: PdfPageFormat.a4,
        margin: pw.EdgeInsets.zero,
        header: (ctx) => pw.Column(
          mainAxisSize: pw.MainAxisSize.min,
          children: [
            _chrome(shape, brand, accent, company, logo, title, number, ctx.pageNumber == 1),
            if (ctx.pageNumber > 1) pw.SizedBox(height: 8),
          ],
        ),
        footer: (ctx) => _footer(shape, brand, accent, company, quote, labels, isInvoice, isPaid, ctx.pageNumber, ctx.pagesCount),
        build: (ctx) => _body(
          quote: quote,
          company: company,
          brand: brand,
          accent: accent,
          alt: alt,
          soft: soft,
          labels: labels,
          title: title,
          number: number,
          isInvoice: isInvoice,
          isPaid: isPaid,
          shape: shape,
        ),
      ),
    );
    return doc.save();
  }

  static List<pw.Widget> _body({
    required Quote quote,
    required CompanyProfile company,
    required PdfColor brand,
    required PdfColor accent,
    required PdfColor alt,
    required PdfColor soft,
    required DocLabels labels,
    required String title,
    required String number,
    required bool isInvoice,
    required bool isPaid,
    required DocShape shape,
  }) {
    final pad = shape == DocShape.stripe ? 28.0 : 36.0;
    return [
      pw.Padding(
        padding: pw.EdgeInsets.fromLTRB(pad, 14, pad, 0),
        child: pw.Column(
          mainAxisSize: pw.MainAxisSize.min,
          crossAxisAlignment: pw.CrossAxisAlignment.stretch,
          children: [
            if (shape != DocShape.stripe && shape != DocShape.split) _titleBlock(shape, brand, title, number, labels, quote),
            if (isPaid) ...[
              pw.SizedBox(height: 8),
              pw.Align(
                alignment: pw.Alignment.centerLeft,
                child: pw.Container(
                  padding: const pw.EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: pw.BoxDecoration(
                    color: PdfColor.fromInt(0xFF3F7D58),
                    borderRadius: pw.BorderRadius.circular(5),
                  ),
                  child: pw.Text('✓  ${labels.paid}',
                      style: pw.TextStyle(fontSize: 10, fontWeight: pw.FontWeight.bold, color: PdfColors.white)),
                ),
              ),
            ],
            pw.SizedBox(height: 14),
            _parties(quote, company, brand, soft, labels, title, number),
            if (quote.isOffer && !isInvoice) ..._offerBlocks(quote, company, brand, accent, alt, labels) else ...[
              pw.SizedBox(height: 16),
              _itemsTable(quote, company, brand, alt, labels),
              pw.SizedBox(height: 10),
              _totals(quote, company, brand, alt, labels),
            ],
            pw.SizedBox(height: 20),
            pw.Text(
              isInvoice ? (isPaid ? labels.thanks : labels.dueNote) : labels.confirm,
              style: const pw.TextStyle(fontSize: 9.5, color: PdfColors.grey700),
            ),
          ],
        ),
      ),
    ];
  }

  static pw.Widget _titleBlock(DocShape shape, PdfColor brand, String title, String number, DocLabels labels, Quote quote) {
    if (shape == DocShape.classic || shape == DocShape.bold) {
      return pw.SizedBox();
    }
    final muted = shape == DocShape.minimal;
    return pw.Row(
      crossAxisAlignment: pw.CrossAxisAlignment.start,
      children: [
        pw.Expanded(
          child: pw.Text(
            title,
            style: pw.TextStyle(
              fontSize: muted ? 16 : 22,
              fontWeight: pw.FontWeight.bold,
              color: muted ? PdfColors.grey600 : brand,
              letterSpacing: muted ? 2 : 0.6,
            ),
          ),
        ),
        pw.Column(
          crossAxisAlignment: pw.CrossAxisAlignment.end,
          children: [
            pw.Text('# $number', style: pw.TextStyle(fontSize: 10, fontWeight: pw.FontWeight.bold, color: brand)),
            pw.SizedBox(height: 2),
            pw.Text('${labels.issued} ${formatDocDate(quote.date)}',
                style: const pw.TextStyle(fontSize: 9, color: PdfColors.grey700)),
          ],
        ),
      ],
    );
  }

  static pw.Widget _parties(
    Quote quote,
    CompanyProfile company,
    PdfColor brand,
    PdfColor soft,
    DocLabels labels,
    String title,
    String number,
  ) {
    return pw.Row(
      crossAxisAlignment: pw.CrossAxisAlignment.start,
      children: [
        pw.Expanded(child: _partyCol(labels.billFrom, _companyLines(company))),
        pw.SizedBox(width: 12),
        pw.Expanded(child: _partyCol(labels.billTo, _clientLines(quote))),
        pw.SizedBox(width: 12),
        pw.Expanded(
          child: pw.Container(
            padding: const pw.EdgeInsets.all(10),
            decoration: pw.BoxDecoration(color: soft, borderRadius: pw.BorderRadius.circular(8)),
            child: pw.Column(
              crossAxisAlignment: pw.CrossAxisAlignment.start,
              children: [
                pw.Text('$title #$number', style: pw.TextStyle(fontSize: 10, fontWeight: pw.FontWeight.bold, color: brand)),
                pw.SizedBox(height: 4),
                pw.Text(labels.due, style: pw.TextStyle(fontSize: 9.5, fontWeight: pw.FontWeight.bold)),
                pw.Text('${labels.issued} ${formatDocDate(quote.date)}',
                    style: const pw.TextStyle(fontSize: 8.5, color: PdfColors.grey700)),
              ],
            ),
          ),
        ),
      ],
    );
  }

  static pw.Widget _partyCol(String label, List<String> lines) {
    return pw.Column(
      crossAxisAlignment: pw.CrossAxisAlignment.start,
      children: [
        pw.Text(label, style: pw.TextStyle(fontSize: 10, fontWeight: pw.FontWeight.bold)),
        pw.SizedBox(height: 4),
        for (final line in lines)
          pw.Padding(
            padding: const pw.EdgeInsets.only(bottom: 1.5),
            child: pw.Text(line, style: const pw.TextStyle(fontSize: 9.5, color: PdfColors.grey800)),
          ),
      ],
    );
  }

  static List<String> _companyLines(CompanyProfile company) {
    return [
      company.companyName.isEmpty ? 'DEVI PRO' : company.companyName,
      if (company.ownerName.isNotEmpty) company.ownerName,
      if (company.phone.isNotEmpty) company.phone,
      if (company.email.isNotEmpty) company.email,
      if (company.address.isNotEmpty) company.address,
    ];
  }

  static List<String> _clientLines(Quote quote) {
    return [
      quote.client.name,
      if (quote.client.phone.trim().isNotEmpty) quote.client.phone,
      if (quote.client.email.trim().isNotEmpty) quote.client.email,
      if (quote.client.address.trim().isNotEmpty) quote.client.address,
    ];
  }

  static List<pw.Widget> _offerBlocks(
    Quote quote,
    CompanyProfile company,
    PdfColor brand,
    PdfColor accent,
    PdfColor alt,
    DocLabels labels,
  ) {
    final out = <pw.Widget>[pw.SizedBox(height: 16)];
    if (quote.offerTitle.trim().isNotEmpty) {
      out.add(pw.Center(
        child: pw.Padding(
          padding: const pw.EdgeInsets.only(bottom: 12),
          child: pw.Text(
            quote.offerTitle.trim(),
            textAlign: pw.TextAlign.center,
            style: pw.TextStyle(fontSize: 13, fontWeight: pw.FontWeight.bold, color: brand),
          ),
        ),
      ));
    }
    for (final section in quote.sections) {
      if (section.heading.trim().isNotEmpty) {
        out.add(pw.Text(
          section.heading.trim(),
          style: pw.TextStyle(fontSize: 11, fontWeight: pw.FontWeight.bold, color: brand),
        ));
        out.add(pw.SizedBox(height: 4));
      }
      out.addAll(RichMarkup.toPdf(section.body));
      out.add(pw.SizedBox(height: 10));
    }
    if (quote.items.isNotEmpty) {
      out.add(pw.Text(labels.partnership, style: pw.TextStyle(fontSize: 11, fontWeight: pw.FontWeight.bold, color: brand)));
      out.add(pw.SizedBox(height: 6));
      out.add(_partnershipTable(quote, company, brand, alt, labels));
    }
    return out;
  }

  static pw.Widget _itemsTable(Quote quote, CompanyProfile company, PdfColor brand, PdfColor alt, DocLabels labels) {
    final taxPct = quote.taxRate <= 0 ? '0%' : '${quote.taxRate.toStringAsFixed(0)}%';
    return pw.ClipRRect(
      horizontalRadius: 6,
      verticalRadius: 6,
      child: pw.Table(
        border: const pw.TableBorder(
          horizontalInside: pw.BorderSide(color: PdfColors.grey300, width: 0.4),
        ),
        columnWidths: const {
          0: pw.FlexColumnWidth(4.4),
          1: pw.FlexColumnWidth(0.9),
          2: pw.FlexColumnWidth(1.5),
          3: pw.FlexColumnWidth(0.8),
          4: pw.FlexColumnWidth(1.6),
        },
        children: [
          pw.TableRow(
            decoration: pw.BoxDecoration(color: brand),
            children: [
              _th(labels.description),
              _th(labels.qty, align: pw.TextAlign.center),
              _th(labels.price, align: pw.TextAlign.right),
              _th(labels.tax, align: pw.TextAlign.right),
              _th(labels.amount, align: pw.TextAlign.right),
            ],
          ),
          for (var i = 0; i < quote.items.length; i++)
            pw.TableRow(
              decoration: pw.BoxDecoration(color: i.isOdd ? alt : PdfColors.white),
              children: [
                _tdCol(
                  quote.items[i].label.isNotEmpty ? quote.items[i].label : RichMarkup.plain(quote.items[i].description),
                  quote.items[i].label.isNotEmpty ? RichMarkup.plain(quote.items[i].description) : '',
                ),
                _td(_qty(quote.items[i].quantity), align: pw.TextAlign.center),
                _td(_money(quote.items[i].unitPrice, company.currency), align: pw.TextAlign.right),
                _td(taxPct, align: pw.TextAlign.right),
                _td(_money(quote.items[i].amount, company.currency), align: pw.TextAlign.right, bold: true),
              ],
            ),
        ],
      ),
    );
  }

  static pw.Widget _partnershipTable(Quote quote, CompanyProfile company, PdfColor brand, PdfColor alt, DocLabels labels) {
    return pw.ClipRRect(
      horizontalRadius: 6,
      verticalRadius: 6,
      child: pw.Table(
        border: const pw.TableBorder(
          horizontalInside: pw.BorderSide(color: PdfColors.grey300, width: 0.4),
        ),
        columnWidths: const {
          0: pw.FlexColumnWidth(2.2),
          1: pw.FlexColumnWidth(4.2),
          2: pw.FlexColumnWidth(2.0),
        },
        children: [
          pw.TableRow(
            decoration: pw.BoxDecoration(color: brand),
            children: [
              _th(labels.license),
              _th(labels.description),
              _th(labels.price, align: pw.TextAlign.right),
            ],
          ),
          for (var i = 0; i < quote.items.length; i++)
            pw.TableRow(
              decoration: pw.BoxDecoration(color: i.isOdd ? alt : PdfColors.white),
              children: [
                _td(quote.items[i].label.isEmpty ? RichMarkup.plain(quote.items[i].description) : quote.items[i].label, bold: true),
                pw.Padding(
                  padding: const pw.EdgeInsets.all(7),
                  child: pw.Column(
                    mainAxisSize: pw.MainAxisSize.min,
                    crossAxisAlignment: pw.CrossAxisAlignment.start,
                    children: RichMarkup.toPdf(quote.items[i].description.isEmpty ? ' ' : quote.items[i].description, baseSize: 9),
                  ),
                ),
                _td(
                  '${_money(quote.items[i].unitPrice, company.currency)}${quote.items[i].unit.isEmpty ? '' : ' ${quote.items[i].unit}'}',
                  align: pw.TextAlign.right,
                  bold: true,
                ),
              ],
            ),
        ],
      ),
    );
  }

  static pw.Widget _totals(Quote quote, CompanyProfile company, PdfColor brand, PdfColor alt, DocLabels labels) {
    return pw.Align(
      alignment: pw.Alignment.centerRight,
      child: pw.SizedBox(
        width: 220,
        child: pw.Column(
          children: [
            _totalLine(labels.subtotal, _money(quote.subtotal, company.currency)),
            _totalLine(
              '${labels.tax}${quote.taxRate > 0 ? ' (${quote.taxRate.toStringAsFixed(0)}%)' : ''}',
              _money(quote.taxAmount, company.currency),
            ),
            pw.Container(
              margin: const pw.EdgeInsets.only(top: 4),
              padding: const pw.EdgeInsets.symmetric(horizontal: 8, vertical: 8),
              decoration: pw.BoxDecoration(color: alt, borderRadius: pw.BorderRadius.circular(5)),
              child: pw.Row(
                mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                children: [
                  pw.Text(labels.total, style: pw.TextStyle(fontSize: 12, fontWeight: pw.FontWeight.bold)),
                  pw.Text(_money(quote.total, company.currency),
                      style: pw.TextStyle(fontSize: 12, fontWeight: pw.FontWeight.bold, color: brand)),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  static pw.Widget _totalLine(String label, String value) {
    return pw.Padding(
      padding: const pw.EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      child: pw.Row(
        mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
        children: [
          pw.Text(label, style: const pw.TextStyle(fontSize: 9.5, color: PdfColors.grey700)),
          pw.Text(value, style: const pw.TextStyle(fontSize: 9.5)),
        ],
      ),
    );
  }

  static pw.Widget _th(String text, {pw.TextAlign align = pw.TextAlign.left}) {
    return pw.Padding(
      padding: const pw.EdgeInsets.symmetric(horizontal: 8, vertical: 8),
      child: pw.Text(
        text.toUpperCase(),
        textAlign: align,
        style: pw.TextStyle(fontSize: 8, fontWeight: pw.FontWeight.bold, color: PdfColors.white, letterSpacing: 0.4),
      ),
    );
  }

  static pw.Widget _td(String text, {pw.TextAlign align = pw.TextAlign.left, bool bold = false}) {
    return pw.Padding(
      padding: const pw.EdgeInsets.symmetric(horizontal: 8, vertical: 8),
      child: pw.Text(
        text,
        textAlign: align,
        style: pw.TextStyle(fontSize: 9.5, fontWeight: bold ? pw.FontWeight.bold : pw.FontWeight.normal),
      ),
    );
  }

  static pw.Widget _tdCol(String title, String subtitle) {
    return pw.Padding(
      padding: const pw.EdgeInsets.symmetric(horizontal: 8, vertical: 8),
      child: pw.Column(
        mainAxisSize: pw.MainAxisSize.min,
        crossAxisAlignment: pw.CrossAxisAlignment.start,
        children: [
          pw.Text(title, style: pw.TextStyle(fontSize: 9.5, fontWeight: pw.FontWeight.bold)),
          if (subtitle.trim().isNotEmpty)
            pw.Text(subtitle, style: const pw.TextStyle(fontSize: 8, color: PdfColors.grey700)),
        ],
      ),
    );
  }

  static pw.Widget _chrome(
    DocShape shape,
    PdfColor brand,
    PdfColor accent,
    CompanyProfile company,
    pw.MemoryImage? logo,
    String title,
    String number,
    bool firstPage,
  ) {
    final name = company.companyName.isEmpty ? 'DEVI PRO' : company.companyName;
    if (!firstPage) {
      return pw.Container(
        color: brand,
        padding: const pw.EdgeInsets.symmetric(horizontal: 36, vertical: 8),
        child: pw.Row(
          children: [
            pw.Expanded(
              child: pw.Text(name, style: pw.TextStyle(fontSize: 9, fontWeight: pw.FontWeight.bold, color: PdfColors.white)),
            ),
            pw.Text('$title  ·  $number', style: const pw.TextStyle(fontSize: 8, color: PdfColors.white)),
          ],
        ),
      );
    }

    switch (shape) {
      case DocShape.classic:
        return pw.Container(
          height: 96,
          child: pw.Stack(
            children: [
              pw.Positioned(
                left: 0,
                top: 0,
                child: pw.CustomPaint(
                  size: const PdfPoint(92, 92),
                  painter: (canvas, size) {
                    canvas
                      ..setFillColor(accent)
                      ..moveTo(0, size.y)
                      ..lineTo(size.x, size.y)
                      ..lineTo(0, 0)
                      ..fillPath();
                  },
                ),
              ),
              pw.Padding(
                padding: const pw.EdgeInsets.fromLTRB(28, 22, 36, 10),
                child: pw.Row(
                  crossAxisAlignment: pw.CrossAxisAlignment.center,
                  children: [
                    _logoBox(logo, company, brand, accent, size: 46),
                    pw.SizedBox(width: 10),
                    pw.Expanded(
                      child: pw.Text(name, style: pw.TextStyle(fontSize: 14, fontWeight: pw.FontWeight.bold, color: brand)),
                    ),
                    pw.Text(title, style: pw.TextStyle(fontSize: 26, fontWeight: pw.FontWeight.bold, color: brand, letterSpacing: 1.4)),
                  ],
                ),
              ),
            ],
          ),
        );
      case DocShape.stripe:
        return pw.Container(
          color: brand,
          padding: const pw.EdgeInsets.fromLTRB(28, 22, 28, 22),
          child: pw.Row(
            children: [
              _logoBox(logo, company, brand, accent, size: 42, onDark: true),
              pw.SizedBox(width: 12),
              pw.Expanded(
                child: pw.Text(name, style: pw.TextStyle(fontSize: 16, fontWeight: pw.FontWeight.bold, color: PdfColors.white)),
              ),
              pw.Column(
                crossAxisAlignment: pw.CrossAxisAlignment.end,
                children: [
                  pw.Text(title, style: pw.TextStyle(fontSize: 20, fontWeight: pw.FontWeight.bold, color: PdfColors.white)),
                  pw.Text('#$number', style: const pw.TextStyle(fontSize: 9, color: PdfColors.white)),
                ],
              ),
            ],
          ),
        );
      case DocShape.modern:
        return pw.Padding(
          padding: const pw.EdgeInsets.fromLTRB(36, 28, 36, 4),
          child: pw.Column(
            children: [
              _logoBox(logo, company, brand, accent, size: 56),
              pw.SizedBox(height: 8),
              pw.Text(name, style: pw.TextStyle(fontSize: 18, fontWeight: pw.FontWeight.bold, color: brand)),
            ],
          ),
        );
      case DocShape.bold:
        return pw.Column(
          children: [
            pw.Container(
              width: double.infinity,
              color: brand,
              padding: const pw.EdgeInsets.fromLTRB(36, 22, 36, 18),
              child: pw.Row(
                children: [
                  _logoBox(logo, company, brand, accent, size: 44, onDark: true),
                  pw.SizedBox(width: 12),
                  pw.Expanded(
                    child: pw.Text(name, style: pw.TextStyle(fontSize: 16, fontWeight: pw.FontWeight.bold, color: PdfColors.white)),
                  ),
                  pw.Text(title, style: pw.TextStyle(fontSize: 22, fontWeight: pw.FontWeight.bold, color: PdfColors.white, letterSpacing: 1)),
                ],
              ),
            ),
            pw.Container(height: 6, color: accent),
          ],
        );
      case DocShape.split:
        return pw.Row(
          children: [
            pw.Expanded(
              child: pw.Container(
                color: brand,
                padding: const pw.EdgeInsets.fromLTRB(28, 20, 16, 20),
                child: pw.Row(
                  children: [
                    _logoBox(logo, company, brand, accent, size: 40, onDark: true),
                    pw.SizedBox(width: 10),
                    pw.Expanded(
                      child: pw.Text(name, style: pw.TextStyle(fontSize: 13, fontWeight: pw.FontWeight.bold, color: PdfColors.white)),
                    ),
                  ],
                ),
              ),
            ),
            pw.Expanded(
              child: pw.Container(
                color: accent,
                padding: const pw.EdgeInsets.fromLTRB(16, 20, 28, 20),
                child: pw.Column(
                  crossAxisAlignment: pw.CrossAxisAlignment.end,
                  children: [
                    pw.Text(title, style: pw.TextStyle(fontSize: 18, fontWeight: pw.FontWeight.bold, color: PdfColors.white)),
                    pw.Text('#$number', style: const pw.TextStyle(fontSize: 9, color: PdfColors.white)),
                  ],
                ),
              ),
            ),
          ],
        );
      case DocShape.elegant:
        return pw.Padding(
          padding: const pw.EdgeInsets.fromLTRB(36, 22, 36, 0),
          child: pw.Column(
            children: [
              pw.Row(
                children: [
                  _logoBox(logo, company, brand, accent, size: 44),
                  pw.SizedBox(width: 10),
                  pw.Expanded(
                    child: pw.Text(name, style: pw.TextStyle(fontSize: 16, fontWeight: pw.FontWeight.bold, color: brand)),
                  ),
                  pw.Text(title, style: pw.TextStyle(fontSize: 22, fontWeight: pw.FontWeight.bold, letterSpacing: 1.2)),
                ],
              ),
              pw.SizedBox(height: 10),
              pw.Container(height: 2, color: brand),
            ],
          ),
        );
      case DocShape.frame:
        return pw.Padding(
          padding: const pw.EdgeInsets.fromLTRB(36, 22, 36, 0),
          child: pw.Row(
            children: [
              _logoBox(logo, company, brand, accent, size: 48),
              pw.SizedBox(width: 12),
              pw.Expanded(
                child: pw.Text(name, style: pw.TextStyle(fontSize: 16, fontWeight: pw.FontWeight.bold, color: brand)),
              ),
              pw.Column(
                crossAxisAlignment: pw.CrossAxisAlignment.end,
                children: [
                  pw.Text(title, style: pw.TextStyle(fontSize: 22, fontWeight: pw.FontWeight.bold, color: brand)),
                  pw.Text('#$number', style: const pw.TextStyle(fontSize: 9, color: PdfColors.grey700)),
                ],
              ),
            ],
          ),
        );
      case DocShape.rounded:
        return pw.Padding(
          padding: const pw.EdgeInsets.fromLTRB(36, 24, 36, 0),
          child: pw.Row(
            children: [
              _logoBox(logo, company, brand, accent, size: 48),
              pw.SizedBox(width: 10),
              pw.Expanded(
                child: pw.Column(
                  crossAxisAlignment: pw.CrossAxisAlignment.start,
                  children: [
                    pw.Text(name, style: pw.TextStyle(fontSize: 14, fontWeight: pw.FontWeight.bold, color: brand)),
                    if (company.email.isNotEmpty)
                      pw.Text(company.email, style: const pw.TextStyle(fontSize: 8, color: PdfColors.grey700)),
                  ],
                ),
              ),
              pw.Text(title, style: pw.TextStyle(fontSize: 24, fontWeight: pw.FontWeight.bold, letterSpacing: 1.4)),
            ],
          ),
        );
      case DocShape.stamp:
        return pw.Padding(
          padding: const pw.EdgeInsets.fromLTRB(36, 24, 36, 4),
          child: pw.Column(
            children: [
              _logoBox(logo, company, brand, accent, size: 58),
              pw.SizedBox(height: 6),
              pw.Text(name.toUpperCase(), style: pw.TextStyle(fontSize: 16, fontWeight: pw.FontWeight.bold, color: brand)),
            ],
          ),
        );
      case DocShape.minimal:
        return pw.Padding(
          padding: const pw.EdgeInsets.fromLTRB(36, 24, 36, 0),
          child: pw.Row(
            children: [
              _logoBox(logo, company, brand, accent, size: 40),
              pw.SizedBox(width: 10),
              pw.Expanded(
                child: pw.Column(
                  crossAxisAlignment: pw.CrossAxisAlignment.start,
                  children: [
                    pw.Text(name, style: pw.TextStyle(fontSize: 14, fontWeight: pw.FontWeight.bold)),
                    if (company.address.isNotEmpty)
                      pw.Text(company.address, style: const pw.TextStyle(fontSize: 8, color: PdfColors.grey700)),
                  ],
                ),
              ),
              pw.Text(title, style: const pw.TextStyle(fontSize: 14, color: PdfColors.grey600, letterSpacing: 1.5)),
            ],
          ),
        );
    }
  }

  static pw.Widget _footer(
    DocShape shape,
    PdfColor brand,
    PdfColor accent,
    CompanyProfile company,
    Quote quote,
    DocLabels labels,
    bool isInvoice,
    bool isPaid,
    int page,
    int pages,
  ) {
    final coords = [
      if (company.address.isNotEmpty) company.address,
      if (company.phone.isNotEmpty) company.phone,
      if (company.email.isNotEmpty) company.email,
      if (company.rccmNif.isNotEmpty) company.rccmNif,
    ].join('  ·  ');
    final pageLabel = '$page / $pages';

    if (shape == DocShape.stamp || shape == DocShape.modern) {
      return pw.Container(
        color: shape == DocShape.stamp ? PdfColors.grey900 : brand,
        padding: const pw.EdgeInsets.fromLTRB(36, 12, 36, 14),
        child: pw.Row(
          children: [
            pw.Expanded(
              child: pw.Text(
                coords.isEmpty ? labels.thanks : coords,
                style: const pw.TextStyle(fontSize: 8, color: PdfColors.white),
              ),
            ),
            pw.Text(
              isInvoice ? _money(quote.total, company.currency) : pageLabel,
              style: pw.TextStyle(fontSize: 12, fontWeight: pw.FontWeight.bold, color: PdfColors.white),
            ),
          ],
        ),
      );
    }

    if (shape == DocShape.classic) {
      return pw.Container(
        height: 36,
        child: pw.Stack(
          children: [
            pw.Positioned(
              right: 0,
              bottom: 0,
              child: pw.CustomPaint(
                size: const PdfPoint(48, 36),
                painter: (canvas, size) {
                  canvas
                    ..setFillColor(brand)
                    ..moveTo(size.x, 0)
                    ..lineTo(size.x, size.y)
                    ..lineTo(0, 0)
                    ..fillPath();
                },
              ),
            ),
            pw.Padding(
              padding: const pw.EdgeInsets.fromLTRB(36, 10, 56, 8),
              child: pw.Row(
                children: [
                  pw.Expanded(child: pw.Text(coords, style: const pw.TextStyle(fontSize: 7.5, color: PdfColors.grey600))),
                  pw.Text(pageLabel, style: const pw.TextStyle(fontSize: 8, color: PdfColors.grey600)),
                ],
              ),
            ),
          ],
        ),
      );
    }

    if (shape == DocShape.bold || shape == DocShape.split) {
      return pw.Container(height: 8, color: accent);
    }

    return pw.Padding(
      padding: const pw.EdgeInsets.fromLTRB(36, 8, 36, 14),
      child: pw.Row(
        children: [
          pw.Expanded(child: pw.Text(coords, style: const pw.TextStyle(fontSize: 7.5, color: PdfColors.grey600))),
          pw.Text(pageLabel, style: const pw.TextStyle(fontSize: 8, color: PdfColors.grey600)),
        ],
      ),
    );
  }

  static pw.Widget _logoBox(
    pw.MemoryImage? logo,
    CompanyProfile company,
    PdfColor brand,
    PdfColor accent, {
    double size = 44,
    bool onDark = false,
  }) {
    if (logo != null) {
      return pw.Container(
        width: size,
        height: size,
        child: pw.Image(logo, fit: pw.BoxFit.contain),
      );
    }
    return pw.Container(
      width: size,
      height: size,
      alignment: pw.Alignment.center,
      decoration: pw.BoxDecoration(
        color: onDark ? PdfColors.white : accent,
        borderRadius: pw.BorderRadius.circular(6),
      ),
      child: pw.Text(
        company.initials,
        style: pw.TextStyle(
          fontSize: size * 0.32,
          fontWeight: pw.FontWeight.bold,
          color: onDark ? brand : PdfColors.white,
        ),
      ),
    );
  }

  static String _qty(double q) => q == q.roundToDouble() ? q.toStringAsFixed(0) : q.toStringAsFixed(2);

  static String _money(num v, String currency) => formatMoney(v, currency: currency, withCode: false);

  static PdfColor _tint(PdfColor c, double amount) {
    return PdfColor(
      1 - (1 - c.red) * amount,
      1 - (1 - c.green) * amount,
      1 - (1 - c.blue) * amount,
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
