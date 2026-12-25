import 'package:flutter/material.dart';

import '../theme/app_theme.dart';
import 'rich_markup.dart';

class RichTextEditor extends StatefulWidget {
  final TextEditingController controller;
  final String hint;
  final int minLines;
  const RichTextEditor({
    super.key,
    required this.controller,
    this.hint = 'Rédigez le texte…',
    this.minLines = 5,
  });

  @override
  State<RichTextEditor> createState() => _RichTextEditorState();
}

class _RichTextEditorState extends State<RichTextEditor> {
  void _wrap(String left, String right) {
    final c = widget.controller;
    final sel = c.selection;
    final text = c.text;
    final start = sel.isValid ? sel.start : text.length;
    final end = sel.isValid ? sel.end : text.length;
    final selected = start < end ? text.substring(start, end) : '';
    final next = text.replaceRange(start, end, '$left$selected$right');
    c.value = TextEditingValue(
      text: next,
      selection: TextSelection.collapsed(offset: start + left.length + selected.length),
    );
    setState(() {});
  }

  void _toggleBullets() {
    final c = widget.controller;
    final sel = c.selection;
    final text = c.text;
    if (!sel.isValid) {
      c.text = '${text.isEmpty ? '' : '$text\n'}- ';
      c.selection = TextSelection.collapsed(offset: c.text.length);
      return;
    }
    final lineStart = text.lastIndexOf('\n', sel.start == 0 ? 0 : sel.start - 1) + 1;
    var lineEnd = text.indexOf('\n', sel.end);
    if (lineEnd < 0) lineEnd = text.length;
    final block = text.substring(lineStart, lineEnd);
    final lines = block.split('\n').map((l) {
      if (l.startsWith('- ')) return l.substring(2);
      if (l.startsWith('• ')) return l.substring(2);
      return '- $l';
    }).join('\n');
    c.text = text.replaceRange(lineStart, lineEnd, lines);
    c.selection = TextSelection.collapsed(offset: lineStart + lines.length);
    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 4),
          decoration: BoxDecoration(
            color: AppColors.bg,
            borderRadius: BorderRadius.circular(8),
            border: Border.all(color: AppColors.line),
          ),
          child: Wrap(
            spacing: 2,
            runSpacing: 2,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              _tool('B', () => _wrap('**', '**'), bold: true, tooltip: 'Gras'),
              _tool('I', () => _wrap('__', '__'), italic: true, tooltip: 'Italique'),
              PopupMenuButton<double>(
                tooltip: 'Taille',
                onSelected: (s) => _wrap('{s${s.toInt()}}', '{/s}'),
                itemBuilder: (_) => [
                  for (final s in RichMarkup.sizes)
                    PopupMenuItem(value: s, child: Text('${s.toInt()} pt')),
                ],
                child: const Padding(
                  padding: EdgeInsets.symmetric(horizontal: 8, vertical: 6),
                  child: Icon(Icons.format_size, size: 18, color: AppColors.navy),
                ),
              ),
              PopupMenuButton<Color>(
                tooltip: 'Couleur',
                onSelected: (color) {
                  final hex = (color.toARGB32() & 0xFFFFFF).toRadixString(16).padLeft(6, '0').toUpperCase();
                  _wrap('{#$hex}', '{/c}');
                },
                itemBuilder: (_) => [
                  for (final c in RichMarkup.colors)
                    PopupMenuItem(
                      value: c.$2,
                      child: Row(
                        children: [
                          Container(width: 16, height: 16, decoration: BoxDecoration(color: c.$2, shape: BoxShape.circle)),
                          const SizedBox(width: 8),
                          Text(c.$1),
                        ],
                      ),
                    ),
                ],
                child: const Padding(
                  padding: EdgeInsets.symmetric(horizontal: 8, vertical: 6),
                  child: Icon(Icons.format_color_text, size: 18, color: AppColors.terracotta),
                ),
              ),
              _icon(Icons.format_list_bulleted, _toggleBullets, 'Liste'),
            ],
          ),
        ),
        const SizedBox(height: 6),
        TextField(
          controller: widget.controller,
          minLines: widget.minLines,
          maxLines: 16,
          onChanged: (_) => setState(() {}),
          decoration: InputDecoration(hintText: widget.hint),
        ),
      ],
    );
  }

  Widget _tool(String label, VoidCallback onTap, {bool bold = false, bool italic = false, String? tooltip}) {
    return IconButton(
      tooltip: tooltip,
      visualDensity: VisualDensity.compact,
      onPressed: onTap,
      icon: Text(
        label,
        style: TextStyle(
          fontWeight: bold ? FontWeight.w800 : FontWeight.w600,
          fontStyle: italic ? FontStyle.italic : FontStyle.normal,
          fontSize: 15,
          color: AppColors.navy,
        ),
      ),
    );
  }

  Widget _icon(IconData icon, VoidCallback onTap, String tooltip) {
    return IconButton(
      tooltip: tooltip,
      visualDensity: VisualDensity.compact,
      onPressed: onTap,
      icon: Icon(icon, size: 18, color: AppColors.navy),
    );
  }
}
