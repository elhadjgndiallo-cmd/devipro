import 'package:flutter/material.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;

class RichMarkup {
  RichMarkup._();

  static const sizes = [11.0, 12.0, 13.0, 14.0, 16.0, 18.0];

  static const colors = <(String, Color)>[
    ('Noir', Color(0xFF1B1A17)),
    ('Marine', Color(0xFF1B2A4A)),
    ('Or', Color(0xFFC68A1F)),
    ('Rouge', Color(0xFFC1502E)),
    ('Vert', Color(0xFF3F7D58)),
    ('Bleu', Color(0xFF2563EB)),
  ];

  static String plain(String raw) {
    var s = raw;
    s = s.replaceAllMapped(RegExp(r'\*\*([\s\S]*?)\*\*'), (m) => m.group(1) ?? '');
    s = s.replaceAllMapped(RegExp(r'__([\s\S]*?)__'), (m) => m.group(1) ?? '');
    s = s.replaceAllMapped(RegExp(r'\{#([0-9A-Fa-f]{6})\}([\s\S]*?)\{\/c\}'), (m) => m.group(2) ?? '');
    s = s.replaceAllMapped(RegExp(r'\{s(\d+)\}([\s\S]*?)\{\/s\}'), (m) => m.group(2) ?? '');
    return s;
  }

  static Widget toWidget(String raw, {double baseSize = 12.5, Color color = const Color(0xFF1B1A17)}) {
    if (raw.trim().isEmpty) return const SizedBox.shrink();
    final lines = raw.split('\n');
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        for (final line in lines)
          Padding(
            padding: const EdgeInsets.only(bottom: 3),
            child: _lineWidget(line, baseSize, color),
          ),
      ],
    );
  }

  static Widget _lineWidget(String line, double baseSize, Color color) {
    final bullet = line.startsWith('- ') || line.startsWith('• ');
    final numbered = RegExp(r'^(\d+[.)]\s+)').firstMatch(line);
    var content = line;
    String? mark;
    if (bullet) {
      mark = '•';
      content = line.substring(2);
    } else if (numbered != null) {
      mark = numbered.group(1)!.trim();
      content = line.substring(numbered.end);
    }
    final rich = Text.rich(
      TextSpan(children: parseInline(content, RichInlineStyle(size: baseSize, color: color))),
    );
    if (mark == null) return rich;
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(
          width: bullet ? 16 : 22,
          child: Text(mark, style: TextStyle(fontSize: baseSize, height: 1.35, color: color, fontWeight: FontWeight.w600)),
        ),
        Expanded(child: rich),
      ],
    );
  }

  static List<InlineSpan> parseInline(String text, RichInlineStyle style) {
    if (text.isEmpty) return [];
    final patterns = <(String, RegExp)>[
      ('c', RegExp(r'\{#([0-9A-Fa-f]{6})\}([\s\S]*?)\{\/c\}')),
      ('s', RegExp(r'\{s(\d+)\}([\s\S]*?)\{\/s\}')),
      ('b', RegExp(r'\*\*([\s\S]*?)\*\*')),
      ('i', RegExp(r'__([\s\S]*?)__')),
    ];
    Match? best;
    var kind = '';
    for (final p in patterns) {
      final m = p.$2.firstMatch(text);
      if (m != null && (best == null || m.start < best.start)) {
        best = m;
        kind = p.$1;
      }
    }
    if (best == null) {
      return [TextSpan(text: text, style: style.toTextStyle())];
    }
    final out = <InlineSpan>[];
    if (best.start > 0) {
      out.add(TextSpan(text: text.substring(0, best.start), style: style.toTextStyle()));
    }
    var next = style;
    String inner;
    if (kind == 'c') {
      final hex = best.group(1)!;
      inner = best.group(2)!;
      next = style.copyWith(color: Color(int.parse('FF$hex', radix: 16)));
    } else if (kind == 's') {
      inner = best.group(2)!;
      next = style.copyWith(size: double.tryParse(best.group(1)!));
    } else {
      inner = best.group(1)!;
      next = kind == 'b' ? style.copyWith(bold: true) : style.copyWith(italic: true);
    }
    out.addAll(parseInline(inner, next));
    out.addAll(parseInline(text.substring(best.end), style));
    return out;
  }

  static List<pw.Widget> toPdf(String raw, {double baseSize = 10, PdfColor color = PdfColors.grey900}) {
    if (raw.trim().isEmpty) return [];
    return [
      for (final line in raw.split('\n'))
        pw.Padding(
          padding: const pw.EdgeInsets.only(bottom: 2),
          child: _pdfLine(line, baseSize, color),
        ),
    ];
  }

  static pw.Widget _pdfLine(String line, double baseSize, PdfColor color) {
    final bullet = line.startsWith('- ') || line.startsWith('• ');
    final numbered = RegExp(r'^(\d+[.)]\s+)').firstMatch(line);
    var content = line;
    String? mark;
    if (bullet) {
      mark = '•';
      content = line.substring(2);
    } else if (numbered != null) {
      mark = numbered.group(1)!.trim();
      content = line.substring(numbered.end);
    }
    final rich = pw.RichText(
      text: pw.TextSpan(children: parsePdfInline(content, PdfInlineStyle(size: baseSize, color: color))),
    );
    if (mark == null) return rich;
    return pw.Row(
      crossAxisAlignment: pw.CrossAxisAlignment.start,
      children: [
        pw.SizedBox(
          width: bullet ? 12 : 16,
          child: pw.Text(mark, style: pw.TextStyle(fontSize: baseSize, fontWeight: pw.FontWeight.bold, color: color)),
        ),
        pw.Expanded(child: rich),
      ],
    );
  }

  static List<pw.InlineSpan> parsePdfInline(String text, PdfInlineStyle style) {
    if (text.isEmpty) return [];
    final patterns = <(String, RegExp)>[
      ('c', RegExp(r'\{#([0-9A-Fa-f]{6})\}([\s\S]*?)\{\/c\}')),
      ('s', RegExp(r'\{s(\d+)\}([\s\S]*?)\{\/s\}')),
      ('b', RegExp(r'\*\*([\s\S]*?)\*\*')),
      ('i', RegExp(r'__([\s\S]*?)__')),
    ];
    Match? best;
    var kind = '';
    for (final p in patterns) {
      final m = p.$2.firstMatch(text);
      if (m != null && (best == null || m.start < best.start)) {
        best = m;
        kind = p.$1;
      }
    }
    if (best == null) {
      return [pw.TextSpan(text: text, style: style.toPdfStyle())];
    }
    final out = <pw.InlineSpan>[];
    if (best.start > 0) {
      out.add(pw.TextSpan(text: text.substring(0, best.start), style: style.toPdfStyle()));
    }
    var next = style;
    String inner;
    if (kind == 'c') {
      final hex = best.group(1)!;
      inner = best.group(2)!;
      next = style.copyWith(color: PdfColor.fromInt(int.parse('FF$hex', radix: 16)));
    } else if (kind == 's') {
      inner = best.group(2)!;
      next = style.copyWith(size: double.tryParse(best.group(1)!));
    } else {
      inner = best.group(1)!;
      next = kind == 'b' ? style.copyWith(bold: true) : style.copyWith(italic: true);
    }
    out.addAll(parsePdfInline(inner, next));
    out.addAll(parsePdfInline(text.substring(best.end), style));
    return out;
  }
}

