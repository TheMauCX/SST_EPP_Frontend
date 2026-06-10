// ============================================================
// pdf_viewer_dialog.dart
// Widget reutilizable para visualizar PDFs en Flutter Web.
//
// ESTRATEGIA: usa un <iframe> nativo del navegador (Chrome/Edge
// tienen visor de PDF integrado). Cero dependencias externas.
//
// Dos modos:
//   • PdfViewerDialog.fromUrl(url)   → abre URL de Azure
//   • PdfViewerDialog.fromBytes(bytes) → crea un Blob URL temporal
//
// Uso:
//   PdfViewerDialog.show(context, url: fichaTecnicaPath, title: 'Ficha técnica');
//   PdfViewerDialog.show(context, bytes: pdfBytes, title: 'Ficha trabajador');
// ============================================================

// ignore: avoid_web_libraries_in_flutter
import 'dart:html' as html;
import 'dart:ui_web' as ui;
import 'package:flutter/material.dart';
import '../../../core/constants/app_colors.dart';

class PdfViewerDialog extends StatefulWidget {
  final String? url;
  final List<int>? bytes;
  final String title;

  const PdfViewerDialog._({
    this.url,
    this.bytes,
    required this.title,
  });

  /// Muestra el diálogo de visualización de PDF.
  /// Proporciona [url] o [bytes], no ambos.
  static Future<void> show(
    BuildContext context, {
    String? url,
    List<int>? bytes,
    String title = 'Visualizar PDF',
  }) {
    assert(url != null || bytes != null,
        'Debes proporcionar url o bytes');
    return showDialog(
      context: context,
      builder: (_) => PdfViewerDialog._(
        url: url,
        bytes: bytes,
        title: title,
      ),
    );
  }

  @override
  State<PdfViewerDialog> createState() => _PdfViewerDialogState();
}

class _PdfViewerDialogState extends State<PdfViewerDialog> {
  late final String _viewId;
  String? _blobUrl; // solo si usamos bytes

  @override
  void initState() {
    super.initState();
    // ID único para el HtmlElementView
    _viewId = 'pdf-viewer-${DateTime.now().millisecondsSinceEpoch}';
    _registerView();
  }

  void _registerView() {
    final String src;

    if (widget.bytes != null) {
      // Crear un Blob URL temporal a partir de los bytes
      final blob = html.Blob(
        [widget.bytes!],
        'application/pdf',
      );
      _blobUrl = html.Url.createObjectUrl(blob);
      src = _blobUrl!;
    } else {
      src = widget.url!;
    }

    // Registrar el iframe como view nativa de Flutter Web
    ui.platformViewRegistry.registerViewFactory(
      _viewId,
      (int viewId) {
        final iframe = html.IFrameElement()
          ..src = src
          ..style.border = 'none'
          ..style.width = '100%'
          ..style.height = '100%'
          ..setAttribute('frameborder', '0')
          ..setAttribute('allowfullscreen', 'true');
        return iframe;
      },
    );
  }

  @override
  void dispose() {
    // Liberar el Blob URL para no acumular memoria
    if (_blobUrl != null) {
      html.Url.revokeObjectUrl(_blobUrl!);
    }
    super.dispose();
  }

  void _abrirEnNuevaPestana() {
    final url = _blobUrl ?? widget.url!;
    html.window.open(url, '_blank');
  }

