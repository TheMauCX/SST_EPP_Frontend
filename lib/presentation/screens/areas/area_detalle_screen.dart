// ============================================================
// area_detalle_screen.dart  —  Sprint 5 (fix transferencia)
//
// CAMBIOS en _TransferirDialog:
//   • Se añade selector de EPP del inventario central (Autocomplete
//     sobre InventarioAgrupadoModel cargado desde InventarioProvider).
//   • Al seleccionar un EPP con múltiples tallas, aparece el selector
//     de talla (igual que en registrar_entrega_screen.dart).
//   • Si el EPP solo tiene una talla, se pre-selecciona automáticamente.
//   • El tallaId se deriva del registro seleccionado, igual que en
//     el flujo de entregas.
// ============================================================

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/areas_provider.dart';
import '../../providers/auth_provider.dart';
import '../../providers/inventario_provider.dart';
import '../../../data/models/area_model.dart';
import '../../../data/models/inventario_agrupado_model.dart';
import '../../../data/models/trabajador_model.dart';
import '../../../core/constants/app_colors.dart';
import 'widgets/registrar_trabajador_dialog.dart';
import '../../widgets/pagination_bar.dart';
import 'inventario_area_detalle_tallas_screen.dart';

class AreaDetalleScreen extends StatefulWidget {
  final int areaId;
  const AreaDetalleScreen({super.key, required this.areaId});

  @override
  State<AreaDetalleScreen> createState() => _AreaDetalleScreenState();
}

class _AreaDetalleScreenState extends State<AreaDetalleScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<AreasProvider>().seleccionarArea(widget.areaId);
      // Cargar inventario central para el diálogo de transferencia
      context.read<InventarioProvider>().cargarAgrupado(tamanio: 200);
    });
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Consumer<AreasProvider>(
        builder: (_, provider, __) {
          if (provider.isLoadingDetalle) {
            return const Center(child: CircularProgressIndicator());
          }
          if (provider.errorMessage != null) {
            return _ErrorView(
              message: provider.errorMessage!,
              onRetry: () => provider.seleccionarArea(widget.areaId),
            );
          }
          final area = provider.areaSeleccionada;
          if (area == null) {
            return const Center(child: Text('Área no encontrada'));
          }
          return NestedScrollView(
            headerSliverBuilder: (_, innerBoxIsScrolled) => [
              SliverAppBar(
                title: const Text('Detalle del Área'),
                pinned: true,
                floating: true,
                forceElevated: innerBoxIsScrolled,
                actions: [
                  IconButton(
                    icon: const Icon(Icons.refresh),
                    onPressed: () => provider.seleccionarArea(widget.areaId),
                  ),
                ],
                bottom: TabBar(
                  controller: _tabController,
                  tabs: const [
                    Tab(icon: Icon(Icons.inventory_2), text: 'Inventario'),
                    Tab(icon: Icon(Icons.people), text: 'Trabajadores'),
                  ],
                ),
              ),
              SliverToBoxAdapter(
                child: Column(children: [
                  _AreaHeader(area: area),
                  _AreaStats(provider: provider),
                  const Divider(height: 1),
                ]),
              ),
            ],
            body: TabBarView(
              controller: _tabController,
              children: [
                _InventarioAgrupadoTab(
                    areaId: widget.areaId, provider: provider),
                _TrabajadoresTab(
                    areaId: widget.areaId, provider: provider),
              ],
            ),
          );
        },
      ),
    );
  }
}

// ── Header ─────────────────────────────────────────────────────────────────