class RichInlineStyle {
  final bool bold;
  final bool italic;
  final Color? color;
  final double? size;
  const RichInlineStyle({this.bold = false, this.italic = false, this.color, this.size});

  RichInlineStyle copyWith({bool? bold, bool? italic, Color? color, double? size}) => RichInlineStyle(
        bold: bold ?? this.bold,
        italic: italic ?? this.italic,
        color: color ?? this.color,
        size: size ?? this.size,
      );

  TextStyle toTextStyle() => TextStyle(
        fontWeight: bold ? FontWeight.w700 : FontWeight.w400,
        fontStyle: italic ? FontStyle.italic : FontStyle.normal,
        color: color,
        fontSize: size,
        height: 1.35,
      );
}

class PdfInlineStyle {
  final bool bold;
  final bool italic;
  final PdfColor? color;
  final double? size;
  const PdfInlineStyle({this.bold = false, this.italic = false, this.color, this.size});

  PdfInlineStyle copyWith({bool? bold, bool? italic, PdfColor? color, double? size}) => PdfInlineStyle(
        bold: bold ?? this.bold,
        italic: italic ?? this.italic,
        color: color ?? this.color,
        size: size ?? this.size,
      );

  pw.TextStyle toPdfStyle() => pw.TextStyle(
        fontWeight: bold ? pw.FontWeight.bold : pw.FontWeight.normal,
        fontStyle: italic ? pw.FontStyle.italic : pw.FontStyle.normal,
        color: color,
        fontSize: size,
      );
}