  @override
  Widget build(BuildContext context) {
    final isDesktop = MediaQuery.of(context).size.width > 900;

    return Dialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      insetPadding: EdgeInsets.symmetric(
        horizontal: isDesktop ? 40 : 12,
        vertical: isDesktop ? 32 : 16,
      ),
      child: Container(
        constraints: BoxConstraints(
          maxWidth: isDesktop ? 900 : double.infinity,
          maxHeight: MediaQuery.of(context).size.height * 0.9,
        ),
        child: Column(
          children: [
            // ── Barra de título ──────────────────────────────
            Container(
              padding: const EdgeInsets.fromLTRB(20, 14, 12, 14),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius:
                    const BorderRadius.vertical(top: Radius.circular(12)),
                border: Border(
                    bottom: BorderSide(color: Colors.grey.shade200)),
              ),
              child: Row(children: [
                const Icon(Icons.picture_as_pdf,
                    color: Colors.red, size: 22),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    widget.title,
                    style: const TextStyle(
                        fontSize: 16, fontWeight: FontWeight.bold),
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                // Botón abrir en nueva pestaña
                Tooltip(
                  message: 'Abrir en nueva pestaña',
                  child: IconButton(
                    icon: const Icon(Icons.open_in_new, size: 20),
                    color: AppColors.primary,
                    onPressed: _abrirEnNuevaPestana,
                  ),
                ),
                // Cerrar
                IconButton(
                  icon: const Icon(Icons.close, size: 20),
                  color: Colors.grey[600],
                  onPressed: () => Navigator.pop(context),
                ),
              ]),
            ),

            // ── Visor PDF ────────────────────────────────────
            Expanded(
              child: ClipRRect(
                borderRadius:
                    const BorderRadius.vertical(bottom: Radius.circular(12)),
                child: HtmlElementView(viewType: _viewId),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Botón estandarizado para abrir el visor de PDF.
/// Usado en cualquier lugar que tenga una URL de PDF.
class PdfViewerButton extends StatelessWidget {
  final String? url;
  final List<int>? bytes;
  final String title;
  final String label;
  final bool compact;

  const PdfViewerButton({
    super.key,
    this.url,
    this.bytes,
    required this.title,
    this.label = 'Ver PDF',
    this.compact = false,
  });

  bool get _tieneArchivo =>
      (url != null && url!.isNotEmpty) || bytes != null;

  @override
  Widget build(BuildContext context) {
    if (!_tieneArchivo) return const SizedBox.shrink();

    if (compact) {
      return Tooltip(
        message: title,
        child: InkWell(
          onTap: () => PdfViewerDialog.show(
            context,
            url: url,
            bytes: bytes,
            title: title,
          ),
          borderRadius: BorderRadius.circular(6),
          child: Container(
            padding:
                const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
            decoration: BoxDecoration(
              color: Colors.red.withOpacity(0.08),
              borderRadius: BorderRadius.circular(6),
              border:
                  Border.all(color: Colors.red.withOpacity(0.35)),
            ),
            child: Row(mainAxisSize: MainAxisSize.min, children: [
              const Icon(Icons.picture_as_pdf,
                  size: 13, color: Colors.red),
              const SizedBox(width: 4),
              Text(label,
                  style: const TextStyle(
                      fontSize: 11,
                      color: Colors.red,
                      fontWeight: FontWeight.bold)),
            ]),
          ),
        ),
      );
    }

    return InkWell(
      onTap: () => PdfViewerDialog.show(
        context,
        url: url,
        bytes: bytes,
        title: title,
      ),
      borderRadius: BorderRadius.circular(10),
      child: Container(
        padding:
            const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        decoration: BoxDecoration(
          color: Colors.red.withOpacity(0.05),
          border: Border.all(color: Colors.red.withOpacity(0.35)),
          borderRadius: BorderRadius.circular(10),
        ),
        child: Row(children: [
          const Icon(Icons.picture_as_pdf,
              color: Colors.red, size: 22),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(label,
                    style: const TextStyle(
                        fontWeight: FontWeight.w600,
                        color: Colors.red,
                        fontSize: 13)),
                Text('Toca para visualizar el documento PDF',
                    style: TextStyle(
                        color: Colors.grey[600], fontSize: 11)),
              ],
            ),
          ),
          const Icon(Icons.visibility_outlined,
              color: Colors.red, size: 18),
        ]),
      ),
    );
  }
}