class _AreaHeader extends StatelessWidget {
  final AreaModel area;
  const _AreaHeader({required this.area});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [AppColors.primary, AppColors.primary.withOpacity(0.7)],
        ),
      ),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(area.nombreArea,
            style: const TextStyle(
                fontSize: 24, fontWeight: FontWeight.bold, color: Colors.white)),
        if (area.codigoArea != null) ...[
          const SizedBox(height: 4),
          Text('Código: ${area.codigoArea}',
              style:
                  TextStyle(fontSize: 13, color: Colors.white.withOpacity(0.9))),
        ],
        if (area.ubicacion != null) ...[
          const SizedBox(height: 6),
          Row(children: [
            const Icon(Icons.location_on_outlined,
                color: Colors.white, size: 16),
            const SizedBox(width: 4),
            Text(area.ubicacion!,
                style: TextStyle(
                    fontSize: 13, color: Colors.white.withOpacity(0.9))),
          ]),
        ],
        if (area.nombreResponsable != null) ...[
          const SizedBox(height: 8),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.2),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Row(mainAxisSize: MainAxisSize.min, children: [
              const Icon(Icons.person, color: Colors.white, size: 14),
              const SizedBox(width: 6),
              Text('Responsable: ${area.nombreResponsable}',
                  style: const TextStyle(fontSize: 12, color: Colors.white)),
            ]),
          ),
        ],
      ]),
    );
  }
}

// ── Stats ──────────────────────────────────────────────────────────────────

class _AreaStats extends StatelessWidget {
  final AreasProvider provider;
  const _AreaStats({required this.provider});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      color: Colors.grey[50],
      child: Row(children: [
        Expanded(child: _Chip(Icons.people, 'Trabajadores',
            '${provider.totalTrabajadores}', AppColors.info)),
        const SizedBox(width: 12),
        Expanded(child: _Chip(Icons.inventory_2, 'EPPs en área',
            '${provider.totalEppsArea}', AppColors.success)),
        const SizedBox(width: 12),
        Expanded(child: _Chip(Icons.warning_amber, 'Stock bajo',
            '${provider.eppsStockBajo}',
            provider.eppsStockBajo > 0 ? AppColors.error : AppColors.disabled)),
      ]),
    );
  }
}

class _Chip extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;
  final Color color;
  const _Chip(this.icon, this.label, this.value, this.color);

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: color.withOpacity(0.08),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: color.withOpacity(0.3)),
      ),
      child: Column(children: [
        Icon(icon, color: color, size: 20),
        const SizedBox(height: 4),
        Text(value,
            style: TextStyle(
                fontSize: 17, fontWeight: FontWeight.bold, color: color)),
        Text(label,
            style: const TextStyle(fontSize: 10, color: Colors.grey),
            textAlign: TextAlign.center),
      ]),
    );
  }
}

// ── Tab inventario AGRUPADO ────────────────────────────────────────────────

class _InventarioAgrupadoTab extends StatefulWidget {
  final int areaId;
  final AreasProvider provider;

  const _InventarioAgrupadoTab({
    required this.areaId,
    required this.provider,
  });

  @override
  State<_InventarioAgrupadoTab> createState() => _InventarioAgrupadoTabState();
}

class _InventarioAgrupadoTabState extends State<_InventarioAgrupadoTab> {
  int _pagina = 0;
  int _totalPaginas = 1;
  int _totalElementos = 0;
  int _tamanio = 10;
  bool _loading = false;
  String? _error;

  List<InventarioAreaAgrupadoModel> _items = [];

  @override
  void initState() {
    super.initState();
    _cargar();
  }

