// ============================================================
// catalogo_form_dialog.dart  —  Sprint 4e (backend-sync)
//
// NUEVO: campos cantidadMinima y cantidadMaxima en el formulario.
// Sprint 4b los movió de inventario → catálogo en el backend.
// Se muestran en una sección "Umbrales de stock" junto a color y tallas.
// ============================================================

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:file_picker/file_picker.dart';
import '../../../../data/models/catalogo_epp_model.dart';
import '../../../../data/models/talla_model.dart';
import '../../../providers/catalogo_provider.dart';
import '../../../providers/talla_provider.dart';
import '../../../widgets/custom_text_field.dart';

class CatalogoFormDialog extends StatefulWidget {
  final CatalogoEpp? eppToEdit;

  const CatalogoFormDialog({super.key, this.eppToEdit});

  @override
  State<CatalogoFormDialog> createState() => _CatalogoFormDialogState();
}

class _CatalogoFormDialogState extends State<CatalogoFormDialog> {
  final _formKey = GlobalKey<FormState>();

  // Controladores de texto
  late TextEditingController _nombreCtrl;
  late TextEditingController _caracteristicasCtrl;
  late TextEditingController _fabricanteCtrl;
  late TextEditingController _normasCtrl;
  late TextEditingController _usoFabCtrl;
  late TextEditingController _usoOpCtrl;
  late TextEditingController _mantCtrl;
  late TextEditingController _almCtrl;
  late TextEditingController _cambioCtrl;
  late TextEditingController _colorCtrl;

  // ── NUEVO: umbrales de stock ─────────────────────────────
  late TextEditingController _cantMinCtrl;
  late TextEditingController _cantMaxCtrl;

  // Estado del formulario
  String _tipoUso = 'DURADERO';
  bool _activo = true;
  bool _isSaving = false;

  // Tallas seleccionadas (IDs de la BD)
  final Set<int> _tallasSeleccionadas = {};

  // Archivos
  PlatformFile? _imagenSeleccionada;
  PlatformFile? _pdfSeleccionado;

