import 'package:flutter/material.dart';

import '../models/models.dart';
import '../services/app_settings.dart';
import '../theme/app_theme.dart';

/// Étiquette de section en petites capitales mono — équivalent de
/// `.dp-section-label` dans la maquette.
class SectionLabel extends StatelessWidget {
  final String text;
  const SectionLabel(this.text, {super.key});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 18, 20, 8),
      child: Text(
        text.toUpperCase(),
        style: AppFonts.mono(size: 10.5, weight: FontWeight.w600)
            .copyWith(letterSpacing: 1.2),
      ),
    );
  }
}

/// Badge de statut coloré (Payé / Envoyé / Brouillon / Refusé / Actif / ...).
class StatusBadge extends StatelessWidget {
  final String label;
  final Color color;
  const StatusBadge({super.key, required this.label, required this.color});

  factory StatusBadge.quote(QuoteStatus status) {
    switch (status) {
      case QuoteStatus.paye:
        return StatusBadge(label: status.label, color: AppColors.green);
      case QuoteStatus.envoye:
        return StatusBadge(label: status.label, color: AppColors.gold);
      case QuoteStatus.accepte:
        return StatusBadge(label: status.label, color: AppColors.green);
      case QuoteStatus.brouillon:
        return StatusBadge(label: status.label, color: AppColors.inkSoft);
      case QuoteStatus.refuse:
        return StatusBadge(label: status.label, color: AppColors.terracotta);
    }
  }

  factory StatusBadge.invoice(InvoiceStatus status) {
    switch (status) {
      case InvoiceStatus.paye:
        return StatusBadge(label: status.label, color: AppColors.green);
      case InvoiceStatus.partiel:
        return StatusBadge(label: status.label, color: AppColors.gold);
      case InvoiceStatus.nonPaye:
        return StatusBadge(label: status.label, color: AppColors.terracotta);
    }
  }

  factory StatusBadge.company(CompanyStatus status) {
    switch (status) {
      case CompanyStatus.active:
        return StatusBadge(label: status.label, color: AppColors.green);
      case CompanyStatus.pending:
        return StatusBadge(label: status.label, color: AppColors.gold);
      case CompanyStatus.suspended:
        return StatusBadge(label: status.label, color: AppColors.terracotta);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: color.withOpacity(0.12),
        borderRadius: BorderRadius.circular(AppRadius.pill),
      ),
      child: Text(
        label.toUpperCase(),
        style: AppFonts.mono(size: 9, weight: FontWeight.w700, color: color),
      ),
    );
  }
}

/// Carte statistique du tableau de bord (`.dp-stat-card`).
class StatCard extends StatelessWidget {
  final String label;
  final String value;
  final _StatCardStyle style;
  final VoidCallback? onTap;

  const StatCard.dark({super.key, required this.label, required this.value, this.onTap})
      : style = _StatCardStyle.dark;
  const StatCard.gold({super.key, required this.label, required this.value, this.onTap})
      : style = _StatCardStyle.gold;
  const StatCard.outline({super.key, required this.label, required this.value, this.onTap})
      : style = _StatCardStyle.outline;

  @override
  Widget build(BuildContext context) {
    final bg = switch (style) {
      _StatCardStyle.dark => AppColors.navy,
      _StatCardStyle.gold => AppColors.gold,
      _StatCardStyle.outline => AppColors.paper,
    };
    final fg = style == _StatCardStyle.outline ? AppColors.ink : AppColors.paper;

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(AppRadius.lg),
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.fromLTRB(12, 12, 12, 12),
        decoration: BoxDecoration(
          color: bg,
          borderRadius: BorderRadius.circular(AppRadius.lg),
          border: style == _StatCardStyle.outline
              ? Border.all(color: AppColors.line, width: 1.5)
              : null,
        ),
          child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              label.toUpperCase(),
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: AppFonts.mono(size: 8.5, color: fg.withOpacity(0.85)).copyWith(height: 1.2),
            ),
            const SizedBox(height: 8),
            FittedBox(
              fit: BoxFit.scaleDown,
              alignment: Alignment.centerLeft,
              child: Text(
                value,
                maxLines: 1,
                style: AppFonts.display(size: 18, weight: FontWeight.w600, color: fg).copyWith(height: 1.1),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

enum _StatCardStyle { dark, gold, outline }

/// Tampon circulaire "PAYÉ" — le signature-element de la maquette.
class SealStamp extends StatelessWidget {
  final String text;
  final Color color;
  final double size;

  const SealStamp({super.key, required this.text, this.color = AppColors.green, this.size = 56});

  @override
  Widget build(BuildContext context) {
    return Transform.rotate(
      angle: -0.24,
      child: Container(
        width: size,
        height: size,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          border: Border.all(color: color, width: 2),
        ),
        child: Text(
          text,
          textAlign: TextAlign.center,
          style: AppFonts.mono(size: size * 0.15, weight: FontWeight.w700, color: color)
              .copyWith(letterSpacing: 0.5),
        ),
      ),
    );
  }
}

/// Avatar circulaire/rectangulaire avec initiales (`.dp-devis-avatar` / `.dp-client-avatar`).
class InitialsAvatar extends StatelessWidget {
  final String initials;
  final bool rounded;
  final Color bg;
  final Color fg;
  final double size;

  const InitialsAvatar({
    super.key,
    required this.initials,
    this.rounded = true,
    this.bg = AppColors.bg,
    this.fg = AppColors.navy,
    this.size = 38,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: bg,
        shape: rounded ? BoxShape.circle : BoxShape.rectangle,
        borderRadius: rounded ? null : BorderRadius.circular(10),
        border: bg == AppColors.bg ? Border.all(color: AppColors.line) : null,
      ),
      child: Text(initials, style: AppFonts.display(size: size * 0.36, weight: FontWeight.w600, color: fg)),
    );
  }
}

/// Barre supérieure avec bouton retour (`.dp-topbar`).
class DpTopBar extends StatelessWidget implements PreferredSizeWidget {
  final String title;
  final Color titleColor;
  final List<Widget>? actions;

