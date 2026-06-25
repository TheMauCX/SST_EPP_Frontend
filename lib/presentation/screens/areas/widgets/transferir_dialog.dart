import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../providers/areas_provider.dart';
import '../../../providers/inventario_provider.dart';
import '../../../../data/models/inventario_agrupado_model.dart';
import '../../../../core/constants/app_colors.dart';

class TransferirDialog extends StatefulWidget {
  final int areaId;
  const TransferirDialog({super.key, required this.areaId});

  @override
  State<TransferirDialog> createState() => _TransferirDialogState();
}

class _TransferirDialogState extends State<TransferirDialog> {
  final _formKey = GlobalKey<FormState>();
  final _cantCtrl = TextEditingController();
  final _motivoCtrl = TextEditingController();

  InventarioAgrupadoModel? _eppSel;
  DetalleTallaDTO? _tallaSel;

  Key _autocompleteKey = UniqueKey();

  @override
  void dispose() {
    _cantCtrl.dispose();
    _motivoCtrl.dispose();
    super.dispose();
  }

  void _onEppSeleccionado(InventarioAgrupadoModel epp) {
    setState(() {
      _eppSel = epp;
      if (epp.detallesPorTalla.length == 1) {
        _tallaSel = epp.detallesPorTalla.first;
      } else {
        _tallaSel = null;
      }
    });
  }

  void _limpiarSeleccion() {
    setState(() {
      _eppSel = null;
      _tallaSel = null;
      _autocompleteKey = UniqueKey();
    });
  }

  Future<void> _transferir() async {
    if (!_formKey.currentState!.validate()) return;
    if (_eppSel == null) return;

    if (_eppSel!.detallesPorTalla.isNotEmpty && _tallaSel == null) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
        content: Text('Selecciona una talla para este EPP'),
        backgroundColor: AppColors.error,
        behavior: SnackBarBehavior.floating,
      ));
      return;
    }

    final provider = context.read<AreasProvider>();
    final ok = await provider.transferirStock(
      inventarioCentralId: _eppSel!.eppId,
      areaId: widget.areaId,
      cantidad: int.parse(_cantCtrl.text.trim()),
      tallaId: _tallaSel?.tallaId,
      motivo: _motivoCtrl.text.trim(),
    );

    if (!mounted) return;
    Navigator.pop(context);
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(
      content: Text(ok
          ? provider.successMessage ?? 'Transferencia exitosa'
          : provider.errorMessage ?? 'Error'),
      backgroundColor: ok ? AppColors.success : AppColors.error,
      behavior: SnackBarBehavior.floating,
    ));
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Container(
        constraints: const BoxConstraints(maxWidth: 500),
        padding: const EdgeInsets.all(24),
        child: Form(
          key: _formKey,
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(children: [
                  const Icon(Icons.swap_horiz, color: AppColors.primary),
                  const SizedBox(width: 10),
                  const Expanded(
                    child: Text('Transferir Stock al Área',
                        style: TextStyle(
                            fontSize: 18, fontWeight: FontWeight.bold)),
                  ),
                  IconButton(
                      icon: const Icon(Icons.close),
                      onPressed: () => Navigator.pop(context)),
                ]),
                const SizedBox(height: 16),

                _EppSelector(
                  key: _autocompleteKey,
                  eppSeleccionado: _eppSel,
                  onSeleccionar: _onEppSeleccionado,
                  onLimpiar: _limpiarSeleccion,
                ),
                const SizedBox(height: 14),

                if (_eppSel != null && _eppSel!.detallesPorTalla.isNotEmpty) ...[
                  _TallaSelector(
                    detalles: _eppSel!.detallesPorTalla,
                    tallaSeleccionada: _tallaSel,
                    onSeleccionar: (t) => setState(() => _tallaSel = t),
                  ),
                  const SizedBox(height: 14),
                ],

                if (_eppSel != null) ...[
                  _StockInfo(epp: _eppSel!, tallaSel: _tallaSel),
                  const SizedBox(height: 14),
                ],

                TextFormField(
                  decoration: InputDecoration(
                    labelText: 'Cantidad *',
                    border: const OutlineInputBorder(),
                    prefixIcon: const Icon(Icons.numbers_outlined),
                    helperText: _getMaxCantidad(),
                  ),
                  controller: _cantCtrl,
                  keyboardType: TextInputType.number,
                  validator: (v) {
                    if (v == null || v.isEmpty) return 'Requerido';
                    final n = int.tryParse(v);
                    if (n == null || n <= 0) return 'Debe ser > 0';
                    final max = _getMaxCantidadInt();
                    if (max != null && n > max) {
                      return 'Máximo disponible: $max';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 14),

                TextFormField(
                  controller: _motivoCtrl,
                  decoration: const InputDecoration(
                    labelText: 'Motivo *',
                    hintText: 'Ej: Dotación mensual',
                    border: OutlineInputBorder(),
                    prefixIcon: Icon(Icons.notes_outlined),
                  ),
                  maxLines: 2,
                  validator: (v) =>
                      (v == null || v.trim().isEmpty) ? 'Requerido' : null,
                ),
                const SizedBox(height: 22),

                Row(mainAxisAlignment: MainAxisAlignment.end, children: [
                  TextButton(
                      onPressed: () => Navigator.pop(context),
                      child: const Text('Cancelar')),
                  const SizedBox(width: 12),
                  FilledButton.icon(
                    onPressed: _eppSel != null ? _transferir : null,
                    icon: const Icon(Icons.swap_horiz),
                    label: const Text('Transferir'),
                    style: FilledButton.styleFrom(
                        backgroundColor: AppColors.primary),
                  ),
                ]),
              ],
            ),
          ),
        ),
      ),
    );
  }

  String? _getMaxCantidad() {
    final max = _getMaxCantidadInt();
    if (max == null) return null;
    return 'Stock disponible: $max unidades';
  }

  int? _getMaxCantidadInt() {
    if (_eppSel == null) return null;
    if (_tallaSel != null) {
      return _tallaSel!.cantidadActual;
    }
    if (_eppSel!.detallesPorTalla.isEmpty) {
      return _eppSel!.totalCantidad;
    }
    return null;
  }
}

