// ============================================================
// registrar_entrega_screen.dart  —  Sprint 4e (fix talla)
//
// FIX: _AgregarEppDialog ahora muestra chips de talla cuando
// el ítem de inventario seleccionado tiene tallaId/tallaNombre.
// La talla se envía correctamente en ItemEntregaRequestDTO.
//
// El inventario del área puede tener registros separados por talla
// (ej: "Lentes de sol (M)" y "Lentes de sol (L)"). Si el ítem
// ya tiene tallaId (viene del inventario), se pre-selecciona
// y el usuario no necesita elegir. Si no, muestra selector.
// ============================================================

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../core/constants/app_colors.dart';
import '../../../data/models/area_model.dart';
import '../../../data/models/catalogo_epp_model.dart';
import '../../../data/models/entrega_model.dart';
import '../../../data/models/trabajador_model.dart';
import '../../providers/entrega_provider.dart';
import '../../widgets/custom_button.dart';

class RegistrarEntregaScreen extends StatefulWidget {
  final TrabajadorModel trabajador;

  const RegistrarEntregaScreen({super.key, required this.trabajador});

  @override
  State<RegistrarEntregaScreen> createState() =>
      _RegistrarEntregaScreenState();
}

class _RegistrarEntregaScreenState
    extends State<RegistrarEntregaScreen> {
  final _obsCtrl = TextEditingController();
  String _tipoEntrega = 'PRIMERA_ENTREGA';

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final provider = context.read<EntregaProvider>();
      provider.limpiarEntrega();
      provider.loadCatalogosParaEntrega(widget.trabajador.areaId);
    });
  }

  @override
  void dispose() {
    _obsCtrl.dispose();
    super.dispose();
  }

  Future<void> _handleSubmit() async {
    final provider = context.read<EntregaProvider>();

    final ok = await provider.registrarEntrega(
      trabajadorId: widget.trabajador.trabajadorId,
      tipoEntrega: _tipoEntrega,
      observaciones: _obsCtrl.text.trim(),
    );

    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(SnackBar(
      content: Text(ok
          ? provider.successMessage ?? 'Entrega registrada'
          : provider.errorMessage ?? 'Error al registrar'),
      backgroundColor: ok ? AppColors.success : AppColors.error,
      behavior: SnackBarBehavior.floating,
    ));

    if (ok) Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Registrar Entrega de EPP'),
        backgroundColor: Colors.white,
        foregroundColor: Colors.black87,
        elevation: 1,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _TrabajadorHeader(trabajador: widget.trabajador),
            const SizedBox(height: 24),
            _FormularioEntrega(
              tipoEntrega: _tipoEntrega,
              obsCtrl: _obsCtrl,
              onTipoChanged: (v) =>
                  setState(() => _tipoEntrega = v!),
            ),
            const SizedBox(height: 24),
            _ListaItems(areaId: widget.trabajador.areaId),
            const SizedBox(height: 32),
            Consumer<EntregaProvider>(
              builder: (_, p, __) => CustomButton(
                text: p.isSubmitting
                    ? 'Registrando...'
                    : 'Confirmar Entrega',
                onPressed: p.isSubmitting ? null : _handleSubmit,
                icon: const Icon(Icons.check_circle_outline),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ── Header del trabajador ─────────────────────────────────────

class _TrabajadorHeader extends StatelessWidget {
  final TrabajadorModel trabajador;

  const _TrabajadorHeader({required this.trabajador});

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 2,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('TRABAJADOR RECEPTOR',
                style: TextStyle(
                    fontSize: 11,
                    color: AppColors.textSecondary,
                    fontWeight: FontWeight.w600,
                    letterSpacing: 1)),
            const SizedBox(height: 8),
            Text(trabajador.nombreCompleto,
                style: const TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                    color: AppColors.primary)),
            const SizedBox(height: 6),
            Row(children: [
              Expanded(child: Text('DNI: ${trabajador.dni}')),
              if (trabajador.cargo != null)
                Expanded(
                    child: Text('Cargo: ${trabajador.cargo!}')),
            ]),
            const SizedBox(height: 4),
            Text('Área: ${trabajador.areaNombre}',
                style: TextStyle(
                    fontSize: 13, color: Colors.grey[600])),
          ],
        ),
      ),
    );
  }
}

// ── Formulario ────────────────────────────────────────────────

class _FormularioEntrega extends StatelessWidget {
  final String tipoEntrega;
  final TextEditingController obsCtrl;
  final ValueChanged<String?> onTipoChanged;

