import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:file_picker/file_picker.dart';
import 'package:desktop_drop/desktop_drop.dart';
import 'package:pasteboard/pasteboard.dart';

class ImagePickerField extends StatefulWidget {
  final PlatformFile? sel;
  final String? url;
  final VoidCallback onTap;
  final ValueChanged<PlatformFile> onImagePastedOrDropped;

  const ImagePickerField({
    super.key,
    required this.sel,
    required this.url,
    required this.onTap,
    required this.onImagePastedOrDropped,
  });

  @override
  State<ImagePickerField> createState() => _ImagePickerFieldState();
}

class _ImagePickerFieldState extends State<ImagePickerField> {
  bool _isDragging = false;
  final FocusNode _focusNode = FocusNode();

  @override
  void dispose() {
    _focusNode.dispose();
    super.dispose();
  }

  Future<void> _pegarDesdePortapapeles() async {
    try {
      final bytes = await Pasteboard.image;
      if (bytes != null) {
        final platformFile = PlatformFile(
          name: 'imagen_pegada_${DateTime.now().millisecondsSinceEpoch}.png',
          size: bytes.length,
          bytes: bytes,
        );
        widget.onImagePastedOrDropped(platformFile);
      }
    } catch (e) {
      debugPrint('Error al leer el portapapeles: $e');
    }
  }

  @override
  Widget build(BuildContext context) {
    Widget content;
    if (widget.sel != null) {
      content = ClipRRect(
          borderRadius: BorderRadius.circular(11),
          child: Image.memory(widget.sel!.bytes!, fit: BoxFit.cover));
    } else if (widget.url != null && widget.url!.isNotEmpty) {
      content = ClipRRect(
          borderRadius: BorderRadius.circular(11),
          child: Image.network(widget.url!, fit: BoxFit.cover,
              errorBuilder: (_, __, ___) => const _ImgPlaceholder()));
    } else {
      content = const _ImgPlaceholder();
    }

    return DropTarget(
      // Efectos visuales cuando se arrastra algo encima
      onDragEntered: (detail) => setState(() => _isDragging = true),
      onDragExited: (detail) => setState(() => _isDragging = false),
      // Evento cuando se suelta el archivo
      onDragDone: (detail) async {
        setState(() => _isDragging = false);
        if (detail.files.isNotEmpty) {
          final file = detail.files.first;
          final bytes = await file.readAsBytes();
          final platformFile = PlatformFile(
            name: file.name,
            size: bytes.length,
            bytes: bytes,
          );
          widget.onImagePastedOrDropped(platformFile);
        }
      },
      child: Focus(
        focusNode: _focusNode,
        autofocus: true, // Automáticamente pide foco para detectar el teclado
        onKeyEvent: (node, event) {
          // Detectar "Ctrl + V" o "Cmd + V"
          if (event is KeyDownEvent &&
              event.logicalKey == LogicalKeyboardKey.keyV &&
              (HardwareKeyboard.instance.isControlPressed ||
                  HardwareKeyboard.instance.isMetaPressed)) {
            _pegarDesdePortapapeles();
            return KeyEventResult.handled;
          }
          return KeyEventResult.ignored;
        },
        child: MouseRegion(
          cursor: SystemMouseCursors.click,
          child: GestureDetector(
            onTap: () {
              // Asegurar que recuperamos el foco al hacer click en caso
              // de que el usuario haya hecho click en un campo de texto antes.
              _focusNode.requestFocus();
              widget.onTap();
            },
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              width: 125, // Un poco más ancho para que quepa el nuevo texto
              height: 125,
              decoration: BoxDecoration(
                  color: _isDragging
                      ? Colors.blue.withOpacity(0.1)
                      : Colors.grey[100],
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                      color: _isDragging ? Colors.blue : Colors.grey.shade300,
                      width: _isDragging ? 2.5 : 1.5)),
              child: content,
            ),
          ),
        ),
      ),
    );
  }
}

class _ImgPlaceholder extends StatelessWidget {
  const _ImgPlaceholder();
  @override
  Widget build(BuildContext context) => const Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.add_a_photo, color: Colors.grey, size: 28),
          SizedBox(height: 6),
          Text(
            'Clic, suelta o\npega (Ctrl+V)',
            textAlign: TextAlign.center,
            style: TextStyle(color: Colors.grey, fontSize: 10),
          ),
        ],
      );
}
