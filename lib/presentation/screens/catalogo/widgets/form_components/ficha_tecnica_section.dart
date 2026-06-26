import 'package:flutter/material.dart';
import 'package:file_picker/file_picker.dart';

class FichaTecnicaSection extends StatelessWidget {
  final PlatformFile? pdfSeleccionado;
  final String? fichaExistente;
  final bool isEdit;
  final VoidCallback onSeleccionar;
  final VoidCallback onQuitar;

  const FichaTecnicaSection({
    super.key,
    required this.pdfSeleccionado,
    required this.fichaExistente,
    required this.isEdit,
    required this.onSeleccionar,
    required this.onQuitar,
  });

  @override
  Widget build(BuildContext context) {
    final tienePdfNuevo = pdfSeleccionado != null;
    final tienePdfExistente =
        fichaExistente != null && fichaExistente!.isNotEmpty;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(children: [
          const Icon(Icons.picture_as_pdf, size: 16, color: Colors.blueGrey),
          const SizedBox(width: 6),
          const Text('Ficha técnica PDF',
              style: TextStyle(fontWeight: FontWeight.w600, fontSize: 13)),
          const SizedBox(width: 6),
          Text('(solo .pdf · máx. 5 MB)',
              style: TextStyle(fontSize: 11, color: Colors.grey[500])),
        ]),
        const SizedBox(height: 8),
        if (tienePdfNuevo)
          _PdfTile(
            label: pdfSeleccionado!.name,
            esNuevo: true,
            onAccion: onQuitar,
            labelAccion: 'Quitar',
          )
        else if (tienePdfExistente)
          _PdfTile(
            label: 'Ficha cargada — toca para reemplazar',
            esNuevo: false,
            onAccion: onSeleccionar,
            labelAccion: 'Reemplazar',
          )
        else
          InkWell(
            onTap: onSeleccionar,
            borderRadius: BorderRadius.circular(8),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
              decoration: BoxDecoration(
                color: Colors.grey[50],
                border: Border.all(color: Colors.grey.shade300),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Row(children: [
                Icon(Icons.upload_file, color: Colors.grey[400], size: 20),
                const SizedBox(width: 10),
                Text('Seleccionar archivo PDF…',
                    style: TextStyle(fontSize: 13, color: Colors.grey[500])),
              ]),
            ),
          ),
      ],
    );
  }
}

class _PdfTile extends StatelessWidget {
  final String label;
  final bool esNuevo;
  final VoidCallback onAccion;
  final String labelAccion;

  const _PdfTile({
    required this.label,
    required this.esNuevo,
    required this.onAccion,
    required this.labelAccion,
  });

  @override
  Widget build(BuildContext context) {
    final color = esNuevo ? Colors.green : Colors.blue;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: color.withOpacity(0.05),
        border: Border.all(color: color.withOpacity(0.4)),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(children: [
        Icon(esNuevo ? Icons.check_circle_outline : Icons.picture_as_pdf,
            color: color, size: 18),
        const SizedBox(width: 8),
        Expanded(
          child: Text(label,
              style: TextStyle(fontSize: 12, color: color),
              overflow: TextOverflow.ellipsis),
        ),
        TextButton(
          onPressed: onAccion,
          style: TextButton.styleFrom(
              padding: const EdgeInsets.symmetric(horizontal: 8),
              foregroundColor: esNuevo ? Colors.red : color),
          child: Text(labelAccion, style: const TextStyle(fontSize: 12)),
        ),
      ]),
    );
  }
}