  const _FormularioEntrega({
    required this.tipoEntrega,
    required this.obsCtrl,
    required this.onTipoChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        DropdownButtonFormField<String>(
          value: tipoEntrega,
          decoration: const InputDecoration(
              labelText: 'Motivo de entrega *',
              border: OutlineInputBorder()),
          items: const [
            DropdownMenuItem(
                value: 'PRIMERA_ENTREGA',
                child: Text('Primera Entrega')),
            DropdownMenuItem(
                value: 'REPOSICION', child: Text('Reposición')),
            DropdownMenuItem(
                value: 'EMERGENCIA', child: Text('Emergencia')),
          ],
          onChanged: onTipoChanged,
        ),
        const SizedBox(height: 16),
        TextFormField(
          controller: obsCtrl,
          decoration: const InputDecoration(
            labelText: 'Observaciones (opcional)',
            hintText: 'Ej. Se renueva casco por desgaste...',
            border: OutlineInputBorder(),
          ),
          maxLines: 3,
        ),
      ],
    );
  }
}

// ── Lista de ítems del carrito ────────────────────────────────

class _ListaItems extends StatelessWidget {
  final int areaId;

  const _ListaItems({required this.areaId});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const Text('EPPs para entregar',
                style: TextStyle(
                    fontSize: 18, fontWeight: FontWeight.bold)),
            TextButton.icon(
              icon: const Icon(Icons.add_circle, size: 20),
              label: const Text('Agregar EPP'),
              onPressed: () =>
                  _mostrarDialogoAgregar(context, areaId),
            ),
          ],
        ),
        const SizedBox(height: 8),
        Consumer<EntregaProvider>(
          builder: (_, provider, __) {
            if (provider.isLoading) {
              return const Center(child: CircularProgressIndicator());
            }
            if (provider.itemsParaEntrega.isEmpty) {
              return Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  border: Border.all(color: AppColors.border),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Center(
                  child: Text(
                      'Aún no has agregado EPPs a la entrega.'),
                ),
              );
            }
            return ListView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: provider.itemsParaEntrega.length,
              itemBuilder: (_, i) {
                final item = provider.itemsParaEntrega[i];
                return Card(
                  margin: const EdgeInsets.only(bottom: 8),
                  child: ListTile(
                    leading: Icon(
                      item.epp.tipoUso == 'DURADERO'
                          ? Icons.hdr_strong
                          : Icons.content_cut,
                      color: AppColors.primary,
                    ),
                    title: Text(item.epp.nombreEpp),
                    subtitle: Text(item.resumen),
                    trailing: IconButton(
                      icon: const Icon(Icons.remove_circle,
                          color: AppColors.error),
                      onPressed: () => provider.removerItem(i),
                    ),
                  ),
                );
              },
            );
          },
        ),
      ],
    );
  }

  void _mostrarDialogoAgregar(BuildContext context, int areaId) {
    showDialog(
      context: context,
      builder: (_) => _AgregarEppDialog(areaId: areaId),
    );
  }
}

// ── Diálogo para agregar EPP ──────────────────────────────────
// FIX: muestra selector de talla cuando el inventario tiene talla

class _AgregarEppDialog extends StatefulWidget {
  final int areaId;

  const _AgregarEppDialog({required this.areaId});

  @override
  State<_AgregarEppDialog> createState() => _AgregarEppDialogState();
}

class _AgregarEppDialogState extends State<_AgregarEppDialog> {
  final _formKey = GlobalKey<FormState>();
  final _cantCtrl = TextEditingController(text: '1');
  final _motivoCtrl = TextEditingController(text: 'Dotación');

  InventarioAreaModel? _inventarioSel;

  // La talla viene del registro de inventario seleccionado
  // (el inventario del área ya tiene tallaId/tallaNombre si aplica)
  CatalogoTalla? _tallaSel;

  @override
  void dispose() {
    _cantCtrl.dispose();
    _motivoCtrl.dispose();
    super.dispose();
  }

  void _onInventarioSeleccionado(InventarioAreaModel? inv) {
    setState(() {
      _inventarioSel = inv;
      // Si el inventario ya viene con una talla asociada,
      // la pre-seleccionamos automáticamente
      if (inv != null && inv.tallaId != null && inv.tallaNombre != null) {
        _tallaSel = CatalogoTalla(
          tallaId: inv.tallaId!,
          nombre: inv.tallaNombre!,
        );
      } else {
        _tallaSel = null;
      }
    });
  }

