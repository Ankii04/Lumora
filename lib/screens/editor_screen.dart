import 'package:flutter/material.dart';
import 'package:flutter_quill/flutter_quill.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';
import 'dart:io';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';
import 'package:url_launcher/url_launcher.dart';
import '../theme/app_theme.dart';

class EditorScreen extends StatefulWidget {
  const EditorScreen({super.key});

  @override
  State<EditorScreen> createState() => _EditorScreenState();
}

class _EditorScreenState extends State<EditorScreen> {
  final QuillController _controller = QuillController.basic();
  final FocusNode _focusNode = FocusNode();
  final ScrollController _scrollCtrl = ScrollController();
  bool _showToolbar = false;

  Future<void> _showSaveDialog() async {
    String tempTitle = 'Untitled Document';
    String selectedFormat = 'PDF';

    final result = await showDialog<bool>(
      context: context,
      builder: (ctx) {
        return StatefulBuilder(
          builder: (context, setDialogState) {
            return AlertDialog(
              backgroundColor: LumoraColors.surface,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
              title: Text('Save Document', style: GoogleFonts.poppins(color: LumoraColors.textPrimary)),
              content: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                   TextField(
                     onChanged: (v) => tempTitle = v,
                     style: const TextStyle(color: LumoraColors.textPrimary),
                     decoration: const InputDecoration(
                       hintText: 'Document Name',
                       hintStyle: TextStyle(color: LumoraColors.textHint),
                     ),
                   ),
                   const SizedBox(height: 16),
                   DropdownButtonFormField<String>(
                     initialValue: selectedFormat,
                     dropdownColor: LumoraColors.surfaceVariant,
                     style: const TextStyle(color: LumoraColors.textPrimary),
                     items: ['PDF', 'Word / Doc'].map((e) => DropdownMenuItem(value: e, child: Text(e))).toList(),
                     onChanged: (v) => setDialogState(() => selectedFormat = v!),
                   ),
                ]
              ),
              actions: [
                TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Cancel')),
                TextButton(onPressed: () => Navigator.pop(ctx, true), child: const Text('Save', style: TextStyle(color: LumoraColors.primary))),
              ],
            );
          }
        );
      }
    );

    if (result == true) {
      if (tempTitle.trim().isEmpty) tempTitle = 'Untitled Document';
      if (selectedFormat == 'PDF') {
        await _exportPdf(tempTitle);
      } else {
        await _exportWord(tempTitle);
      }
    }
  }

  Future<void> _exportPdf(String title) async {
    final plainText = _controller.document.toPlainText();
    final pdf = pw.Document();
    pdf.addPage(
      pw.MultiPage(
        pageFormat: PdfPageFormat.a4,
        margin: const pw.EdgeInsets.all(40),
        header: (ctx) => pw.Column(
          crossAxisAlignment: pw.CrossAxisAlignment.start,
          children: [
            pw.Text(title, style: pw.TextStyle(fontSize: 22, fontWeight: pw.FontWeight.bold)),
            pw.Divider(),
          ],
        ),
        build: (ctx) => [pw.Text(plainText, style: const pw.TextStyle(fontSize: 12, lineSpacing: 1.5))],
      ),
    );
    await Printing.sharePdf(bytes: await pdf.save(), filename: '${title.replaceAll(' ', '_')}.pdf');
  }

  Future<void> _exportWord(String title) async {
    final text = _controller.document.toPlainText();
    final html = '<html><body><h3>$title</h3><pre>$text</pre></body></html>';
    final directory = await getApplicationDocumentsDirectory();
    final file = File('${directory.path}/${title.replaceAll(' ', '_')}.doc');
    await file.writeAsString(html);
    await SharePlus.instance.share(ShareParams(files: [XFile(file.path)]));
  }

  void _clearDocument() {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: LumoraColors.surface,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Text('Clear document?', style: GoogleFonts.poppins(color: LumoraColors.textPrimary)),
        content: Text('This will erase everything.', style: GoogleFonts.poppins(color: LumoraColors.textSecondary)),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancel')),
          TextButton(
            onPressed: () {
              _controller.clear();
              Navigator.pop(ctx);
            },
            child: const Text('Clear', style: TextStyle(color: LumoraColors.error)),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(gradient: LumoraColors.bgGradient),
      child: Column(
        children: [
          // Title bar
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
            child: Row(
              children: [
                GestureDetector(
                  onTap: () => setState(() => _showToolbar = !_showToolbar),
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                    decoration: BoxDecoration(color: LumoraColors.surfaceVariant, borderRadius: BorderRadius.circular(12), border: Border.all(color: LumoraColors.glassBorder)),
                    child: Row(
                      children: [
                        Icon(_showToolbar ? Icons.close_rounded : Icons.text_format_rounded, color: LumoraColors.primary, size: 18),
                        const SizedBox(width: 8),
                        Text('Format', style: GoogleFonts.poppins(color: LumoraColors.textPrimary, fontSize: 13, fontWeight: FontWeight.w600)),
                      ],
                    ),
                  ),
                ),
                const Spacer(),
                IconButton(
                  icon: const Icon(Icons.delete_outline_rounded, color: LumoraColors.textSecondary),
                  onPressed: _clearDocument,
                  tooltip: 'Clear',
                ),
                GestureDetector(
                  onTap: _showSaveDialog,
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                    decoration: BoxDecoration(gradient: LumoraColors.primaryGradient, borderRadius: BorderRadius.circular(12), boxShadow: [BoxShadow(color: LumoraColors.primary.withValues(alpha: 0.3), blurRadius: 8)]),
                    child: Row(
                      children: [
                        const Icon(Icons.save_rounded, color: Colors.white, size: 16),
                        const SizedBox(width: 6),
                        Text('Save', style: GoogleFonts.poppins(color: Colors.white, fontSize: 13, fontWeight: FontWeight.w600)),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),

          // Toolbar
          if (_showToolbar)
            Container(
              margin: const EdgeInsets.fromLTRB(16, 12, 16, 0),
              decoration: BoxDecoration(
                color: LumoraColors.surfaceVariant,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: LumoraColors.glassBorder),
              ),
              child: QuillSimpleToolbar(
                controller: _controller,
              ),
            ),

          // Editor
          Expanded(
            child: Container(
              margin: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(16),
                boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.3), blurRadius: 12, offset: const Offset(0, 4))],
              ),
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(16),
                  child: QuillEditor(
                    controller: _controller,
                    focusNode: _focusNode,
                    scrollController: _scrollCtrl,
                    config: QuillEditorConfig(
                      autoFocus: false,
                      padding: EdgeInsets.zero,
                      onLaunchUrl: (url) async {
                        final uri = Uri.tryParse(url);
                        if (uri != null && await canLaunchUrl(uri)) {
                          await launchUrl(uri);
                        }
                      },
                      customStyles: DefaultStyles(
                        paragraph: DefaultTextBlockStyle(
                          GoogleFonts.inter(color: Colors.black, fontSize: 16, height: 1.5, fontWeight: FontWeight.w400),
                          const HorizontalSpacing(0, 0),
                          const VerticalSpacing(0, 0),
                          const VerticalSpacing(0, 0),
                          null,
                        ),
                        h1: DefaultTextBlockStyle(
                          GoogleFonts.inter(color: Colors.black, fontSize: 32, fontWeight: FontWeight.bold),
                          const HorizontalSpacing(0, 0),
                          const VerticalSpacing(16, 0),
                          const VerticalSpacing(0, 0),
                          null,
                        ),
                        h2: DefaultTextBlockStyle(
                          GoogleFonts.inter(color: Colors.black, fontSize: 24, fontWeight: FontWeight.bold),
                          const HorizontalSpacing(0, 0),
                          const VerticalSpacing(8, 0),
                          const VerticalSpacing(0, 0),
                          null,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    _focusNode.dispose();
    _scrollCtrl.dispose();
    super.dispose();
  }
}
