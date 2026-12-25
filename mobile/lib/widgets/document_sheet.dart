import 'package:flutter/material.dart';

import '../models/models.dart';
import '../services/doc_labels.dart';
import '../theme/app_theme.dart';
import '../widgets/common_widgets.dart';
import '../widgets/company_logo.dart';
import '../widgets/rich_markup.dart';

/// Aperçu écran d'un devis / offre / facture — calqué sur des factures pro.
class DocumentSheet extends StatelessWidget {
  final Quote quote;
  final CompanyProfile company;
  final Color brand;
  final Color accent;
  final bool isInvoice;
  final String? invoiceNumber;
  final bool paid;

  const DocumentSheet({
    super.key,
    required this.quote,
    required this.company,
    required this.brand,
    required this.accent,
    required this.isInvoice,
    this.invoiceNumber,
    required this.paid,
  });

  DocLabels get _l => DocLabels(company.language == 'en');
  String get _title => quote.heading(isInvoice: isInvoice);
  String get _number => isInvoice ? (invoiceNumber ?? quote.number) : quote.number;
  Color get _alt => Color.alphaBlend(brand.withValues(alpha: 0.08), Colors.white);
  Color get _soft => Color.alphaBlend(accent.withValues(alpha: 0.16), Colors.white);

  @override
  Widget build(BuildContext context) {
    final shape = company.docShape;
    return ColoredBox(
      color: Colors.white,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _chrome(shape),
          Padding(
            padding: EdgeInsets.fromLTRB(shape == DocShape.stripe ? 18 : 20, 16, 20, 20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                if (shape != DocShape.stripe && shape != DocShape.split && shape != DocShape.classic && shape != DocShape.bold)
                  _titleRow(shape),
                if (paid) ...[
                  const SizedBox(height: 8),
                  Align(
                    alignment: Alignment.centerLeft,
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                      decoration: BoxDecoration(
                        color: AppColors.green,
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: Text('✓  ${_l.paid}',
                          style: AppFonts.body(size: 11, weight: FontWeight.w700, color: Colors.white)),
                    ),
                  ),
                ],
                const SizedBox(height: 14),
                _parties(),
                if (quote.isOffer && !isInvoice) ..._offerBody() else ...[
                  const SizedBox(height: 16),
                  _itemsTable(),
                  const SizedBox(height: 8),
                  _totals(),
                ],
                const SizedBox(height: 18),
                Text(
                  isInvoice ? (paid ? _l.thanks : _l.dueNote) : _l.confirm,
                  style: AppFonts.body(size: 10.5, color: AppColors.inkSoft),
                ),
              ],
            ),
          ),
          _footer(shape),
        ],
      ),
    );
  }

  Widget _footer(DocShape shape) {
    final coords = [
      if (company.address.isNotEmpty) company.address,
      if (company.phone.isNotEmpty) company.phone,
      if (company.email.isNotEmpty) company.email,
    ].join('  ·  ');
    if (shape == DocShape.stamp || shape == DocShape.modern) {
      return Container(
        color: shape == DocShape.stamp ? const Color(0xFF1A1A1A) : brand,
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
        child: Row(
          children: [
            Expanded(
              child: Text(coords.isEmpty ? _l.thanks : coords,
                  style: AppFonts.body(size: 9, color: Colors.white70)),
            ),
            Text(
              isInvoice ? _money(quote.total) : _title,
              style: AppFonts.body(size: 12, weight: FontWeight.w700, color: Colors.white),
            ),
          ],
        ),
      );
    }
    if (shape == DocShape.classic) {
      return SizedBox(
        height: 28,
        child: Stack(
          children: [
            Align(
              alignment: Alignment.bottomRight,
              child: CustomPaint(size: const Size(36, 28), painter: _CornerPainter(brand, flip: true)),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 8, 44, 6),
              child: Text(coords, style: AppFonts.body(size: 8.5, color: AppColors.inkSoft)),
            ),
          ],
        ),
      );
    }
    if (shape == DocShape.bold || shape == DocShape.split) {
      return Container(height: 8, color: accent);
    }
    return const SizedBox(height: 8);
  }

  Widget _chrome(DocShape shape) {
    switch (shape) {
      case DocShape.stripe:
        return Container(
          color: brand,
          padding: const EdgeInsets.fromLTRB(16, 18, 16, 18),
          child: Row(
            children: [
              _logo(36, onDark: true),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  company.companyName.isEmpty ? 'DEVI PRO' : company.companyName,
                  style: AppFonts.display(size: 15, weight: FontWeight.w700, color: Colors.white),
                ),
              ),
              Text(_title, style: AppFonts.display(size: 18, weight: FontWeight.w700, color: Colors.white)),
            ],
          ),
        );
      case DocShape.modern:
        return Padding(
          padding: const EdgeInsets.fromLTRB(20, 22, 20, 8),
          child: Column(
            children: [
              _logo(56, onDark: false),
              const SizedBox(height: 8),
              Text(
                company.companyName.isEmpty ? 'DEVI PRO' : company.companyName,
                style: AppFonts.display(size: 18, weight: FontWeight.w700, color: brand),
              ),
            ],
          ),
        );
      case DocShape.bold:
        return Column(
          children: [
            Container(
              width: double.infinity,
              color: brand,
              padding: const EdgeInsets.fromLTRB(20, 18, 20, 16),
              child: Row(
                children: [
                  _logo(40, onDark: true),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      company.companyName.isEmpty ? 'DEVI PRO' : company.companyName,
                      style: AppFonts.display(size: 16, weight: FontWeight.w700, color: Colors.white),
                    ),
                  ),
                ],
              ),
            ),
            Container(height: 6, color: accent),
          ],
        );
      case DocShape.split:
        return Row(
          children: [
            Expanded(
              child: Container(
                color: brand,
                padding: const EdgeInsets.all(16),
                child: Row(
                  children: [
                    _logo(36, onDark: true),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        company.companyName.isEmpty ? 'DEVI PRO' : company.companyName,
                        maxLines: 2,
                        style: AppFonts.display(size: 14, weight: FontWeight.w700, color: Colors.white),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            Expanded(
              child: Container(
                color: accent,
                padding: const EdgeInsets.all(16),
                alignment: Alignment.centerRight,
                child: Text(_title, style: AppFonts.display(size: 18, weight: FontWeight.w700, color: Colors.white)),
              ),
            ),
          ],
        );
      case DocShape.classic:
        return SizedBox(
          height: 92,
          child: Stack(
            children: [
              Positioned(
                left: 0,
                top: 0,
                child: CustomPaint(
                  size: const Size(88, 88),
                  painter: _CornerPainter(accent),
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(18, 16, 18, 8),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    _logo(48, onDark: false),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        company.companyName.isEmpty ? 'DEVI PRO' : company.companyName,
                        style: AppFonts.display(size: 15, weight: FontWeight.w700, color: brand),
                      ),
                    ),
                    Text(_title, style: AppFonts.display(size: 22, weight: FontWeight.w700, color: brand)),
                  ],
                ),
              ),
            ],
          ),
        );
      default:
        return Padding(
          padding: const EdgeInsets.fromLTRB(20, 18, 20, 0),
          child: Row(
            children: [
              _logo(44, onDark: false),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  company.companyName.isEmpty ? 'DEVI PRO' : company.companyName,
                  style: AppFonts.display(size: 16, weight: FontWeight.w700, color: brand),
                ),
              ),
            ],
          ),
        );
    }
  }

  Widget _titleRow(DocShape shape) {
    final numberColor = shape == DocShape.minimal ? AppColors.inkSoft : brand;
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          child: Text(
            _title,
            style: AppFonts.display(
              size: shape == DocShape.minimal ? 16 : 22,
              weight: FontWeight.w700,
              color: shape == DocShape.minimal ? AppColors.inkSoft : brand,
            ),
          ),
        ),
        Column(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Text('# $_number', style: AppFonts.mono(size: 11, weight: FontWeight.w700, color: numberColor)),
            const SizedBox(height: 2),
            Text('${_l.issued} ${formatDocDate(quote.date)}', style: AppFonts.mono(size: 9.5)),
          ],
        ),
      ],
    );
  }

  Widget _parties() {
    final meta = Container(
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: _soft,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(_title == 'FACTURE' || isInvoice ? '$_title #$_number' : '# $_number',
              style: AppFonts.body(size: 11, weight: FontWeight.w700, color: brand)),
          const SizedBox(height: 4),
          Text(_l.due, style: AppFonts.body(size: 10.5, weight: FontWeight.w700)),
          Text('${_l.issued} ${formatDocDate(quote.date)}', style: AppFonts.mono(size: 9.5)),
        ],
      ),
    );
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(child: _party(_l.billFrom, _companyLines())),
        const SizedBox(width: 10),
        Expanded(child: _party(_l.billTo, _clientLines())),
        const SizedBox(width: 10),
        Expanded(child: meta),
      ],
    );
  }

  Widget _party(String label, List<String> lines) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: AppFonts.body(size: 11, weight: FontWeight.w700)),
        const SizedBox(height: 4),
        for (final line in lines)
          Padding(
            padding: const EdgeInsets.only(bottom: 1),
            child: Text(line, style: AppFonts.body(size: 10.5, color: AppColors.ink)),
          ),
      ],
    );
  }

  List<String> _companyLines() {
    final name = company.companyName.isEmpty ? 'DEVI PRO' : company.companyName;
    return [
      name,
      if (company.ownerName.isNotEmpty) company.ownerName,
      if (company.phone.isNotEmpty) company.phone,
      if (company.email.isNotEmpty) company.email,
      if (company.address.isNotEmpty) company.address,
    ];
  }

  List<String> _clientLines() {
    return [
      quote.client.name,
      if (quote.client.phone.trim().isNotEmpty) quote.client.phone,
      if (quote.client.email.trim().isNotEmpty) quote.client.email,
      if (quote.client.address.trim().isNotEmpty) quote.client.address,
    ];
  }

  List<Widget> _offerBody() {
    return [
      const SizedBox(height: 16),
      if (quote.offerTitle.trim().isNotEmpty)
        Padding(
          padding: const EdgeInsets.only(bottom: 12),
          child: Text(
            quote.offerTitle.trim(),
            textAlign: TextAlign.center,
            style: AppFonts.display(size: 14, weight: FontWeight.w700, color: brand),
          ),
        ),
      for (final section in quote.sections) ...[
        if (section.heading.trim().isNotEmpty)
          Padding(
            padding: const EdgeInsets.only(bottom: 4, top: 6),
            child: Text(section.heading.trim(), style: AppFonts.body(size: 12.5, weight: FontWeight.w700, color: brand)),
          ),
        RichMarkup.toWidget(section.body, baseSize: 11.5),
        const SizedBox(height: 8),
      ],
      if (quote.items.isNotEmpty) ...[
        Padding(
          padding: const EdgeInsets.only(top: 4, bottom: 8),
          child: Text(_l.partnership, style: AppFonts.body(size: 12.5, weight: FontWeight.w700, color: brand)),
        ),
        _partnershipTable(),
      ],
    ];
  }

  Widget _itemsTable() {
    return ClipRRect(
      borderRadius: BorderRadius.circular(8),
      child: Column(
        children: [
          Container(
            color: brand,
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 9),
            child: Row(
              children: [
                Expanded(flex: 5, child: _th(_l.description)),
                SizedBox(width: 36, child: _th(_l.qty, align: TextAlign.center)),
                SizedBox(width: 70, child: _th(_l.price, align: TextAlign.right)),
                SizedBox(width: 48, child: _th(_l.tax, align: TextAlign.right)),
                SizedBox(width: 78, child: _th(_l.amount, align: TextAlign.right)),
              ],
            ),
          ),
          for (var i = 0; i < quote.items.length; i++)
            Container(
              color: i.isOdd ? _alt : Colors.white,
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 9),
              child: _itemRow(quote.items[i]),
            ),
        ],
      ),
    );
  }

  Widget _itemRow(QuoteLine line) {
    final taxPct = quote.taxRate <= 0 ? '0%' : '${quote.taxRate.toStringAsFixed(0)}%';
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          flex: 5,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(line.label.isNotEmpty ? line.label : RichMarkup.plain(line.description),
                  style: AppFonts.body(size: 11.5, weight: FontWeight.w600)),
              if (line.label.isNotEmpty && line.description.trim().isNotEmpty)
                Text(RichMarkup.plain(line.description), style: AppFonts.body(size: 10, color: AppColors.inkSoft)),
            ],
          ),
        ),
        SizedBox(width: 36, child: Text(_qty(line.quantity), textAlign: TextAlign.center, style: AppFonts.mono(size: 11))),
        SizedBox(width: 70, child: Text(_money(line.unitPrice), textAlign: TextAlign.right, style: AppFonts.mono(size: 10.5))),
        SizedBox(width: 48, child: Text(taxPct, textAlign: TextAlign.right, style: AppFonts.mono(size: 10.5))),
        SizedBox(
          width: 78,
          child: Text(_money(line.amount), textAlign: TextAlign.right, style: AppFonts.body(size: 11.5, weight: FontWeight.w600)),
        ),
      ],
    );
  }

  Widget _partnershipTable() {
    return ClipRRect(
      borderRadius: BorderRadius.circular(8),
      child: Column(
        children: [
          Container(
            color: brand,
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 9),
            child: Row(
              children: [
                Expanded(flex: 2, child: _th(_l.license)),
                Expanded(flex: 4, child: _th(_l.description)),
                Expanded(flex: 2, child: _th(_l.price, align: TextAlign.right)),
              ],
            ),
          ),
          for (var i = 0; i < quote.items.length; i++)
            Container(
              color: i.isOdd ? _alt : Colors.white,
              padding: const EdgeInsets.all(10),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    flex: 2,
                    child: Text(quote.items[i].label.isEmpty ? RichMarkup.plain(quote.items[i].description) : quote.items[i].label,
                        style: AppFonts.body(size: 11.5, weight: FontWeight.w700)),
                  ),
                  Expanded(flex: 4, child: RichMarkup.toWidget(quote.items[i].description, baseSize: 10.5)),
                  Expanded(
                    flex: 2,
                    child: Text(
                      '${_money(quote.items[i].unitPrice)}${quote.items[i].unit.isEmpty ? '' : ' ${quote.items[i].unit}'}',
                      textAlign: TextAlign.right,
                      style: AppFonts.mono(size: 11, weight: FontWeight.w600),
                    ),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }

  Widget _totals() {
    return Align(
      alignment: Alignment.centerRight,
      child: SizedBox(
        width: 220,
        child: Column(
          children: [
            _totalLine(_l.subtotal, _money(quote.subtotal)),
            _totalLine('${_l.tax}${quote.taxRate > 0 ? ' (${quote.taxRate.toStringAsFixed(0)}%)' : ''}', _money(quote.taxAmount)),
            Container(
              margin: const EdgeInsets.only(top: 4),
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
              decoration: BoxDecoration(color: _alt, borderRadius: BorderRadius.circular(6)),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(_l.total, style: AppFonts.body(size: 13, weight: FontWeight.w700)),
                  Text(_money(quote.total), style: AppFonts.body(size: 13, weight: FontWeight.w700, color: brand)),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _totalLine(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: AppFonts.body(size: 11, color: AppColors.inkSoft)),
          Text(value, style: AppFonts.mono(size: 11)),
        ],
      ),
    );
  }

  Widget _th(String text, {TextAlign align = TextAlign.left}) {
    return Text(text, textAlign: align, style: AppFonts.mono(size: 9, weight: FontWeight.w700, color: Colors.white));
  }

  Widget _logo(double size, {required bool onDark}) {
    if (company.logoUrl.isNotEmpty) {
      return CompanyLogo(
        url: company.logoUrl,
        initials: company.initials,
        size: size,
        radius: 8,
        background: onDark ? Colors.white24 : accent,
        foreground: onDark ? Colors.white : brand,
      );
    }
    return Container(
      width: size,
      height: size,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: onDark ? Colors.white24 : accent,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Text(company.initials, style: AppFonts.display(size: size * 0.32, weight: FontWeight.w700, color: onDark ? Colors.white : brand)),
    );
  }

  String _qty(double q) => q == q.roundToDouble() ? q.toStringAsFixed(0) : q.toStringAsFixed(2);
  String _money(num v) => formatMoney(v, currency: company.currency, withCode: false);
}

class _CornerPainter extends CustomPainter {
  final Color color;
  final bool flip;
  _CornerPainter(this.color, {this.flip = false});

  @override
  void paint(Canvas canvas, Size size) {
    final path = flip
        ? (Path()
          ..moveTo(size.width, 0)
          ..lineTo(size.width, size.height)
          ..lineTo(0, size.height)
          ..close())
        : (Path()
          ..moveTo(0, 0)
          ..lineTo(size.width, 0)
          ..lineTo(0, size.height)
          ..close());
    canvas.drawPath(path, Paint()..color = color);
  }

  @override
  bool shouldRepaint(covariant _CornerPainter oldDelegate) => oldDelegate.color != color || oldDelegate.flip != flip;
}