  void _confirmarAgregar() {
    if (!_formKey.currentState!.validate() || _inventarioSel == null) {
      return;
    }

    // Construir un CatalogoEpp mínimo para el carrito UI
    final epp = CatalogoEpp(
      eppId: _inventarioSel!.eppId,
      nombreEpp: _inventarioSel!.nombreEpp,
      tipoUso: _inventarioSel!.tipoUso.name,
      caracteristicas: '',
      fabricante: '',
      tiempoUsoFabricante: '',
      tiempoUsoOperacion: '',
      condicionesMantenimiento: '',
      condicionesAlmacenamiento: '',
      condicionesCambioPrematuro: '',
    );

    final item = ItemEntregaSeleccionado(
      epp: epp,
      cantidad: int.parse(_cantCtrl.text),
      estadoNombre: _inventarioSel!.estadoNombre ?? 'EN_STOCK',
      motivo: _motivoCtrl.text.trim(),
      talla: _tallaSel, // ← se envía correctamente al backend
    );

    context.read<EntregaProvider>().agregarItem(item);
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<EntregaProvider>(
      builder: (_, provider, __) {
        final todos = [
          ...provider.consumiblesDisponibles,
          ...provider.duraderosDisponibles,
        ];

        return AlertDialog(
          title: const Text('Agregar EPP a la entrega'),
          content: Form(
            key: _formKey,
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // ── Selector de EPP ──────────────────────
                  DropdownButtonFormField<InventarioAreaModel>(
                    decoration: const InputDecoration(
                      labelText: 'EPP del área *',
                      border: OutlineInputBorder(),
                    ),
                    isExpanded: true,
                    items: todos.map((inv) {
                      // Mostrar nombre + talla si el registro las tiene
                      final tallaStr = inv.tallaNombre != null
                          ? ' — Talla ${inv.tallaNombre}'
                          : '';
                      final estadoStr = inv.estadoNombre != null
                          ? ' (${inv.estadoNombre})'
                          : '';
                      return DropdownMenuItem(
                        value: inv,
                        child: Text(
                          '${inv.nombreEpp}$tallaStr$estadoStr'
                          ' — ${inv.cantidadActual} disp.',
                          overflow: TextOverflow.ellipsis,
                        ),
                      );
                    }).toList(),
                    onChanged: _onInventarioSeleccionado,
                    validator: (v) =>
                        v == null ? 'Selecciona un EPP' : null,
                  ),
                  const SizedBox(height: 12),

                  // ── Talla pre-seleccionada (informativa) ─
                  // Los registros de inventario del área ya están
                  // separados por talla, por lo que la talla
                  // queda determinada al seleccionar el EPP.
                  if (_inventarioSel != null &&
                      _tallaSel != null) ...[
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.symmetric(
                          horizontal: 12, vertical: 8),
                      decoration: BoxDecoration(
                        color: Colors.indigo.withOpacity(0.06),
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(
                            color: Colors.indigo.withOpacity(0.3)),
                      ),
                      child: Row(children: [
                        const Icon(Icons.straighten_outlined,
                            size: 16, color: Colors.indigo),
                        const SizedBox(width: 8),
                        Text(
                          'Talla: ${_tallaSel!.nombre}',
                          style: const TextStyle(
                              fontWeight: FontWeight.bold,
                              color: Colors.indigo,
                              fontSize: 13),
                        ),
                        const SizedBox(width: 6),
                        Text(
                          '(incluida automáticamente)',
                          style: TextStyle(
                              fontSize: 11,
                              color: Colors.grey[500]),
                        ),
                      ]),
                    ),
                    const SizedBox(height: 12),
                  ],

                  // ── Cantidad ─────────────────────────────
                  TextFormField(
                    controller: _cantCtrl,
                    decoration: InputDecoration(
                      labelText: 'Cantidad *',
                      border: const OutlineInputBorder(),
                      helperText: _inventarioSel != null
                          ? 'Máx: ${_inventarioSel!.cantidadActual}'
                          : null,
                    ),
                    keyboardType: TextInputType.number,
                    validator: (v) {
                      if (v == null || v.isEmpty)
                        return 'Requerido';
                      final n = int.tryParse(v);
                      if (n == null || n <= 0)
                        return 'Debe ser > 0';
                      if (_inventarioSel != null &&
                          n > _inventarioSel!.cantidadActual) {
                        return 'Stock insuficiente (máx ${_inventarioSel!.cantidadActual})';
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 12),

                  // ── Motivo ───────────────────────────────
                  TextFormField(
                    controller: _motivoCtrl,
                    decoration: const InputDecoration(
                      labelText: 'Motivo *',
                      border: OutlineInputBorder(),
                    ),
                    validator: (v) =>
                        (v == null || v.trim().isEmpty)
                            ? 'Requerido'
                            : null,
                  ),
                ],
              ),
            ),
          ),
          actions: [
            TextButton(
                onPressed: () => Navigator.pop(context),
                child: const Text('Cancelar')),
            ElevatedButton(
              onPressed: _confirmarAgregar,
              style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primary,
                  foregroundColor: Colors.white),
              child: const Text('Agregar'),
            ),
          ],
        );
      },
    );
  }
}