// ============================================================
// registrar_area_dialog.dart  —  Sprint 4d
// NUEVO: campo "Responsable" que busca trabajadores activos
// mediante GET /api/v1/trabajadores/buscar?nombre=…
// El responsableId se envía en el body según AreaRequestDTO.
// ============================================================

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../providers/areas_provider.dart';
import '../../../providers/trabajador_provider.dart';
import '../../../../data/models/trabajador_model.dart';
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

  TrabajadorModel? _responsableSel;
  Key _autocompleteKey = UniqueKey();
  bool _isSaving = false;

  @override
  void initState() {
    super.initState();
    // Precarga la lista de trabajadores para el Autocomplete
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<TrabajadorProvider>().cargarTrabajadores();
    });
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
    final ok = await provider.crearArea(
      nombre: _nombreCtrl.text.trim(),
      codigo: _codigoCtrl.text.trim(),
      ubicacion: _ubicacionCtrl.text.trim(),
      descripcion: _descripcionCtrl.text.trim().isEmpty
          ? null
          : _descripcionCtrl.text.trim(),
      responsableId: _responsableSel?.trabajadorId,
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
        constraints: const BoxConstraints(maxWidth: 520),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // ── Header ───────────────────────────────────────────
            Container(
              padding: const EdgeInsets.fromLTRB(24, 20, 16, 16),
              decoration: BoxDecoration(
                border: Border(bottom: BorderSide(color: Colors.grey.shade200)),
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
                        validator: (v) =>
                            (v == null || v.trim().isEmpty)
                                ? 'El nombre es requerido'
                                : null,
                        textCapitalization: TextCapitalization.words,
                      ),
                      const SizedBox(height: 14),

                      Row(
                        children: [
                          // Código (opcional)
                          Expanded(
                            child: TextFormField(
                              controller: _codigoCtrl,
                              decoration: const InputDecoration(
                                labelText: 'Código *',
                                hintText: 'Ej: PROD-01',
                                border: OutlineInputBorder(),
                                prefixIcon: Icon(Icons.tag),
                              ),
                              textCapitalization:
                                  TextCapitalization.characters,
                              validator: (v) =>
                                  (v == null || v.trim().isEmpty)
                                      ? 'Requerido'
                                      : null,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 14),

                      // Ubicación
                      TextFormField(
                        controller: _ubicacionCtrl,
                        decoration: const InputDecoration(
                          labelText: 'Ubicación *',
                          hintText: 'Ej: Planta Baja, Edificio A',
                          border: OutlineInputBorder(),
                          prefixIcon: Icon(Icons.location_on_outlined),
                        ),
                        validator: (v) =>
                            (v == null || v.trim().isEmpty)
                                ? 'La ubicación es requerida'
                                : null,
                      ),
                      const SizedBox(height: 14),

                      // ── Responsable (Autocomplete de trabajadores) ──
                      _SeccionLabel(
                        icon: Icons.person_outline,
                        label: 'Responsable del área',
                        sublabel: '(opcional)',
                      ),
                      const SizedBox(height: 8),
                      Consumer<TrabajadorProvider>(
                        builder: (_, tp, __) {
                          final todos = tp.trabajadores
                              .where((t) => t.activo)
                              .toList();
                          return Autocomplete<TrabajadorModel>(
                            key: _autocompleteKey,
                            displayStringForOption: (t) =>
                                '${t.nombreCompleto} — ${t.areaNombre ?? ""}',
                            optionsBuilder: (v) {
                              if (v.text.isEmpty) return todos;
                              final q = v.text.toLowerCase();
                              return todos.where((t) =>
                                  t.nombreCompleto
                                      .toLowerCase()
                                      .contains(q) ||
                                  t.dni.contains(q));
                            },
                            onSelected: (t) =>
                                setState(() => _responsableSel = t),
                            fieldViewBuilder:
                                (_, ctrl, focus, _onSubmit) =>
                                    TextFormField(
                              controller: ctrl,
                              focusNode: focus,
                              decoration: InputDecoration(
                                labelText: 'Buscar trabajador…',
                                border: const OutlineInputBorder(),
                                prefixIcon:
                                    const Icon(Icons.search),
                                suffixIcon: _responsableSel != null
                                    ? const Icon(
                                        Icons.check_circle,
                                        color: Colors.green)
                                    : null,
                              ),
                              onChanged: (v) {
                                if (_responsableSel != null &&
                                    v !=
                                        '${_responsableSel!.nombreCompleto} — ${_responsableSel!.areaNombre ?? ""}') {
                                  setState(
                                      () => _responsableSel = null);
                                }
                              },
                            ),
                          );
                        },
                      ),
                      if (_responsableSel != null) ...[
                        const SizedBox(height: 6),
                        Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 10, vertical: 6),
                          decoration: BoxDecoration(
                            color: Colors.green.withOpacity(0.08),
                            borderRadius: BorderRadius.circular(6),
                            border: Border.all(
                                color: Colors.green.withOpacity(0.4)),
                          ),
                          child: Row(
                            children: [
                              const Icon(Icons.person_pin,
                                  size: 16, color: Colors.green),
                              const SizedBox(width: 8),
                              Expanded(
                                child: Text(
                                  'ID ${_responsableSel!.trabajadorId} · ${_responsableSel!.nombreCompleto}',
                                  style: const TextStyle(
                                      fontSize: 12,
                                      color: Colors.green),
                                ),
                              ),
                              InkWell(
                                onTap: () {
                                  setState(() {
                                    _responsableSel = null;
                                    _autocompleteKey = UniqueKey();
                                  });
                                },
                                child: const Icon(Icons.close,
                                    size: 14, color: Colors.green),
                              ),
                            ],
                          ),
                        ),
                      ],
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
                    ],
                  ),
                ),
              ),
            ),

            // ── Acciones ─────────────────────────────────────────
            Container(
              padding:
                  const EdgeInsets.fromLTRB(24, 12, 24, 16),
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
                                strokeWidth: 2,
                                color: Colors.white),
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

class _SeccionLabel extends StatelessWidget {
  final IconData icon;
  final String label;
  final String? sublabel;
  const _SeccionLabel(
      {required this.icon, required this.label, this.sublabel});

  @override
  Widget build(BuildContext context) {
    return Row(children: [
      Icon(icon, size: 16, color: Colors.grey[600]),
      const SizedBox(width: 6),
      Text(label,
          style: const TextStyle(
              fontWeight: FontWeight.w600, fontSize: 13)),
      if (sublabel != null) ...[
        const SizedBox(width: 5),
        Text(sublabel!,
            style:
                TextStyle(fontSize: 11, color: Colors.grey[500])),
      ],
    ]);
  }
}