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

class RegistrarAreaDialog extends StatefulWidget {
  const RegistrarAreaDialog({super.key});

  @override
  State<RegistrarAreaDialog> createState() => _RegistrarAreaDialogState();
}

class _RegistrarAreaDialogState extends State<RegistrarAreaDialog> {
  final _formKey = GlobalKey<FormState>();

  final _nombreCtrl = TextEditingController();
  final _codigoCtrl = TextEditingController();
  final _ubicacionCtrl = TextEditingController();
  final _descripcionCtrl = TextEditingController();

  bool _isSaving = false;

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
    final ok = await provider.crearArea(
      nombre: _nombreCtrl.text.trim(),
      codigo: _codigoCtrl.text.trim(),
      ubicacion: _ubicacionCtrl.text.trim(),
      descripcion: _descripcionCtrl.text.trim().isEmpty
          ? null
          : _descripcionCtrl.text.trim(),
      // Sin responsableId — se asigna desde el detalle del área
    );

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
                    child: Text('Nueva Área de Trabajo',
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

                      // Nota informativa
                      const SizedBox(height: 16),
                      Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: AppColors.info.withOpacity(0.06),
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(
                              color: AppColors.info.withOpacity(0.3)),
                        ),
                        child: const Row(
                          children: [
                            Icon(Icons.info_outline,
                                size: 16, color: AppColors.info),
                            SizedBox(width: 8),
                            Expanded(
                              child: Text(
                                'Puedes asignar un responsable desde el detalle del área una vez creada.',
                                style: TextStyle(
                                    fontSize: 12, color: AppColors.info),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),

            // ── Acciones ─────────────────────────────────────────
            Container(
              padding: const EdgeInsets.fromLTRB(24, 12, 24, 16),
              decoration: BoxDecoration(
                border:
                    Border(top: BorderSide(color: Colors.grey.shade200)),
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
                    label: Text(_isSaving ? 'Guardando…' : 'Crear Área'),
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