  Future<void> _cargar({int? pagina, int? tamanio}) async {
    final p = pagina ?? _pagina;
    final t = tamanio ?? _tamanio;
    if (!mounted) return;
    setState(() {
      _loading = true;
      _error = null;
      _pagina = p;
      _tamanio = t;
    });

    try {
      final result = await context
          .read<AreasProvider>()
          .cargarInventarioAgrupadoPorArea(
              areaId: widget.areaId, pagina: p, tamanio: t);

      if (!mounted) return;
      setState(() {
        _items = result.contenido;
        _totalPaginas = result.totalPaginas;
        _totalElementos = result.totalElementos;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() => _error = e.toString().replaceAll('Exception: ', ''));
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  void _mostrarTransferir(BuildContext context) {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (_) => _TransferirDialog(areaId: widget.areaId),
    ).then((_) {
      _cargar();
      // Recargar inventario central para actualizar cantidades disponibles
      context.read<InventarioProvider>().cargarAgrupado(tamanio: 200);
    });
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
            child: SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed: () => _mostrarTransferir(context),
                icon: const Icon(Icons.swap_horiz),
                label: const Text('Transferir Stock desde Central'),
                style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primary,
                    foregroundColor: Colors.white),
              ),
            )),

        Expanded(
          child: _loading && _items.isEmpty
              ? const Center(child: CircularProgressIndicator())
              : _error != null && _items.isEmpty
                  ? _ErrorView(
                      message: _error!,
                      onRetry: () => _cargar(),
                    )
                  : _items.isEmpty
                      ? const _EmptyInv()
                      : ListView.builder(
                          padding: const EdgeInsets.fromLTRB(16, 8, 16, 4),
                          itemCount: _items.length,
                          itemBuilder: (_, i) => _InvAgrupadoCard(
                            item: _items[i],
                            onDetalle: () => Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) => InventarioAreaDetalleTallasScreen(
                                    item: _items[i]),
                              ),
                            ),
                          ),
                        ),
        ),

        PaginationBar(
          paginaActual: _pagina,
          totalPaginas: _totalPaginas,
          totalElementos: _totalElementos,
          tamanioPagina: _tamanio,
          isLoading: _loading,
          onPaginaCambia: (p) => _cargar(pagina: p),
          onTamanioCambia: (t) => _cargar(tamanio: t, pagina: 0),
          tamanosDisponibles: const [5, 10, 20],
        ),
      ],
    );
  }
}

// ── Tarjeta de inventario agrupado ────────────────────────────

class _InvAgrupadoCard extends StatelessWidget {
  final InventarioAreaAgrupadoModel item;
  final VoidCallback onDetalle;

  const _InvAgrupadoCard({required this.item, required this.onDetalle});

  Color get _stockColor =>
      (item.necesitaReposicion == true) ? AppColors.error : AppColors.success;

  @override
  Widget build(BuildContext context) {
    final esConsumible = item.tipoUso?.toString() == 'CONSUMIBLE';

    return Card(
      elevation: 1,
      margin: const EdgeInsets.only(bottom: 10),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(10),
        side: BorderSide(
            color: item.necesitaReposicion == true
                ? Colors.orangeAccent
                : Colors.grey.shade200,
            width: item.necesitaReposicion == true ? 1.5 : 1),
      ),
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    item.eppNombre,
                    style: const TextStyle(
                        fontWeight: FontWeight.bold, fontSize: 15),
                  ),
                ),
                Text(
                  '${item.totalCantidad}',
                  style: TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                      color: _stockColor),
                ),
              ],
            ),
            const SizedBox(height: 6),
            Wrap(
              spacing: 6, runSpacing: 4,
              children: [
                _Tag(esConsumible ? 'CONSUMIBLE' : 'DURADERO',
                    esConsumible ? AppColors.secondary : AppColors.info),
                if (item.detallesPorTalla.isNotEmpty)
                  _Tag('${item.detallesPorTalla.length} talla(s)', Colors.indigo),
                if (item.necesitaReposicion == true)
                  _Tag('STOCK BAJO', AppColors.error),
              ],
            ),
            const Divider(height: 14),
            Row(
              children: [
                Expanded(
                  child: Wrap(
                    spacing: 6, runSpacing: 6,
                    children: item.detallesPorTalla.map((d) {
                      return Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 8, vertical: 4),
                        decoration: BoxDecoration(
                          color: AppColors.info.withOpacity(0.08),
                          borderRadius: BorderRadius.circular(6),
                          border: Border.all(
                              color: AppColors.info.withOpacity(0.3)),
                        ),
                        child: Text(
                          '${d.tallaNombre ?? "Sin talla"}: ${d.cantidadActual}',
                          style: const TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.bold,
                              color: AppColors.info),
                        ),
                      );
                    }).toList(),
                  ),
                ),
                const SizedBox(width: 8),
                TextButton.icon(
                  onPressed: onDetalle,
                  icon: const Icon(Icons.open_in_new, size: 14),
                  label: const Text('Detalle', style: TextStyle(fontSize: 12)),
                  style: TextButton.styleFrom(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 8, vertical: 4),
                    foregroundColor: AppColors.primary,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _Tag extends StatelessWidget {
  final String label;
  final Color color;
  const _Tag(this.label, this.color);

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
      decoration: BoxDecoration(
          color: color.withOpacity(0.08),
          borderRadius: BorderRadius.circular(4)),
      child: Text(label,
          style: TextStyle(
              fontSize: 10, fontWeight: FontWeight.bold, color: color)),
    );
  }
}

