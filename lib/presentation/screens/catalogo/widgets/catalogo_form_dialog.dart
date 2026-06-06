// ============================================================
// catalogo_form_dialog.dart  —  Sprint 4b
// CORRECCIÓN: La ficha técnica PDF también está disponible
// en el formulario de CREACIÓN, pero como un segundo paso
// automático: primero se crea el EPP, luego si hay PDF
// seleccionado se sube usando el eppId recién creado.
// HU-17: tallas + color  |  HU-19: ficha PDF en crear y editar
// ============================================================

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:file_picker/file_picker.dart';
import '../../../../data/models/catalogo_epp_model.dart';
import '../../../providers/catalogo_provider.dart';
import '../../../widgets/custom_text_field.dart';

const _tallasEstandar = [
  {'id': 1, 'nombre': 'XS'},
  {'id': 2, 'nombre': 'S'},
  {'id': 3, 'nombre': 'M'},
  {'id': 4, 'nombre': 'L'},
  {'id': 5, 'nombre': 'XL'},
  {'id': 6, 'nombre': 'XXL'},
  {'id': 7, 'nombre': '38'},
  {'id': 8, 'nombre': '39'},
  {'id': 9, 'nombre': '40'},
  {'id': 10, 'nombre': '41'},
  {'id': 11, 'nombre': '42'},
  {'id': 12, 'nombre': '43'},
  {'id': 13, 'nombre': 'ÚNICA'},
];

class CatalogoFormDialog extends StatefulWidget {
  final CatalogoEpp? eppToEdit;

  const CatalogoFormDialog({super.key, this.eppToEdit});

  @override
  State<CatalogoFormDialog> createState() => _CatalogoFormDialogState();
}

class _CatalogoFormDialogState extends State<CatalogoFormDialog> {
  final _formKey = GlobalKey<FormState>();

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

  String _tipoUso = 'DURADERO';
  bool _activo = true;
  bool _isSaving = false;

  final Set<int> _tallasSeleccionadas = {};
  PlatformFile? _imagenSeleccionada;
  PlatformFile? _pdfSeleccionado; // HU-19: disponible también al crear

  @override
  void initState() {
    super.initState();
    final e = widget.eppToEdit;
    _nombreCtrl = TextEditingController(text: e?.nombreEpp ?? '');
    _caracteristicasCtrl = TextEditingController(text: e?.caracteristicas ?? '');
    _fabricanteCtrl = TextEditingController(text: e?.fabricante ?? '');
    _normasCtrl = TextEditingController(text: e?.aprobacionesNormas ?? '');
    _usoFabCtrl = TextEditingController(text: e?.tiempoUsoFabricante ?? '');
    _usoOpCtrl = TextEditingController(text: e?.tiempoUsoOperacion ?? '');
    _mantCtrl = TextEditingController(text: e?.condicionesMantenimiento ?? '');
    _almCtrl = TextEditingController(text: e?.condicionesAlmacenamiento ?? '');
    _cambioCtrl = TextEditingController(text: e?.condicionesCambioPrematuro ?? '');
    _colorCtrl = TextEditingController(text: e?.color ?? '');
    _tipoUso = e?.tipoUso ?? 'DURADERO';
    _activo = e?.activo ?? true;
    if (e != null) {
      _tallasSeleccionadas.addAll(e.tallasDisponibles.map((t) => t.tallaId));
    }
  }

  @override
  void dispose() {
    for (final c in [
      _nombreCtrl, _caracteristicasCtrl, _fabricanteCtrl, _normasCtrl,
      _usoFabCtrl, _usoOpCtrl, _mantCtrl, _almCtrl, _cambioCtrl, _colorCtrl,
    ]) { c.dispose(); }
    super.dispose();
  }