  @override
  void initState() {
    super.initState();
    final e = widget.eppToEdit;

    _nombreCtrl = TextEditingController(text: e?.nombreEpp ?? '');
    _caracteristicasCtrl =
        TextEditingController(text: e?.caracteristicas ?? '');
    _fabricanteCtrl = TextEditingController(text: e?.fabricante ?? '');
    _normasCtrl = TextEditingController(text: e?.aprobacionesNormas ?? '');
    _usoFabCtrl =
        TextEditingController(text: e?.tiempoUsoFabricante ?? '');
    _usoOpCtrl =
        TextEditingController(text: e?.tiempoUsoOperacion ?? '');
    _mantCtrl = TextEditingController(
        text: e?.condicionesMantenimiento ?? '');
    _almCtrl = TextEditingController(
        text: e?.condicionesAlmacenamiento ?? '');
    _cambioCtrl = TextEditingController(
        text: e?.condicionesCambioPrematuro ?? '');
    _colorCtrl = TextEditingController(text: e?.color ?? '');

    // Umbrales de stock — leer del EPP si existe
    _cantMinCtrl = TextEditingController(
        text: e?.cantidadMinima != null ? '${e!.cantidadMinima}' : '');
    _cantMaxCtrl = TextEditingController(
        text: e?.cantidadMaxima != null ? '${e!.cantidadMaxima}' : '');

    _tipoUso = e?.tipoUso ?? 'DURADERO';
    _activo = e?.activo ?? true;

    // Pre-seleccionar tallas existentes del EPP
    if (e != null) {
      _tallasSeleccionadas
          .addAll(e.tallasDisponibles.map((t) => t.tallaId));
    }

    // Cargar tallas desde la BD
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<TallaProvider>().cargarTallas();
    });
  }

  @override
  void dispose() {
    for (final c in [
      _nombreCtrl,
      _caracteristicasCtrl,
      _fabricanteCtrl,
      _normasCtrl,
      _usoFabCtrl,
      _usoOpCtrl,
      _mantCtrl,
      _almCtrl,
      _cambioCtrl,
      _colorCtrl,
      _cantMinCtrl,
      _cantMaxCtrl,
    ]) {
      c.dispose();
    }
    super.dispose();
  }

  // ── Selección de archivos ─────────────────────────────────

  Future<void> _seleccionarImagen() async {
    final r =
        await FilePicker.pickFiles(type: FileType.image, withData: true);
    if (r != null) setState(() => _imagenSeleccionada = r.files.first);
  }

  Future<void> _seleccionarPdf() async {
    final r = await FilePicker.pickFiles(
      type: FileType.custom,
      allowedExtensions: ['pdf'],
      withData: true,
    );
    if (r == null) return;
    final f = r.files.first;
    if (f.size > 5 * 1024 * 1024) {
      _snack('El PDF no puede superar 5 MB', error: true);
      return;
    }
    setState(() => _pdfSeleccionado = f);
  }

  void _snack(String msg, {bool error = false}) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(
      content: Text(msg),
      backgroundColor: error ? Colors.red : Colors.green,
      behavior: SnackBarBehavior.floating,
    ));
  }

  // ── Submit ────────────────────────────────────────────────

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;

    // Validación cruzada min/max
    final minVal = int.tryParse(_cantMinCtrl.text.trim());
    final maxVal = int.tryParse(_cantMaxCtrl.text.trim());
    if (minVal != null && maxVal != null && maxVal < minVal) {
      _snack('La cantidad máxima debe ser mayor o igual a la mínima',
          error: true);
      return;
    }

    setState(() => _isSaving = true);

    // Solo incluir tallaIds cuando el tipo es DURADERO
    final tallaIds =
        _tipoUso == 'DURADERO' ? _tallasSeleccionadas : <int>{};

    final tallas = tallaIds.map((id) {
      final tallaProvider = context.read<TallaProvider>();
      final t = tallaProvider.tallas.firstWhere(
          (t) => t.tallaId == id,
          orElse: () => TallaModel(tallaId: id, nombre: '$id'));
      return CatalogoTalla(tallaId: t.tallaId, nombre: t.nombre);
    }).toList();

    final eppData = CatalogoEpp(
      eppId: widget.eppToEdit?.eppId,
      nombreEpp: _nombreCtrl.text.trim(),
      caracteristicas: _caracteristicasCtrl.text.trim(),
      fabricante: _fabricanteCtrl.text.trim(),
      aprobacionesNormas: _normasCtrl.text.trim(),
      tiempoUsoFabricante: _usoFabCtrl.text.trim(),
      tiempoUsoOperacion: _usoOpCtrl.text.trim(),
      condicionesMantenimiento: _mantCtrl.text.trim(),
      condicionesAlmacenamiento: _almCtrl.text.trim(),
      condicionesCambioPrematuro: _cambioCtrl.text.trim(),
      tipoUso: _tipoUso,
      activo: _activo,
      fotoReferencia: widget.eppToEdit?.fotoReferencia,
      color: _colorCtrl.text.trim().isEmpty ? null : _colorCtrl.text.trim(),
      tallasDisponibles: tallas,
      cantidadMinima: minVal,
      cantidadMaxima: maxVal,
    );

    final provider = context.read<CatalogoProvider>();
    final isNew = widget.eppToEdit == null;
    bool ok;
    int? eppIdResultante;

    if (isNew) {
      ok = await provider.crearEpp(eppData,
          imageBytes: _imagenSeleccionada?.bytes,
          imageName: _imagenSeleccionada?.name);
      if (ok && provider.catalogoEpps.isNotEmpty) {
        eppIdResultante = provider.catalogoEpps.last.eppId;
      }
    } else {
      ok = await provider.actualizarEpp(eppData.eppId!, eppData,
          imageBytes: _imagenSeleccionada?.bytes,
          imageName: _imagenSeleccionada?.name);
      eppIdResultante = eppData.eppId;
    }

    // Si hay PDF seleccionado y la operación fue exitosa, subirlo ahora
    if (ok && _pdfSeleccionado != null && eppIdResultante != null) {
      final pdfOk = await provider.subirFichaTecnica(
        eppIdResultante,
        _pdfSeleccionado!.bytes!,
        _pdfSeleccionado!.name,
      );
      if (!pdfOk && mounted) {
        _snack(
          'EPP guardado, pero el PDF no se pudo subir: ${provider.errorMessage}',
          error: true,
        );
      }
    }

    setState(() => _isSaving = false);

    if (ok) {
      _snack(isNew ? 'EPP creado exitosamente' : 'EPP actualizado');
      if (mounted) Navigator.pop(context);
    } else {
      _snack(provider.errorMessage ?? 'Error al guardar', error: true);
    }
  }

  // ── Build ─────────────────────────────────────────────────

  @override
  Widget build(BuildContext context) {
    final isEdit = widget.eppToEdit != null;
    final isMobile = MediaQuery.of(context).size.width < 600;

    return Dialog(
      shape:
          RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      insetPadding: EdgeInsets.symmetric(
        horizontal: isMobile ? 12 : 40,
        vertical: isMobile ? 16 : 40,
      ),
      child: Container(
        constraints: const BoxConstraints(maxWidth: 700),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            _Header(
                isEdit: isEdit,
                onClose: _isSaving
                    ? null
                    : () => Navigator.pop(context)),

            Flexible(
              child: SingleChildScrollView(
                padding: EdgeInsets.all(isMobile ? 16 : 24),
                child: Form(
                  key: _formKey,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Imagen + campos básicos
                      isMobile
                          ? Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Center(
                                  child: _ImagePicker(
                                    sel: _imagenSeleccionada,
                                    url: widget.eppToEdit?.fotoReferencia,
                                    onTap: _seleccionarImagen,
                                  ),
                                ),
                                const SizedBox(height: 16),
                                _camposBasicos(),
                              ],
                            )
                          : Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                _ImagePicker(
                                  sel: _imagenSeleccionada,
                                  url: widget.eppToEdit?.fotoReferencia,
                                  onTap: _seleccionarImagen,
                                ),
                                const SizedBox(width: 20),
                                Expanded(child: _camposBasicos()),
                              ],
                            ),

                      const SizedBox(height: 16),

                      // Color (siempre visible)
                      CustomTextField(
                        controller: _colorCtrl,
                        label: 'Color (opcional)',
                        hint: 'Ej: Naranja fluorescente',
                        prefixIcon:
                            const Icon(Icons.palette_outlined),
                      ),
                      const SizedBox(height: 14),

                      // ── NUEVO: Umbrales de stock ──────────────────
                      _SeccionLabel(
                        icon: Icons.inventory_outlined,
                        label: 'Umbrales de stock',
                        sublabel:
                            '(alertas de stock bajo para este EPP)',
                      ),
                      const SizedBox(height: 8),
                      Row(
                        children: [
                          Expanded(
                            child: TextFormField(
                              controller: _cantMinCtrl,
                              decoration: InputDecoration(
                                labelText: 'Cantidad mínima',
                                hintText: 'Ej: 10',
                                border: const OutlineInputBorder(),
                                prefixIcon: const Icon(
                                    Icons.remove_circle_outline,
                                    color: Colors.orange),
                                helperText:
                                    'Activa la alerta de stock bajo',
                              ),
                              keyboardType: TextInputType.number,
                              validator: (v) {
                                if (v != null && v.isNotEmpty) {
                                  if (int.tryParse(v) == null)
                                    return 'Número inválido';
                                  if (int.parse(v) < 0)
                                    return 'Debe ser ≥ 0';
                                }
                                return null;
                              },
                            ),
                          ),
                          const SizedBox(width: 14),
                          Expanded(
                            child: TextFormField(
                              controller: _cantMaxCtrl,
                              decoration: InputDecoration(
                                labelText: 'Cantidad máxima',
                                hintText: 'Ej: 100',
                                border: const OutlineInputBorder(),
                                prefixIcon: const Icon(
                                    Icons.add_circle_outline,
                                    color: Colors.green),
                                helperText:
                                    'Para calcular % de stock (opcional)',
                              ),
                              keyboardType: TextInputType.number,
                              validator: (v) {
                                if (v != null && v.isNotEmpty) {
                                  if (int.tryParse(v) == null)
                                    return 'Número inválido';
                                  if (int.parse(v) < 0)
                                    return 'Debe ser ≥ 0';
                                }
                                return null;
                              },
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 14),

                      // Tallas — SOLO para DURADERO
                      AnimatedSize(
                        duration: const Duration(milliseconds: 250),
                        curve: Curves.easeInOut,
                        child: _tipoUso == 'DURADERO'
                            ? _TallasSection(
                                tallasSeleccionadas: _tallasSeleccionadas,
                                onToggle: (id, sel) => setState(() => sel
                                    ? _tallasSeleccionadas.add(id)
                                    : _tallasSeleccionadas.remove(id)),
                              )
                            : const SizedBox.shrink(),
                      ),

                      const SizedBox(height: 12),
                      const Divider(),
                      Padding(
                        padding:
                            const EdgeInsets.symmetric(vertical: 6),
                        child: Text(
                          'Ficha técnica',
                          style: TextStyle(
                            fontWeight: FontWeight.w600,
                            fontSize: 13,
                            color: Colors.grey[700],
                          ),
                        ),
                      ),

                      // Campos técnicos
                      ..._camposTecnicos(isMobile),
                      const SizedBox(height: 12),

                      // Ficha técnica PDF
                      _FichaTecnicaSection(
                        pdfSeleccionado: _pdfSeleccionado,
                        fichaExistente:
                            widget.eppToEdit?.fichaTecnicaPath,
                        isEdit: isEdit,
                        onSeleccionar: _seleccionarPdf,
                        onQuitar: () =>
                            setState(() => _pdfSeleccionado = null),
                      ),

                      // Switch activo (solo en edición)
                      if (isEdit) ...[
                        const SizedBox(height: 8),
                        SwitchListTile(
                          contentPadding: EdgeInsets.zero,
                          title: const Text('EPP Activo'),
                          subtitle: Text(_activo
                              ? 'Visible en inventario y entregas'
                              : 'Desactivado — no aparece en listados'),
                          value: _activo,
                          onChanged: (v) =>
                              setState(() => _activo = v),
                        ),
                      ],
                    ],
                  ),
                ),
              ),
            ),

            _Footer(
              isEdit: isEdit,
              isSaving: _isSaving,
              onCancel: () => Navigator.pop(context),
              onSubmit: _submit,
            ),
          ],
        ),
      ),
    );
  }

  // ── Helpers de campos ─────────────────────────────────────

  Widget _camposBasicos() {
    return Column(
      children: [
        CustomTextField(
          controller: _nombreCtrl,
          label: 'Nombre del EPP *',
          validator: (v) =>
              (v == null || v.isEmpty) ? 'Campo requerido' : null,
        ),
        const SizedBox(height: 10),
        DropdownButtonFormField<String>(
          value: _tipoUso,
          decoration: const InputDecoration(
            labelText: 'Tipo de Uso *',
            border: OutlineInputBorder(),
          ),
          items: const [
            DropdownMenuItem(
                value: 'DURADERO', child: Text('DURADERO')),
            DropdownMenuItem(
                value: 'CONSUMIBLE', child: Text('CONSUMIBLE')),
          ],
          onChanged: (v) => setState(() {
            _tipoUso = v!;
            if (_tipoUso == 'CONSUMIBLE') {
              _tallasSeleccionadas.clear();
            }
          }),
        ),
        const SizedBox(height: 10),
        CustomTextField(
          controller: _fabricanteCtrl,
          label: 'Fabricante *',
          validator: (v) =>
              (v == null || v.isEmpty) ? 'Campo requerido' : null,
        ),
        const SizedBox(height: 10),
        CustomTextField(
          controller: _normasCtrl,
          label: 'Normas / Aprobaciones',
        ),
      ],
    );
  }

  List<Widget> _camposTecnicos(bool isMobile) {
    final campos = [
      (_caracteristicasCtrl, 'Características *', true),
      (_usoFabCtrl, 'Vida útil (fabricante) *', true),
      (_usoOpCtrl, 'Vida útil (operación) *', true),
      (_mantCtrl, 'Condiciones de mantenimiento *', true),
      (_almCtrl, 'Condiciones de almacenamiento *', true),
      (_cambioCtrl, 'Condiciones cambio prematuro *', true),
    ];

    if (isMobile) {
      return campos
          .map((c) => Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: CustomTextField(
                  controller: c.$1,
                  label: c.$2,
                  validator: c.$3
                      ? (v) => (v == null || v.isEmpty)
                          ? 'Requerido'
                          : null
                      : null,
                ),
              ))
          .toList();
    }

    final widgets = <Widget>[];
    for (var i = 0; i < campos.length; i += 2) {
      final right = i + 1 < campos.length ? campos[i + 1] : null;
      widgets.add(Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: CustomTextField(
              controller: campos[i].$1,
              label: campos[i].$2,
              validator: campos[i].$3
                  ? (v) =>
                      (v == null || v.isEmpty) ? 'Requerido' : null
                  : null,
            ),
          ),
          if (right != null) ...[
            const SizedBox(width: 12),
            Expanded(
              child: CustomTextField(
                controller: right.$1,
                label: right.$2,
                validator: right.$3
                    ? (v) =>
                        (v == null || v.isEmpty) ? 'Requerido' : null
                    : null,
              ),
            ),
          ],
        ],
      ));
      widgets.add(const SizedBox(height: 10));
    }
    return widgets;
  }
}

