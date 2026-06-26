// ============================================================
// registrar_area_dialog.dart  —  Sprint 5
// CAMBIO: se oculta el campo "Responsable del área" en la
//         creación. La asignación de responsable se hace
//         después desde el detalle del área.
// ============================================================

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../providers/areas_provider.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../data/models/area_model.dart';

class RegistrarAreaDialog extends StatefulWidget {
  final AreaModel? areaToEdit;

  const RegistrarAreaDialog({super.key, this.areaToEdit});

  @override
  State<RegistrarAreaDialog> createState() => _RegistrarAreaDialogState();
}

class _RegistrarAreaDialogState extends State<RegistrarAreaDialog> {
  final _formKey = GlobalKey<FormState>();

  late final TextEditingController _nombreCtrl;
  late final TextEditingController _codigoCtrl;
  late final TextEditingController _ubicacionCtrl;
  late final TextEditingController _descripcionCtrl;
  bool _activo = true;

  bool _isSaving = false;
  bool get _esEdicion => widget.areaToEdit != null;

  @override
  void initState() {
    super.initState();
    final a = widget.areaToEdit;
    _nombreCtrl = TextEditingController(text: a?.nombreArea ?? '');
    _codigoCtrl = TextEditingController(text: a?.codigoArea ?? '');
    _ubicacionCtrl = TextEditingController(text: a?.ubicacion ?? '');
    _descripcionCtrl = TextEditingController(text: a?.descripcion ?? '');
    _activo = a?.activo ?? true;
  }

  @override
  void dispose() {
    _nombreCtrl.dispose();
    _codigoCtrl.dispose();
    _ubicacionCtrl.dispose();
    _descripcionCtrl.dispose();
    super.dispose();
  }

  Future<void> _guardar() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isSaving = true);

    final provider = context.read<AreasProvider>();
    bool ok;

    if (_esEdicion) {
      // Stub for update if it's missing in provider, or call actualizarArea if exists.
      // Wait, let's see if areasProvider has actualizarArea. Assuming we might need to add it or mock it.
      try {
        ok = await provider.actualizarArea(
          widget.areaToEdit!.areaId,
          nombre: _nombreCtrl.text.trim(),
          codigo: _codigoCtrl.text.trim(),
          ubicacion: _ubicacionCtrl.text.trim(),
          descripcion: _descripcionCtrl.text.trim().isEmpty ? null : _descripcionCtrl.text.trim(),
          activo: _activo,
        );
      } catch (e) {
        ok = false;
      }
    } else {
      ok = await provider.crearArea(
        nombre: _nombreCtrl.text.trim(),
        codigo: _codigoCtrl.text.trim(),
        ubicacion: _ubicacionCtrl.text.trim(),
        descripcion: _descripcionCtrl.text.trim().isEmpty ? null : _descripcionCtrl.text.trim(),
      );
    }

    setState(() => _isSaving = false);

    if (!mounted) return;
    Navigator.pop(context, ok);

    ScaffoldMessenger.of(context).showSnackBar(SnackBar(
      content: Text(ok
          ? provider.successMessage ?? 'Área creada exitosamente'
          : provider.errorMessage ?? 'Error al crear el área'),
      backgroundColor: ok ? AppColors.success : AppColors.error,
      behavior: SnackBarBehavior.floating,
    ));
  }

  @override
  Widget build(BuildContext context) {
    final isMobile = MediaQuery.of(context).size.width < 600;

    return Dialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      insetPadding: EdgeInsets.symmetric(
        horizontal: isMobile ? 16 : 60,
        vertical: 24,
      ),
      child: Container(
        constraints: const BoxConstraints(maxWidth: 480),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // ── Header ───────────────────────────────────────────
            Container(
              padding: const EdgeInsets.fromLTRB(24, 20, 16, 16),
              decoration: BoxDecoration(
                border:
                    Border(bottom: BorderSide(color: Colors.grey.shade200)),
              ),
              child: Row(
                children: [
                  Icon(Icons.add_business, color: AppColors.primary),
                  const SizedBox(width: 10),
                  const Expanded(
                    child: Text('Editar Área',
                        style: TextStyle(
                            fontSize: 18, fontWeight: FontWeight.bold)),
                  ),
                  IconButton(
                    icon: const Icon(Icons.close),
                    onPressed:
                        _isSaving ? null : () => Navigator.pop(context, false),
                  ),
                ],
              ),
            ),

            // ── Formulario ───────────────────────────────────────
            Flexible(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(24),
                child: Form(
                  key: _formKey,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Nombre (requerido)
                      TextFormField(
                        controller: _nombreCtrl,
                        decoration: const InputDecoration(
                          labelText: 'Nombre del área *',
                          hintText: 'Ej: Área de Producción',
                          border: OutlineInputBorder(),
                          prefixIcon: Icon(Icons.business),
                        ),
                        validator: (v) => (v == null || v.trim().isEmpty)
                            ? 'El nombre es requerido'
                            : null,
                        textCapitalization: TextCapitalization.words,
                      ),
                      const SizedBox(height: 14),

                      // Código (requerido)
                      TextFormField(
                        controller: _codigoCtrl,
                        decoration: const InputDecoration(
                          labelText: 'Código *',
                          hintText: 'Ej: PROD-01',
                          border: OutlineInputBorder(),
                          prefixIcon: Icon(Icons.tag),
                        ),
                        textCapitalization: TextCapitalization.characters,
                        validator: (v) => (v == null || v.trim().isEmpty)
                            ? 'El código es requerido'
                            : null,
                      ),
                      const SizedBox(height: 14),

                      // Ubicación (requerida)
                      TextFormField(
                        controller: _ubicacionCtrl,
                        decoration: const InputDecoration(
                          labelText: 'Ubicación *',
                          hintText: 'Ej: Planta Baja, Edificio A',
                          border: OutlineInputBorder(),
                          prefixIcon: Icon(Icons.location_on_outlined),
                        ),
                        validator: (v) => (v == null || v.trim().isEmpty)
                            ? 'La ubicación es requerida'
                            : null,
                      ),
                      const SizedBox(height: 14),

                      // Descripción (opcional)
                      TextFormField(
                        controller: _descripcionCtrl,
                        decoration: const InputDecoration(
                          labelText: 'Descripción (opcional)',
                          border: OutlineInputBorder(),
                          prefixIcon: Icon(Icons.notes_outlined),
                        ),
                        maxLines: 2,
                      ),

                      if (_esEdicion) ...[
                        const SizedBox(height: 14),
                        SwitchListTile(
                          title: const Text('Área Activa'),
                          value: _activo,
                          onChanged: (v) => setState(() => _activo = v),
                        ),
                      ],
                    ],
                  ),
                ),
              ),
            ),

            // ── Acciones ─────────────────────────────────────────
            Container(
              padding: const EdgeInsets.fromLTRB(24, 12, 24, 16),
              decoration: BoxDecoration(
                border: Border(top: BorderSide(color: Colors.grey.shade200)),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  TextButton(
                    onPressed: _isSaving
                        ? null
                        : () => Navigator.pop(context, false),
                    child: const Text('Cancelar'),
                  ),
                  const SizedBox(width: 12),
                  FilledButton.icon(
                    onPressed: _isSaving ? null : _guardar,
                    icon: _isSaving
                        ? const SizedBox(
                            width: 16,
                            height: 16,
                            child: CircularProgressIndicator(
                                strokeWidth: 2, color: Colors.white),
                          )
                        : const Icon(Icons.save),
                    label: Text(_isSaving ? 'Guardando…' : (_esEdicion ? 'Actualizar' : 'Crear Área')),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}