  Future<void> _seleccionarImagen() async {
    final r = await FilePicker.pickFiles(type: FileType.image, withData: true);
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

  List<CatalogoTalla> get _tallasParaDto => _tallasSeleccionadas.map((id) {
    final m = _tallasEstandar.firstWhere((t) => t['id'] == id,
        orElse: () => {'id': id, 'nombre': '$id'});
    return CatalogoTalla(tallaId: m['id'] as int, nombre: m['nombre'] as String);
  }).toList();

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _isSaving = true);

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
      tallasDisponibles: _tallasParaDto,
    );

    final provider = context.read<CatalogoProvider>();
    final isNew = widget.eppToEdit == null;
    bool ok;
    int? eppIdResultante;

    if (isNew) {
      ok = await provider.crearEpp(eppData,
          imageBytes: _imagenSeleccionada?.bytes,
          imageName: _imagenSeleccionada?.name);
      // Obtener el eppId del recién creado para subir el PDF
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
        _snack('EPP guardado, pero el PDF no pudo subirse: ${provider.errorMessage}',
            error: true);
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

  @override
  Widget build(BuildContext context) {
    final isEdit = widget.eppToEdit != null;
    final screenWidth = MediaQuery.of(context).size.width;
    final isMobile = screenWidth < 600;

    return Dialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      insetPadding: EdgeInsets.symmetric(
        horizontal: isMobile ? 12 : 40,
        vertical: isMobile ? 20 : 40,
      ),
      child: Container(
        constraints: const BoxConstraints(maxWidth: 680),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // ── Header fijo ──────────────────────────────────────
            Container(
              padding: const EdgeInsets.fromLTRB(24, 20, 16, 16),
              decoration: BoxDecoration(
                border: Border(bottom: BorderSide(color: Colors.grey.shade200)),
              ),
              child: Row(
                children: [
                  Icon(isEdit ? Icons.edit_outlined : Icons.add_box_outlined,
                      color: Colors.blue[700]),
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
                    onPressed: _isSaving ? null : () => Navigator.pop(context),
                  ),
                ],
              ),
            ),

            // ── Contenido scrollable ─────────────────────────────
            Flexible(
              child: SingleChildScrollView(
                padding: EdgeInsets.all(isMobile ? 16 : 24),
                child: Form(
                  key: _formKey,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Imagen + datos básicos en fila si hay espacio
                      isMobile
                          ? Column(children: [
                              _ImagePicker(
                                sel: _imagenSeleccionada,
                                url: widget.eppToEdit?.fotoReferencia,
                                onTap: _seleccionarImagen,
                              ),
                              const SizedBox(height: 16),
                              _camposBasicos(),
                            ])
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

                      // Color y tallas en fila
                      isMobile
                          ? Column(children: [
                              CustomTextField(
                                controller: _colorCtrl,
                                label: 'Color (opcional)',
                                hint: 'Ej: Naranja fluorescente',
                                prefixIcon: const Icon(Icons.palette_outlined),
                              ),
                              const SizedBox(height: 12),
                              _TallasSelector(
                                seleccionadas: _tallasSeleccionadas,
                                onChange: (id, sel) => setState(() =>
                                    sel ? _tallasSeleccionadas.add(id)
                                        : _tallasSeleccionadas.remove(id)),
                              ),
                            ])
                          : Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                SizedBox(
                                  width: 220,
                                  child: CustomTextField(
                                    controller: _colorCtrl,
                                    label: 'Color (opcional)',
                                    hint: 'Ej: Naranja fluorescente',
                                    prefixIcon: const Icon(Icons.palette_outlined),
                                  ),
                                ),
                                const SizedBox(width: 16),
                                Expanded(
                                  child: _TallasSelector(
                                    seleccionadas: _tallasSeleccionadas,
                                    onChange: (id, sel) => setState(() =>
                                        sel ? _tallasSeleccionadas.add(id)
                                            : _tallasSeleccionadas.remove(id)),
                                  ),
                                ),
                              ],
                            ),

                      const SizedBox(height: 12),
                      const Divider(),
                      const SizedBox(height: 4),
                      const Text('Especificaciones técnicas',
                          style: TextStyle(
                              fontWeight: FontWeight.w600, fontSize: 13,
                              color: Colors.grey)),
                      const SizedBox(height: 12),

                      // Campos técnicos
                      ..._camposTecnicos(isMobile),

                      const SizedBox(height: 12),
                      const Divider(),
                      const SizedBox(height: 4),

                      // Ficha técnica PDF — disponible SIEMPRE (crear y editar)
                      _FichaTecnicaPickerSection(
                        pdfSeleccionado: _pdfSeleccionado,
                        fichaExistente: widget.eppToEdit?.fichaTecnicaPath,
                        isEdit: isEdit,
                        onSeleccionar: _seleccionarPdf,
                        onQuitar: () => setState(() => _pdfSeleccionado = null),
                      ),

                      // Switch activo solo en edición
                      if (isEdit) ...[
                        const SizedBox(height: 8),
                        SwitchListTile(
                          contentPadding: EdgeInsets.zero,
                          title: const Text('EPP Activo'),
                          subtitle: Text(_activo
                              ? 'Visible en inventario y entregas'
                              : 'Desactivado — no aparece en listados'),
                          value: _activo,
                          onChanged: (v) => setState(() => _activo = v),
                        ),
                      ],
                    ],
                  ),
                ),
              ),
            ),

            // ── Acciones fijas ───────────────────────────────────
            Container(
              padding: const EdgeInsets.fromLTRB(24, 12, 24, 16),
              decoration: BoxDecoration(
                border: Border(top: BorderSide(color: Colors.grey.shade200)),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  TextButton(
                    onPressed: _isSaving ? null : () => Navigator.pop(context),
                    child: const Text('Cancelar'),
                  ),
                  const SizedBox(width: 12),
                  FilledButton.icon(
                    onPressed: _isSaving ? null : _submit,
                    icon: _isSaving
                        ? const SizedBox(
                            width: 16, height: 16,
                            child: CircularProgressIndicator(
                                strokeWidth: 2, color: Colors.white))
                        : Icon(isEdit ? Icons.save : Icons.add),
                    label: Text(_isSaving
                        ? 'Guardando…'
                        : isEdit ? 'Actualizar' : 'Crear EPP'),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _camposBasicos() {
    return Column(
      children: [
        CustomTextField(
          controller: _nombreCtrl,
          label: 'Nombre del EPP *',
          validator: (v) => (v == null || v.isEmpty) ? 'Requerido' : null,
        ),
        const SizedBox(height: 10),
        DropdownButtonFormField<String>(
          value: _tipoUso,
          decoration: const InputDecoration(
              labelText: 'Tipo de Uso *', border: OutlineInputBorder()),
          items: const [
            DropdownMenuItem(value: 'DURADERO', child: Text('DURADERO')),
            DropdownMenuItem(value: 'CONSUMIBLE', child: Text('CONSUMIBLE')),
          ],
          onChanged: (v) => setState(() => _tipoUso = v!),
        ),
        const SizedBox(height: 10),
        CustomTextField(
          controller: _fabricanteCtrl,
          label: 'Fabricante *',
          validator: (v) => (v == null || v.isEmpty) ? 'Requerido' : null,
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
    final pairs = [
      [_caracteristicasCtrl, 'Características *', true],
      [_usoFabCtrl, 'Vida útil fabricante *', true],
      [_usoOpCtrl, 'Vida útil operación *', true],
      [_mantCtrl, 'Condiciones de mantenimiento *', true],
      [_almCtrl, 'Condiciones de almacenamiento *', true],
      [_cambioCtrl, 'Condiciones cambio prematuro *', true],
    ];

    if (isMobile) {
      return pairs.map((p) => Padding(
        padding: const EdgeInsets.only(bottom: 10),
        child: CustomTextField(
          controller: p[0] as TextEditingController,
          label: p[1] as String,
          validator: (p[2] as bool)
              ? (v) => (v == null || v.isEmpty) ? 'Requerido' : null
              : null,
        ),
      )).toList();
    }

    // Desktop: dos columnas
    final widgets = <Widget>[];
    for (var i = 0; i < pairs.length; i += 2) {
      final right = i + 1 < pairs.length ? pairs[i + 1] : null;
      widgets.add(Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: CustomTextField(
              controller: pairs[i][0] as TextEditingController,
              label: pairs[i][1] as String,
              validator: (pairs[i][2] as bool)
                  ? (v) => (v == null || v.isEmpty) ? 'Requerido' : null
                  : null,
            ),
          ),
          if (right != null) ...[
            const SizedBox(width: 12),
            Expanded(
              child: CustomTextField(
                controller: right[0] as TextEditingController,
                label: right[1] as String,
                validator: (right[2] as bool)
                    ? (v) => (v == null || v.isEmpty) ? 'Requerido' : null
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

// ── Selector de imagen ──────────────────────────────────────

class _ImagePicker extends StatelessWidget {
  final PlatformFile? sel;
  final String? url;
  final VoidCallback onTap;

  const _ImagePicker({required this.sel, required this.url, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 110, height: 110,
        decoration: BoxDecoration(
          color: Colors.grey[100],
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: Colors.grey.shade300, width: 1.5),
        ),
        child: sel != null
            ? ClipRRect(
                borderRadius: BorderRadius.circular(11),
                child: Image.memory(sel!.bytes!, fit: BoxFit.cover))
            : (url != null && url!.isNotEmpty
                ? ClipRRect(
                    borderRadius: BorderRadius.circular(11),
                    child: Image.network(url!, fit: BoxFit.cover,
                        errorBuilder: (_, __, ___) =>
                            const _ImgPlaceholder()))
                : const _ImgPlaceholder()),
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

// ── Selector de tallas ──────────────────────────────────────

class _TallasSelector extends StatelessWidget {
  final Set<int> seleccionadas;
  final void Function(int id, bool sel) onChange;

  const _TallasSelector({required this.seleccionadas, required this.onChange});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Tallas disponibles',
            style: Theme.of(context).textTheme.bodyMedium
                ?.copyWith(fontWeight: FontWeight.w500)),
        const SizedBox(height: 2),
        Text('Deja vacío si no aplica',
            style: TextStyle(fontSize: 11, color: Colors.grey[500])),
        const SizedBox(height: 8),
        Wrap(
          spacing: 6, runSpacing: 6,
          children: _tallasEstandar.map((t) {
            final id = t['id'] as int;
            final nombre = t['nombre'] as String;
            final sel = seleccionadas.contains(id);
            return FilterChip(
              label: Text(nombre,
                  style: TextStyle(fontSize: 12,
                      fontWeight: sel ? FontWeight.bold : FontWeight.normal)),
              selected: sel,
              onSelected: (v) => onChange(id, v),
              selectedColor: Colors.blue.withOpacity(0.15),
              checkmarkColor: Colors.blue,
              padding: const EdgeInsets.symmetric(horizontal: 4),
            );
          }).toList(),
        ),
      ],
    );
  }
}

// ── Sección ficha técnica PDF (crear Y editar) ──────────────

class _FichaTecnicaPickerSection extends StatelessWidget {
  final PlatformFile? pdfSeleccionado;
  final String? fichaExistente;
  final bool isEdit;
  final VoidCallback onSeleccionar;
  final VoidCallback onQuitar;

  const _FichaTecnicaPickerSection({
    required this.pdfSeleccionado,
    required this.fichaExistente,
    required this.isEdit,
    required this.onSeleccionar,
    required this.onQuitar,
  });

  @override
  Widget build(BuildContext context) {
    final tieneFichaExistente = fichaExistente != null && fichaExistente!.isNotEmpty;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            const Icon(Icons.picture_as_pdf, size: 16, color: Colors.blueGrey),
            const SizedBox(width: 6),
            Text('Ficha técnica PDF',
                style: const TextStyle(
                    fontWeight: FontWeight.w600, fontSize: 13)),
            const SizedBox(width: 6),
            Text('(opcional · máx. 5 MB)',
                style: TextStyle(fontSize: 11, color: Colors.grey[500])),
            if (!isEdit) ...[
              const SizedBox(width: 4),
              Tooltip(
                message: 'El PDF se subirá automáticamente\ntras crear el EPP',
                child: Icon(Icons.info_outline, size: 14, color: Colors.grey[400]),
              ),
            ],
          ],
        ),
        const SizedBox(height: 8),

        if (pdfSeleccionado != null)
          // PDF ya seleccionado
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
            decoration: BoxDecoration(
              color: Colors.green.withOpacity(0.06),
              border: Border.all(color: Colors.green.withOpacity(0.4)),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Row(
              children: [
                const Icon(Icons.check_circle_outline,
                    color: Colors.green, size: 18),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    pdfSeleccionado!.name,
                    style: const TextStyle(fontSize: 12, color: Colors.green),
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                TextButton(
                  onPressed: onQuitar,
                  style: TextButton.styleFrom(
                      padding: const EdgeInsets.symmetric(horizontal: 8),
                      foregroundColor: Colors.red),
                  child: const Text('Quitar', style: TextStyle(fontSize: 12)),
                ),
              ],
            ),
          )
        else if (tieneFichaExistente)
          // Ficha ya existe en el servidor
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
            decoration: BoxDecoration(
              color: Colors.blue.withOpacity(0.05),
              border: Border.all(color: Colors.blue.withOpacity(0.3)),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Row(
              children: [
                Icon(Icons.picture_as_pdf, color: Colors.blue[700], size: 18),
                const SizedBox(width: 8),
                Expanded(
                  child: Text('Ficha cargada · reemplazar con nuevo PDF',
                      style: TextStyle(fontSize: 12, color: Colors.blue[700])),
                ),
                TextButton(
                  onPressed: onSeleccionar,
                  style: TextButton.styleFrom(
                      padding: const EdgeInsets.symmetric(horizontal: 8)),
                  child: const Text('Reemplazar', style: TextStyle(fontSize: 12)),
                ),
              ],
            ),
          )
        else
          // Sin ficha
          InkWell(
            onTap: onSeleccionar,
            borderRadius: BorderRadius.circular(8),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
              decoration: BoxDecoration(
                color: Colors.grey[50],
                border: Border.all(color: Colors.grey.shade300,
                    style: BorderStyle.solid),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Row(
                children: [
                  Icon(Icons.upload_file, color: Colors.grey[400], size: 20),
                  const SizedBox(width: 10),
                  Text('Seleccionar archivo PDF…',
                      style: TextStyle(fontSize: 13, color: Colors.grey[500])),
                ],
              ),
            ),
          ),
      ],
    );
  }
}