class _EppSelector extends StatelessWidget {
  final InventarioAgrupadoModel? eppSeleccionado;
  final ValueChanged<InventarioAgrupadoModel> onSeleccionar;
  final VoidCallback onLimpiar;

  const _EppSelector({
    super.key,
    required this.eppSeleccionado,
    required this.onSeleccionar,
    required this.onLimpiar,
  });

  @override
  Widget build(BuildContext context) {
    return Consumer<InventarioProvider>(
      builder: (_, invProvider, __) {
        final epps = invProvider.agrupado
            .where((e) => e.totalCantidad > 0)
            .toList();

        if (invProvider.isLoadingAgrupado && epps.isEmpty) {
          return const SizedBox(
            height: 48,
            child: Center(
                child: SizedBox(
                    width: 20,
                    height: 20,
                    child: CircularProgressIndicator(strokeWidth: 2))),
          );
        }

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(children: [
              Expanded(
                child: Autocomplete<InventarioAgrupadoModel>(
                  displayStringForOption: (e) => e.eppNombre,
                  optionsBuilder: (v) => v.text.isEmpty
                      ? epps
                      : epps.where((e) => e.eppNombre
                          .toLowerCase()
                          .contains(v.text.toLowerCase())),
                  onSelected: onSeleccionar,
                  fieldViewBuilder: (_, ctrl, focus, _sub) =>
                      TextFormField(
                    controller: ctrl,
                    focusNode: focus,
                    decoration: InputDecoration(
                      labelText: 'EPP del inventario central *',
                      hintText: 'Buscar por nombre…',
                      border: const OutlineInputBorder(),
                      prefixIcon: const Icon(Icons.security_outlined),
                      suffixIcon: eppSeleccionado != null
                          ? const Icon(Icons.check_circle,
                              color: Colors.green, size: 18)
                          : null,
                    ),
                    validator: (v) {
                      if (v == null || v.isEmpty) return 'Selecciona un EPP';
                      if (eppSeleccionado == null) {
                        return 'Selecciona de la lista';
                      }
                      return null;
                    },
                  ),
                  optionsViewBuilder: (context, onSel, opts) {
                    return Align(
                      alignment: Alignment.topLeft,
                      child: Material(
                        elevation: 4,
                        borderRadius: BorderRadius.circular(8),
                        child: ConstrainedBox(
                          constraints: const BoxConstraints(
                              maxHeight: 220, maxWidth: 440),
                          child: ListView.builder(
                            padding: EdgeInsets.zero,
                            shrinkWrap: true,
                            itemCount: opts.length,
                            itemBuilder: (_, i) {
                              final epp = opts.elementAt(i);
                              return ListTile(
                                dense: true,
                                leading: const Icon(Icons.security,
                                    size: 18, color: AppColors.primary),
                                title: Text(epp.eppNombre,
                                    style: const TextStyle(fontSize: 13)),
                                subtitle: Text(
                                  'Stock: ${epp.totalCantidad}'
                                  '${epp.detallesPorTalla.isNotEmpty ? ' · ${epp.detallesPorTalla.length} talla(s)' : ''}',
                                  style: TextStyle(
                                      fontSize: 11,
                                      color: Colors.grey[600]),
                                ),
                                onTap: () => onSel(epp),
                              );
                            },
                          ),
                        ),
                      ),
                    );
                  },
                ),
              ),
              if (eppSeleccionado != null) ...[
                const SizedBox(width: 8),
                IconButton(
                  icon: const Icon(Icons.close, size: 18),
                  tooltip: 'Limpiar',
                  onPressed: onLimpiar,
                  color: Colors.grey[600],
                ),
              ],
            ]),
          ],
        );
      },
    );
  }
}