// ── Sección label ─────────────────────────────────────────────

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
            style: TextStyle(fontSize: 11, color: Colors.grey[500])),
      ],
    ]);
  }
}

// ── Subwidgets (idénticos al original) ───────────────────────

class _Header extends StatelessWidget {
  final bool isEdit;
  final VoidCallback? onClose;

  const _Header({required this.isEdit, required this.onClose});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(24, 20, 16, 16),
      decoration: BoxDecoration(
        border: Border(bottom: BorderSide(color: Colors.grey.shade200)),
      ),
      child: Row(
        children: [
          Icon(
            isEdit ? Icons.edit_outlined : Icons.add_box_outlined,
            color: Colors.blue[700],
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              isEdit ? 'Editar Ficha EPP' : 'Nuevo EPP en Catálogo',
              style: const TextStyle(
                  fontSize: 18, fontWeight: FontWeight.bold),
            ),
          ),
          IconButton(
            icon: const Icon(Icons.close),
            onPressed: onClose,
          ),
        ],
      ),
    );
  }
}

class _Footer extends StatelessWidget {
  final bool isEdit;
  final bool isSaving;
  final VoidCallback onCancel;
  final VoidCallback onSubmit;

  const _Footer({
    required this.isEdit,
    required this.isSaving,
    required this.onCancel,
    required this.onSubmit,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(24, 12, 24, 16),
      decoration: BoxDecoration(
        border: Border(top: BorderSide(color: Colors.grey.shade200)),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.end,
        children: [
          TextButton(
            onPressed: isSaving ? null : onCancel,
            child: const Text('Cancelar'),
          ),
          const SizedBox(width: 12),
          FilledButton.icon(
            onPressed: isSaving ? null : onSubmit,
            icon: isSaving
                ? const SizedBox(
                    width: 16,
                    height: 16,
                    child: CircularProgressIndicator(
                        strokeWidth: 2, color: Colors.white),
                  )
                : Icon(isEdit ? Icons.save : Icons.add),
            label: Text(isSaving
                ? 'Guardando…'
                : isEdit
                    ? 'Actualizar'
                    : 'Crear EPP'),
          ),
        ],
      ),
    );
  }
}

