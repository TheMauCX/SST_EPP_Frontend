import 'package:flutter/material.dart';
import 'package:file_picker/file_picker.dart';

class ArchivoTile extends StatelessWidget {
  final String label;
  final bool requerido;
  final PlatformFile? archivo;
  final String hint;
  final VoidCallback onTap;
  final VoidCallback onQuitar;

  const ArchivoTile({
    super.key,
    required this.label,
    required this.requerido,
    required this.archivo,
    required this.hint,
    required this.onTap,
    required this.onQuitar,
  });

  @override
  Widget build(BuildContext context) {
    final subido = archivo != null;
    final borderColor = requerido && !subido
        ? Colors.red.shade300
        : subido
            ? Colors.green.shade400
            : Colors.grey.shade300;
    final bgColor = subido
        ? Colors.green.withOpacity(0.05)
        : requerido
            ? Colors.red.withOpacity(0.03)
            : Colors.grey[50]!;

    return InkWell(
      onTap: subido ? null : onTap,
      borderRadius: BorderRadius.circular(8),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
        decoration: BoxDecoration(
          color: bgColor,
          border: Border.all(color: borderColor, width: 1.5),
          borderRadius: BorderRadius.circular(8),
        ),
        child: Row(children: [
          Icon(
            subido ? Icons.check_circle : Icons.upload_file,
            color: subido
                ? Colors.green
                : (requerido ? Colors.red : Colors.grey),
            size: 22,
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(children: [
                  Text(label,
                      style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          color:
                              subido ? Colors.green[700] : Colors.black87)),
                  if (requerido) ...[
                    const SizedBox(width: 3),
                    const Text('*',
                        style: TextStyle(
                            color: Colors.red, fontWeight: FontWeight.bold)),
                  ],
                ]),
                Text(
                  subido ? archivo!.name : hint,
                  style: TextStyle(
                      fontSize: 11,
                      color: subido ? Colors.green[600] : Colors.grey[500]),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
          if (subido)
            IconButton(
              icon: const Icon(Icons.close, size: 16),
              onPressed: onQuitar,
              padding: EdgeInsets.zero,
              constraints: const BoxConstraints(),
              color: Colors.grey,
            )
          else
            TextButton(
              onPressed: onTap,
              style: TextButton.styleFrom(
                  padding: const EdgeInsets.symmetric(horizontal: 8),
                  minimumSize: Size.zero,
                  tapTargetSize: MaterialTapTargetSize.shrinkWrap),
              child: const Text('Subir', style: TextStyle(fontSize: 12)),
            ),
        ]),
      ),
    );
  }
}