class _TallaSelector extends StatelessWidget {
  final List<DetalleTallaDTO> detalles;
  final DetalleTallaDTO? tallaSeleccionada;
  final ValueChanged<DetalleTallaDTO?> onSeleccionar;

  const _TallaSelector({
    required this.detalles,
    required this.tallaSeleccionada,
    required this.onSeleccionar,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.indigo.withOpacity(0.04),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(
          color: tallaSeleccionada == null
              ? Colors.orange.withOpacity(0.5)
              : Colors.indigo.withOpacity(0.3),
          width: 1.5,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(children: [
            const Icon(Icons.straighten_outlined,
                size: 16, color: Colors.indigo),
            const SizedBox(width: 6),
            const Text('Talla *',
                style: TextStyle(
                    fontWeight: FontWeight.w600,
                    fontSize: 13,
                    color: Colors.indigo)),
            const SizedBox(width: 6),
            if (tallaSeleccionada == null)
              const Text('(selecciona una talla)',
                  style: TextStyle(fontSize: 11, color: Colors.orange))
            else
              Text('— ${tallaSeleccionada!.tallaDisplay} ✓',
                  style: const TextStyle(
                      fontSize: 11,
                      color: Colors.green,
                      fontWeight: FontWeight.w500)),
          ]),
          const SizedBox(height: 10),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: detalles.map((detalle) {
              final sel = tallaSeleccionada?.tallaId == detalle.tallaId &&
                  tallaSeleccionada?.inventarioId == detalle.inventarioId;
              return GestureDetector(
                onTap: () => onSeleccionar(sel ? null : detalle),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 180),
                  padding: const EdgeInsets.symmetric(
                      horizontal: 12, vertical: 8),
                  decoration: BoxDecoration(
                    color: sel ? Colors.indigo : Colors.white,
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(
                      color: sel ? Colors.indigo : Colors.grey.shade300,
                      width: sel ? 2 : 1,
                    ),
                  ),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        detalle.tallaDisplay,
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 13,
                          color: sel ? Colors.white : Colors.black87,
                        ),
                      ),
                      Text(
                        '${detalle.cantidadActual} uds.',
                        style: TextStyle(
                          fontSize: 10,
                          color: sel
                              ? Colors.white.withOpacity(0.85)
                              : Colors.grey[600],
                        ),
                      ),
                    ],
                  ),
                ),
              );
            }).toList(),
          ),
        ],
      ),
    );
  }
}

class _StockInfo extends StatelessWidget {
  final InventarioAgrupadoModel epp;
  final DetalleTallaDTO? tallaSel;

  const _StockInfo({required this.epp, required this.tallaSel});

  @override
  Widget build(BuildContext context) {
    final int? stockDisp = tallaSel != null
        ? tallaSel!.cantidadActual
        : epp.detallesPorTalla.isEmpty
            ? epp.totalCantidad
            : null;

    if (stockDisp == null) return const SizedBox.shrink();

    final color =
        stockDisp > 0 ? AppColors.success : AppColors.error;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: color.withOpacity(0.06),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: color.withOpacity(0.3)),
      ),
      child: Row(children: [
        Icon(Icons.inventory_2_outlined, size: 16, color: color),
        const SizedBox(width: 8),
        Text(
          'Stock disponible: $stockDisp unidades',
          style: TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w600,
              color: color),
        ),
        if (epp.proveedor != null) ...[
          const SizedBox(width: 12),
          Text(
            epp.proveedor!,
            style: TextStyle(fontSize: 11, color: Colors.grey[600]),
          ),
        ],
      ]),
    );
  }
}