class _ImagePicker extends StatelessWidget {
  final PlatformFile? sel;
  final String? url;
  final VoidCallback onTap;

  const _ImagePicker(
      {required this.sel, required this.url, required this.onTap});

  @override
  Widget build(BuildContext context) {
    Widget content;
    if (sel != null) {
      content = ClipRRect(
        borderRadius: BorderRadius.circular(11),
        child: Image.memory(sel!.bytes!, fit: BoxFit.cover),
      );
    } else if (url != null && url!.isNotEmpty) {
      content = ClipRRect(
        borderRadius: BorderRadius.circular(11),
        child: Image.network(url!, fit: BoxFit.cover,
            errorBuilder: (_, __, ___) => const _ImgPlaceholder()),
      );
    } else {
      content = const _ImgPlaceholder();
    }
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 110, height: 110,
        decoration: BoxDecoration(
          color: Colors.grey[100],
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: Colors.grey.shade300, width: 1.5),
        ),
        child: content,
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
          Text('Foto', style: TextStyle(color: Colors.grey, fontSize: 11)),
        ],
      );
}

class _TallasSection extends StatelessWidget {
  final Set<int> tallasSeleccionadas;
  final void Function(int id, bool sel) onToggle;

  const _TallasSection(
      {required this.tallasSeleccionadas, required this.onToggle});