// ── Tab trabajadores ───────────────────────────────────────────────────────

class _TrabajadoresTab extends StatelessWidget {
  final int areaId;
  final AreasProvider provider;

  const _TrabajadoresTab({required this.areaId, required this.provider});

  @override
  Widget build(BuildContext context) {
    return Column(children: [
      Padding(
        padding: const EdgeInsets.all(16),
        child: SizedBox(
          width: double.infinity,
          child: ElevatedButton.icon(
            onPressed: () => _mostrarRegistro(context),
            icon: const Icon(Icons.person_add_alt_1),
            label: const Text('Agregar Trabajador'),
            style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.info, foregroundColor: Colors.white),
          ),
        ),
      ),
      Expanded(
        child: provider.trabajadores.isEmpty
            ? const _EmptyWorkers()
            : ListView.builder(
                padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                itemCount: provider.trabajadores.length,
                itemBuilder: (_, i) => _TrabajadorCard(
                  trabajador: provider.trabajadores[i],
                ),
              ),
      ),
    ]);
  }

  Future<void> _mostrarRegistro(BuildContext context) async {
    final ok = await showDialog<bool>(
      context: context,
      barrierDismissible: false,
      builder: (_) => RegistrarTrabajadorDialog(areaId: areaId),
    );
    if (ok == true && context.mounted) {
      context.read<AreasProvider>().seleccionarArea(areaId);
    }
  }
}

// ── Tarjeta de trabajador ─────────────────────────────────────

class _TrabajadorCard extends StatelessWidget {
  final TrabajadorModel trabajador;
  const _TrabajadorCard({required this.trabajador});

  Color get _estadoColor {
    switch (trabajador.estado) {
      case 'ACTIVO': return AppColors.success;
      case 'SUSPENDIDO': return AppColors.warning;
      default: return AppColors.disabled;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 10),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        child: Row(children: [
          CircleAvatar(
            backgroundColor: AppColors.info.withOpacity(0.1),
            child: Text(
              trabajador.iniciales,
              style: const TextStyle(
                  color: AppColors.info, fontWeight: FontWeight.bold),
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Row(children: [
                Expanded(
                  child: Text(trabajador.nombreCompleto,
                      style: const TextStyle(fontWeight: FontWeight.w600)),
                ),
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
                  decoration: BoxDecoration(
                    color: _estadoColor.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Text(
                    trabajador.estado,
                    style: TextStyle(
                        fontSize: 10,
                        fontWeight: FontWeight.bold,
                        color: _estadoColor),
                  ),
                ),
              ]),
              const SizedBox(height: 3),
              Text('DNI: ${trabajador.dni}',
                  style: TextStyle(fontSize: 12, color: Colors.grey[600])),
              if (trabajador.cargo != null)
                Text(trabajador.cargo!,
                    style: TextStyle(fontSize: 12, color: Colors.grey[500])),
            ]),
          ),
          const SizedBox(width: 8),
          Row(mainAxisSize: MainAxisSize.min, children: [
            _ActionBtn(
              icon: Icons.add_task,
              tooltip: 'Registrar Entrega de EPPs',
              color: AppColors.primary,
              onTap: () => Navigator.pushNamed(
                context,
                '/registrar-entrega',
                arguments: trabajador,
              ),
            ),
            _ActionBtn(
              icon: Icons.badge_outlined,
              tooltip: 'Ver Ficha del Trabajador',
              color: Colors.teal,
              onTap: () => Navigator.pushNamed(
                context,
                '/ficha-trabajador',
                arguments: trabajador,
              ),
            ),
            _ActionBtn(
              icon: Icons.edit_outlined,
              tooltip: 'Editar Trabajador',
              color: Colors.blueGrey,
              onTap: () => showDialog(
                context: context,
                barrierDismissible: false,
                builder: (_) => RegistrarTrabajadorDialog(
                  areaId: trabajador.areaId,
                  trabajadorAEditar: trabajador,
                ),
              ),
            ),
          ]),
        ]),
      ),
    );
  }
}