  const DpTopBar({super.key, required this.title, this.titleColor = AppColors.ink, this.actions});

  @override
  Widget build(BuildContext context) {
    return AppBar(
      backgroundColor: AppColors.bg,
      elevation: 0,
      centerTitle: false,
      leading: Navigator.canPop(context)
          ? Padding(
              padding: const EdgeInsets.only(left: 12),
              child: InkWell(
                onTap: () => Navigator.pop(context),
                borderRadius: BorderRadius.circular(100),
                child: Container(
                  width: 34,
                  height: 34,
                  decoration: BoxDecoration(
                    color: AppColors.bg,
                    shape: BoxShape.circle,
                    border: Border.all(color: AppColors.line),
                  ),
                  child: const Icon(Icons.arrow_back, size: 18, color: AppColors.ink),
                ),
              ),
            )
          : null,
      title: Text(title, style: AppFonts.display(size: 20, weight: FontWeight.w600, color: titleColor)),
      actions: actions,
    );
  }

  @override
  Size get preferredSize => const Size.fromHeight(kToolbarHeight);
}

/// Ligne pointillée façon reçu (`border-bottom: dashed`).
class DashedDivider extends StatelessWidget {
  const DashedDivider({super.key});

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      size: const Size(double.infinity, 1),
      painter: _DashedLinePainter(),
    );
  }
}

class _DashedLinePainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = AppColors.line
      ..strokeWidth = 1;
    const dashWidth = 4.0;
    const dashSpace = 3.0;
    double x = 0;
    while (x < size.width) {
      canvas.drawLine(Offset(x, 0), Offset(x + dashWidth, 0), paint);
      x += dashWidth + dashSpace;
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

String currencySymbol(String? currency) {
  switch ((currency ?? AppSettings.instance.currency).toUpperCase()) {
    case 'USD':
      return r'$';
    case 'CAD':
      return r'C$';
    case 'EUR':
      return '€';
    case 'GBP':
      return '£';
    case 'CHF':
      return 'CHF';
    case 'MAD':
      return 'DH';
    case 'XOF':
      return 'F';
    case 'GNF':
      return 'FG';
    default:
      return (currency ?? AppSettings.instance.currency).toUpperCase();
  }
}

String formatMoney(num value, {String? currency, bool withCode = true}) {
  final code = (currency ?? AppSettings.instance.currency).toUpperCase();
  final whole = code == 'GNF' || code == 'XOF';
  final s = whole ? value.round().toString() : value.toStringAsFixed(2);
  final parts = s.split('.');
  final buffer = StringBuffer();
  final intPart = parts[0];
  for (int i = 0; i < intPart.length; i++) {
    if (i != 0 && (intPart.length - i) % 3 == 0) buffer.write(' ');
    buffer.write(intPart[i]);
  }
  var formatted = buffer.toString();
  if (parts.length > 1) formatted = '$formatted.${parts[1]}';
  if (!withCode) return formatted;
  final symbol = currencySymbol(code);
  if (symbol == r'$' || symbol == '€' || symbol == '£' || symbol == r'C$') {
    return '$symbol$formatted';
  }
  return '$symbol $formatted';
}

String formatGnf(num value, {String? currency, bool withCode = true}) =>
    formatMoney(value, currency: currency, withCode: withCode);