  @override
  Widget build(BuildContext context) {
    return Consumer<TallaProvider>(
      builder: (_, provider, __) {
        if (provider.isLoading) {
          return const Padding(
            padding: EdgeInsets.symmetric(vertical: 8),
            child: Row(children: [
              SizedBox(
                  width: 18,
                  height: 18,
                  child: CircularProgressIndicator(strokeWidth: 2)),
              SizedBox(width: 10),
              Text('Cargando tallas…',
                  style: TextStyle(color: Colors.grey)),
            ]),
          );
        }
        if (provider.tallas.isEmpty) return const SizedBox.shrink();

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(children: [
              Text('Tallas disponibles',
                  style: Theme.of(context)
                      .textTheme
                      .bodyMedium
                      ?.copyWith(fontWeight: FontWeight.w500)),
              const SizedBox(width: 6),
              Text('(deja vacío si el EPP no maneja tallas)',
                  style: TextStyle(
                      fontSize: 11, color: Colors.grey[500])),
            ]),
            const SizedBox(height: 8),
            Wrap(
              spacing: 7,
              runSpacing: 7,
              children: provider.tallas.map((talla) {
                final sel = tallasSeleccionadas.contains(talla.tallaId);
                return FilterChip(
                  label: Text(talla.nombre,
                      style: TextStyle(
                          fontSize: 12,
                          fontWeight: sel
                              ? FontWeight.bold
                              : FontWeight.normal)),
                  selected: sel,
                  onSelected: (v) => onToggle(talla.tallaId, v),
                  selectedColor: Colors.blue.withOpacity(0.15),
                  checkmarkColor: Colors.blue,
                  tooltip: talla.descripcion,
                  padding:
                      const EdgeInsets.symmetric(horizontal: 2),
                );
              }).toList(),
            ),
            const SizedBox(height: 4),
          ],
        );
      },
    );
  }
}