class _ActionBtn extends StatelessWidget {
  final IconData icon;
  final String tooltip;
  final Color color;
  final VoidCallback onTap;

  const _ActionBtn({
    required this.icon,
    required this.tooltip,
    required this.color,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: tooltip,
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(8),
          child: Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: color.withOpacity(0.08),
              borderRadius: BorderRadius.circular(8),
            ),
            margin: const EdgeInsets.only(left: 4),
            child: Icon(icon, size: 18, color: color),
          ),
        ),
      ),
    );
  }
}

// ── Diálogo de transferencia (con selector de EPP y talla) ────────────────

class _TransferirDialog extends StatefulWidget {
  final int areaId;
  const _TransferirDialog({required this.areaId});

  @override
  State<_TransferirDialog> createState() => _TransferirDialogState();
}

class _TransferirDialogState extends State<_TransferirDialog> {
  final _formKey = GlobalKey<FormState>();
  final _cantCtrl = TextEditingController();
  final _motivoCtrl = TextEditingController();

  // EPP seleccionado del inventario central
  InventarioAgrupadoModel? _eppSel;
  // Talla seleccionada (null si el EPP no tiene tallas)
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
      // Si solo hay una talla, pre-seleccionar automáticamente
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

    // Si el EPP tiene tallas, debe seleccionarse una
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
                // ── Cabecera ──────────────────────────────────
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

                // ── Selector de EPP ───────────────────────────
                _EppSelector(
                  key: _autocompleteKey,
                  eppSeleccionado: _eppSel,
                  onSeleccionar: _onEppSeleccionado,
                  onLimpiar: _limpiarSeleccion,
                ),
                const SizedBox(height: 14),

                // ── Selector de talla (si el EPP la tiene) ────
                if (_eppSel != null &&
                    _eppSel!.detallesPorTalla.isNotEmpty) ...[
                  _TallaSelector(
                    detalles: _eppSel!.detallesPorTalla,
                    tallaSeleccionada: _tallaSel,
                    onSeleccionar: (t) =>
                        setState(() => _tallaSel = t),
                  ),
                  const SizedBox(height: 14),
                ],

                // ── Stock disponible informativo ──────────────
                if (_eppSel != null) ...[
                  _StockInfo(
                    epp: _eppSel!,
                    tallaSel: _tallaSel,
                  ),
                  const SizedBox(height: 14),
                ],

                // ── Cantidad ──────────────────────────────────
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

                // ── Motivo ────────────────────────────────────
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

                // ── Acciones ──────────────────────────────────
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
    return null; // Hay tallas pero ninguna seleccionada aún
  }
}

// ── Sub-widget: Selector de EPP ───────────────────────────────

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

// ── Sub-widget: Selector de talla ─────────────────────────────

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

// ── Sub-widget: Info de stock disponible ──────────────────────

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

// ── Empty states ───────────────────────────────────────────────────────────

class _EmptyInv extends StatelessWidget {
  const _EmptyInv();

  @override
  Widget build(BuildContext context) => Center(
        child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
          Icon(Icons.inventory_2_outlined, size: 64, color: Colors.grey[400]),
          const SizedBox(height: 16),
          Text('Sin EPPs en esta área',
              style: TextStyle(fontSize: 16, color: Colors.grey[600])),
          const SizedBox(height: 8),
          Text('Transfiere stock desde el inventario central',
              style: TextStyle(fontSize: 13, color: Colors.grey[500])),
        ]),
      );
}

