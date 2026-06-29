// ============================================================
// pdf_viewer_dialog.dart
// Widget reutilizable para visualizar PDFs en Flutter usando Syncfusion.
//
// ESTRATEGIA ACTUALIZADA: Descarga el PDF manualmente en bytes 
// usando el paquete 'http' para evadir bloqueos de "Content-Disposition" 
// de Azure y renderiza el documento desde la memoria.
// ============================================================

// ignore: avoid_web_libraries_in_flutter
import 'dart:html' as html;
import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:syncfusion_flutter_pdfviewer/pdfviewer.dart';
import 'package:http/http.dart' as http;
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
  String? _blobUrl;
  late Future<Uint8List> _pdfFuture;

  @override
  void initState() {
    super.initState();
    if (widget.bytes != null) {
      _pdfFuture = Future.value(Uint8List.fromList(widget.bytes!));
      _generarBlobParaDescarga(widget.bytes!);
    } else {
      _pdfFuture = _fetchPdfFromAzure(widget.url!);
    }
  }

  /// Descarga el archivo manualmente para forzar su lectura en memoria
  /// y evitar que el navegador inicie una descarga forzada automática.
  Future<Uint8List> _fetchPdfFromAzure(String url) async {
    try {
      final response = await http.get(Uri.parse(url));
      
      if (response.statusCode == 200) {
        // Generamos un blob temporal por si el usuario decide "Abrir en nueva pestaña"
        _generarBlobParaDescarga(response.bodyBytes);
        return response.bodyBytes;
      } else {
        throw Exception('El servidor respondió con código: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception(
          'Bloqueo de CORS detectado o error de red. \nAsegúrate de que tu Azure Storage tenga habilitado CORS para peticiones GET desde este dominio.\n\nDetalles técnicos: $e');
    }
  }

  void _generarBlobParaDescarga(List<int> bytes) {
    final blob = html.Blob([bytes], 'application/pdf');
    _blobUrl = html.Url.createObjectUrl(blob);
  }

  @override
  void dispose() {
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
                Tooltip(
                  message: 'Abrir en nueva pestaña',
                  child: IconButton(
                    icon: const Icon(Icons.open_in_new, size: 20),
                    color: AppColors.primary,
                    onPressed: _abrirEnNuevaPestana,
                  ),
                ),
                IconButton(
                  icon: const Icon(Icons.close, size: 20),
                  color: Colors.grey[600],
                  onPressed: () => Navigator.pop(context),
                ),
              ]),
            ),

            // ── FutureBuilder: Descarga y Visor PDF ─────────────────
            Expanded(
              child: ClipRRect(
                borderRadius:
                    const BorderRadius.vertical(bottom: Radius.circular(12)),
                child: FutureBuilder<Uint8List>(
                  future: _pdfFuture,
                  builder: (context, snapshot) {
                    if (snapshot.connectionState == ConnectionState.waiting) {
                      return const Center(
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            CircularProgressIndicator(),
                            SizedBox(height: 16),
                            Text('Obteniendo documento de Azure...'),
                          ],
                        ),
                      );
                    } else if (snapshot.hasError) {
                      return _buildErrorView(snapshot.error.toString());
                    } else if (snapshot.hasData) {
                      return SfPdfViewer.memory(
                        snapshot.data!,
                        canShowScrollHead: false,
                        canShowScrollStatus: false,
                        onDocumentLoadFailed: (details) {
                          // Schedule a setState after the current frame to show the error
                          WidgetsBinding.instance.addPostFrameCallback((_) {
                            if (mounted) {
                              setState(() {
                                _pdfFuture = Future.error(
                                  'El visor no pudo cargar el documento.\n'
                                  'Error: ${details.error}\n'
                                  'Descripción: ${details.description}',
                                );
                              });
                            }
                          });
                        },
                      );
                    }
                    return const SizedBox.shrink();
                  },
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildErrorView(String errorText) {
    return Container(
      color: Colors.grey.shade50,
      width: double.infinity,
      padding: const EdgeInsets.all(32),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.warning_amber_rounded, size: 48, color: Colors.red.shade300),
          const SizedBox(height: 16),
          const Text(
            'No se pudo cargar el documento',
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 12),
          Text(
            errorText.replaceAll('Exception: ', ''),
            textAlign: TextAlign.center,
            style: TextStyle(color: Colors.grey.shade700, fontSize: 13, height: 1.5),
          ),
          const SizedBox(height: 24),
          ElevatedButton.icon(
            onPressed: _abrirEnNuevaPestana,
            icon: const Icon(Icons.open_in_new),
            label: const Text('Intentar abrir en el navegador'),
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.primary,
              foregroundColor: Colors.white,
            ),
          )
        ],
      ),
    );
  }
}

/// Botón estandarizado para abrir el visor de PDF.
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