class _FichaTecnicaSection extends StatelessWidget {
  final PlatformFile? pdfSeleccionado;
  final String? fichaExistente;
  final bool isEdit;
  final VoidCallback onSeleccionar;
  final VoidCallback onQuitar;

  const _FichaTecnicaSection({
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
          const Icon(Icons.picture_as_pdf,
              size: 16, color: Colors.blueGrey),
          const SizedBox(width: 6),
          const Text('Ficha técnica PDF',
              style:
                  TextStyle(fontWeight: FontWeight.w600, fontSize: 13)),
          const SizedBox(width: 6),
          Text('(solo .pdf · máx. 5 MB)',
              style: TextStyle(fontSize: 11, color: Colors.grey[500])),
        ]),
        const SizedBox(height: 8),
        if (tienePdfNuevo)
          _PdfTile(
            label: pdfSeleccionado!.name,
            estado: _PdfEstado.listo,
            onAccion: onQuitar,
            labelAccion: 'Quitar',
          )
        else if (tienePdfExistente)
          _PdfTile(
            label: 'Ficha cargada — toca para reemplazar',
            estado: _PdfEstado.existente,
            onAccion: onSeleccionar,
            labelAccion: 'Reemplazar',
          )
        else
          InkWell(
            onTap: onSeleccionar,
            borderRadius: BorderRadius.circular(8),
            child: Container(
              padding: const EdgeInsets.symmetric(
                  horizontal: 12, vertical: 12),
              decoration: BoxDecoration(
                color: Colors.grey[50],
                border: Border.all(color: Colors.grey.shade300),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Row(children: [
                Icon(Icons.upload_file,
                    color: Colors.grey[400], size: 20),
                const SizedBox(width: 10),
                Text('Seleccionar archivo PDF…',
                    style: TextStyle(
                        fontSize: 13, color: Colors.grey[500])),
              ]),
            ),
          ),
      ],
    );
  }
}

enum _PdfEstado { listo, existente }

class _PdfTile extends StatelessWidget {
  final String label;
  final _PdfEstado estado;
  final VoidCallback onAccion;
  final String labelAccion;

  const _PdfTile({
    required this.label,
    required this.estado,
    required this.onAccion,
    required this.labelAccion,
  });

  @override
  Widget build(BuildContext context) {
    final isListo = estado == _PdfEstado.listo;
    final color = isListo ? Colors.green : Colors.blue;
    return Container(
      padding:
          const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: color.withOpacity(0.05),
        border: Border.all(color: color.withOpacity(0.4)),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(children: [
        Icon(
            isListo
                ? Icons.check_circle_outline
                : Icons.picture_as_pdf,
            color: color,
            size: 18),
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
              foregroundColor: isListo ? Colors.red : color),
          child: Text(labelAccion,
              style: const TextStyle(fontSize: 12)),
        ),
      ]),
    );
  }
}