class _EmptyWorkers extends StatelessWidget {
  const _EmptyWorkers();

  @override
  Widget build(BuildContext context) => Center(
        child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
          Icon(Icons.person_off_outlined, size: 64, color: Colors.grey[400]),
          const SizedBox(height: 16),
          Text('No hay trabajadores en esta área',
              style: TextStyle(fontSize: 16, color: Colors.grey[600])),
        ]),
      );
}

class _ErrorView extends StatelessWidget {
  final String message;
  final VoidCallback onRetry;

  const _ErrorView({required this.message, required this.onRetry});

  @override
  Widget build(BuildContext context) => Center(
        child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
          Icon(Icons.error_outline, size: 64, color: Colors.grey[400]),
          const SizedBox(height: 16),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 32),
            child: Text(message,
                style: TextStyle(color: Colors.grey[600], fontSize: 14),
                textAlign: TextAlign.center),
          ),
          const SizedBox(height: 24),
          ElevatedButton.icon(
              onPressed: onRetry,
              icon: const Icon(Icons.refresh),
              label: const Text('Reintentar')),
        ]),
      );
}

// ── Modelos locales para agrupado de área ──────────────────────

class InventarioAreaAgrupadoModel {
  final int eppId;
  final String eppNombre;
  final dynamic tipoUso;
  final int areaId;
  final String areaNombre;
  final int totalCantidad;
  final int? cantidadMinima;
  final bool? necesitaReposicion;
  final List<_DetalleTallaArea> detallesPorTalla;

  const InventarioAreaAgrupadoModel({
    required this.eppId,
    required this.eppNombre,
    this.tipoUso,
    required this.areaId,
    required this.areaNombre,
    required this.totalCantidad,
    this.cantidadMinima,
    this.necesitaReposicion,
    this.detallesPorTalla = const [],
  });

  factory InventarioAreaAgrupadoModel.fromJson(Map<String, dynamic> json) {
    final detalles = (json['detallesPorTalla'] as List<dynamic>? ?? [])
        .map((d) => _DetalleTallaArea.fromJson(d as Map<String, dynamic>))
        .toList();
    return InventarioAreaAgrupadoModel(
      eppId: json['eppId'] ?? 0,
      eppNombre: json['eppNombre'] ?? '',
      tipoUso: json['tipoUso'],
      areaId: json['areaId'] ?? 0,
      areaNombre: json['areaNombre'] ?? '',
      totalCantidad: json['totalCantidad'] ?? 0,
      cantidadMinima: json['cantidadMinima'],
      necesitaReposicion: json['necesitaReposicion'],
      detallesPorTalla: detalles,
    );
  }
}

class _DetalleTallaArea {
  final int? inventarioAreaId;
  final int? tallaId;
  final String? tallaNombre;
  final int cantidadActual;
  final String? estadoNombre;

  const _DetalleTallaArea({
    this.inventarioAreaId,
    this.tallaId,
    this.tallaNombre,
    required this.cantidadActual,
    this.estadoNombre,
  });

  factory _DetalleTallaArea.fromJson(Map<String, dynamic> json) =>
      _DetalleTallaArea(
        inventarioAreaId: json['inventarioAreaId'],
        tallaId: json['tallaId'],
        tallaNombre: json['tallaNombre'],
        cantidadActual: json['cantidadActual'] ?? 0,
        estadoNombre: json['estadoNombre'],
      );
}

class InventarioAreaAgrupadoPaginado {
  final List<InventarioAreaAgrupadoModel> contenido;
  final int paginaActual;
  final int totalPaginas;
  final int totalElementos;
  final int tamanioPagina;

  const InventarioAreaAgrupadoPaginado({
    required this.contenido,
    required this.paginaActual,
    required this.totalPaginas,
    required this.totalElementos,
    required this.tamanioPagina,
  });
}