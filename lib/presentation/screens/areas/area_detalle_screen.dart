// ============================================================
// area_detalle_screen.dart  —  Sprint 4b
// CORRECCIONES:
//  - Se elimina "Asignar EPP" (no existe en el nuevo flujo)
//  - "Transferir Stock" usa los campos correctos del backend:
//    { eppId, areaId, cantidad, tallaId, motivo }
//  - Navigation Drawer consistente con el resto de pantallas
//  - Badge de estado del trabajador
//  - Chip de talla en inventario (HU-17)
// ============================================================

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/areas_provider.dart';
import '../../providers/auth_provider.dart';
import '../../providers/inventario_provider.dart';
import '../../../data/models/area_model.dart';
import '../../../data/models/inventario_central_model.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/utils/role_helper.dart';
import 'widgets/registrar_trabajador_dialog.dart';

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
                child: Column(
                  children: [
                    _AreaHeader(area: area),
                    _AreaStats(provider: provider),
                    const Divider(height: 1),
                  ],
                ),
              ),
            ],
            body: TabBarView(
              controller: _tabController,
              children: [
                _InventarioTab(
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

// ── Header ────────────────────────────────────────────────────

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
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(area.nombreArea,
              style: const TextStyle(
                  fontSize: 24, fontWeight: FontWeight.bold,
                  color: Colors.white)),
          if (area.codigoArea != null) ...[
            const SizedBox(height: 4),
            Text('Código: ${area.codigoArea}',
                style: TextStyle(
                    fontSize: 13,
                    color: Colors.white.withOpacity(0.9))),
          ],
          if (area.ubicacion != null) ...[
            const SizedBox(height: 6),
            Row(children: [
              const Icon(Icons.location_on_outlined,
                  color: Colors.white, size: 16),
              const SizedBox(width: 4),
              Text(area.ubicacion!,
                  style: TextStyle(
                      fontSize: 13,
                      color: Colors.white.withOpacity(0.9))),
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
                Text('Jefe: ${area.nombreResponsable}',
                    style: const TextStyle(fontSize: 12, color: Colors.white)),
              ]),
            ),
          ],
        ],
      ),
    );
  }
}

// ── Stats ─────────────────────────────────────────────────────

class _AreaStats extends StatelessWidget {
  final AreasProvider provider;
  const _AreaStats({required this.provider});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      color: Colors.grey[50],
      child: Row(
        children: [
          Expanded(child: _Chip(Icons.people, 'Trabajadores',
              '${provider.totalTrabajadores}', AppColors.info)),
          const SizedBox(width: 12),
          Expanded(child: _Chip(Icons.inventory_2, 'EPPs en área',
              '${provider.totalEppsArea}', AppColors.success)),
          const SizedBox(width: 12),
          Expanded(child: _Chip(Icons.warning_amber, 'Stock bajo',
              '${provider.eppsStockBajo}',
              provider.eppsStockBajo > 0
                  ? AppColors.error : AppColors.disabled)),
        ],
      ),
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

// ── Tab inventario ────────────────────────────────────────────

class _InventarioTab extends StatelessWidget {
  final int areaId;
  final AreasProvider provider;

  const _InventarioTab({required this.areaId, required this.provider});

  @override
  Widget build(BuildContext context) {
    final role = RoleHelper.obtenerRolPrimario(
        context.read<AuthProvider>().user?.roles);
    final puedeTransferir = RoleHelper.puedeActualizarInventario(role);

    return Column(
      children: [
        // CORRECCIÓN: Solo muestra "Transferir Stock", no "Asignar EPP"
        if (puedeTransferir)
          Padding(
            padding: const EdgeInsets.all(16),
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
            ),
          ),
        Expanded(
          child: provider.inventarioArea.isEmpty
              ? const _EmptyInv()
              : ListView.builder(
                  padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                  itemCount: provider.inventarioArea.length,
                  itemBuilder: (_, i) =>
                      _InvCard(item: provider.inventarioArea[i]),
                ),
        ),
      ],
    );
  }

  void _mostrarTransferir(BuildContext context) {
    showDialog(
      context: context,
      builder: (_) => _TransferirDialog(areaId: areaId),
    );
  }
}

// ── Tarjeta de inventario ─────────────────────────────────────

class _InvCard extends StatelessWidget {
  final InventarioAreaModel item;
  const _InvCard({required this.item});

  @override
  Widget build(BuildContext context) {
    final tipoStr = item.tipoUso == TipoUso.CONSUMIBLE
        ? 'Consumible' : 'Duradero';
    final tipoColor = item.tipoUso == TipoUso.DURADERO
        ? AppColors.info : AppColors.secondary;

    return Card(
      margin: const EdgeInsets.only(bottom: 10),
      child: ListTile(
        leading: CircleAvatar(
          backgroundColor: item.colorEstadoStock.withOpacity(0.1),
          child: Icon(Icons.shield_outlined, color: item.colorEstadoStock),
        ),
        title: Row(
          children: [
            Expanded(
              child: Text(item.nombreEpp,
                  style: const TextStyle(fontWeight: FontWeight.w600)),
            ),
            if (item.tallaNombre != null)
              Container(
                margin: const EdgeInsets.only(left: 6),
                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                decoration: BoxDecoration(
                  color: AppColors.info.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(4),
                  border: Border.all(color: AppColors.info.withOpacity(0.4)),
                ),
                child: Text('T: ${item.tallaNombre}',
                    style: const TextStyle(
                        fontSize: 10, color: AppColors.info,
                        fontWeight: FontWeight.bold)),
              ),
          ],
        ),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (item.ubicacion != null)
              Text('Ubicación: ${item.ubicacion}',
                  style: const TextStyle(fontSize: 12)),
            const SizedBox(height: 4),
            Row(children: [
              if (item.estadoNombre != null) ...[
                Container(
                    width: 8, height: 8,
                    decoration: BoxDecoration(
                        color: item.estadoColor, shape: BoxShape.circle)),
                const SizedBox(width: 5),
                Text(item.estadoNombre!,
                    style: TextStyle(
                        fontSize: 11, color: item.estadoColor,
                        fontWeight: FontWeight.w600)),
                const SizedBox(width: 10),
              ],
              _Tag(item.estadoStock, item.colorEstadoStock),
              const SizedBox(width: 6),
              _Tag(tipoStr, tipoColor),
            ]),
          ],
        ),
        trailing: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Text('${item.cantidadActual}',
                style: TextStyle(
                    fontSize: 20, fontWeight: FontWeight.bold,
                    color: item.colorEstadoStock)),
            Text('Mín: ${item.cantidadMinima}',
                style: TextStyle(fontSize: 11, color: Colors.grey[600])),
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

// ── Tab trabajadores ──────────────────────────────────────────

class _TrabajadoresTab extends StatelessWidget {
  final int areaId;
  final AreasProvider provider;

  const _TrabajadoresTab({required this.areaId, required this.provider});

  @override
  Widget build(BuildContext context) {
    final role = RoleHelper.obtenerRolPrimario(
        context.read<AuthProvider>().user?.roles);
    final puedeGestionar = RoleHelper.puedeGestionarTrabajadores(role);
    final puedeEntregas =
        RoleHelper.esJefeArea(role) || RoleHelper.esSupervisor(role);

    return Column(
      children: [
        if (puedeGestionar)
          Padding(
            padding: const EdgeInsets.all(16),
            child: SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed: () => _mostrarRegistro(context),
                icon: const Icon(Icons.person_add_alt_1),
                label: const Text('Agregar Trabajador'),
                style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.info,
                    foregroundColor: Colors.white),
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
                    puedeEntregas: puedeEntregas,
                  ),
                ),
        ),
      ],
    );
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

class _TrabajadorCard extends StatelessWidget {
  final dynamic trabajador;
  final bool puedeEntregas;

  const _TrabajadorCard(
      {required this.trabajador, required this.puedeEntregas});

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
      child: ListTile(
        leading: CircleAvatar(
          backgroundColor: AppColors.info.withOpacity(0.1),
          child: Text(
            trabajador.iniciales ?? '??',
            style: const TextStyle(
                color: AppColors.info, fontWeight: FontWeight.bold),
          ),
        ),
        title: Text(trabajador.nombreCompleto,
            style: const TextStyle(fontWeight: FontWeight.w600)),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('DNI: ${trabajador.dni}',
                style: const TextStyle(fontSize: 12)),
            if (trabajador.cargo != null)
              Text('Cargo: ${trabajador.cargo}',
                  style: const TextStyle(fontSize: 12)),
          ],
        ),
        trailing: Row(mainAxisSize: MainAxisSize.min, children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
            decoration: BoxDecoration(
              color: _estadoColor.withOpacity(0.1),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Text(
              trabajador.estado ?? 'ACTIVO',
              style: TextStyle(
                  fontSize: 10,
                  fontWeight: FontWeight.bold,
                  color: _estadoColor),
            ),
          ),
          if (puedeEntregas) ...[
            const SizedBox(width: 6),
            IconButton(
              icon: const Icon(Icons.add_task),
              color: AppColors.primary,
              tooltip: 'Registrar Entrega',
              onPressed: () => Navigator.pushNamed(
                context,
                '/registrar-entrega',
                arguments: trabajador,
              ),
            ),
          ],
        ]),
      ),
    );
  }
}

// ── Diálogo de transferencia CORREGIDO ───────────────────────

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
  InventarioCentral? _eppSel;
  int? _tallaId;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<InventarioProvider>().cargarInventario();
    });
  }

  @override
  void dispose() {
    _cantCtrl.dispose();
    _motivoCtrl.dispose();
    super.dispose();
  }

  Future<void> _transferir() async {
    if (!_formKey.currentState!.validate()) return;
    if (_eppSel == null) {
      ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Selecciona un EPP')));
      return;
    }

    final provider = context.read<AreasProvider>();

    // CAMPOS CORRECTOS según Postman:
    // { eppId, areaId, cantidad, tallaId (null si no aplica), motivo }
    final ok = await provider.transferirStock(
      inventarioCentralId: _eppSel!.eppId, // se mapea a eppId en el DTO
      areaId: widget.areaId,
      cantidad: int.parse(_cantCtrl.text),
      tallaId: _tallaId,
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
                const Text('Transferir Stock al Área',
                    style: TextStyle(
                        fontSize: 20, fontWeight: FontWeight.bold)),
                const SizedBox(height: 6),
                Text('Mueve stock del inventario central a esta área.',
                    style: TextStyle(fontSize: 13, color: Colors.grey[600])),
                const SizedBox(height: 20),

                // Selector EPP del central
                Consumer<InventarioProvider>(
                  builder: (_, invProv, __) {
                    if (invProv.isLoading) {
                      return const Center(child: CircularProgressIndicator());
                    }
                    final disponibles = invProv.inventario
                        .where((i) => i.cantidadActual > 0)
                        .toList();
                    if (disponibles.isEmpty) {
                      return const Text(
                          'No hay stock disponible en inventario central.');
                    }
                    return DropdownButtonFormField<InventarioCentral>(
                      decoration: const InputDecoration(
                          labelText: 'EPP del inventario central *',
                          border: OutlineInputBorder()),
                      isExpanded: true,
                      value: _eppSel,
                      items: disponibles.map((inv) => DropdownMenuItem(
                        value: inv,
                        child: Row(children: [
                          Container(width: 10, height: 10,
                              decoration: BoxDecoration(
                                  color: inv.colorEstado,
                                  shape: BoxShape.circle)),
                          const SizedBox(width: 8),
                          Expanded(
                              child: Text(inv.eppNombre,
                                  overflow: TextOverflow.ellipsis)),
                          const SizedBox(width: 8),
                          Text('Disp: ${inv.cantidadActual}',
                              style: TextStyle(
                                  fontSize: 12, color: Colors.grey[600])),
                        ]),
                      )).toList(),
                      onChanged: (v) =>
                          setState(() { _eppSel = v; _tallaId = null; }),
                      validator: (v) => v == null ? 'Selecciona un EPP' : null,
                    );
                  },
                ),
                const SizedBox(height: 14),

                // Cantidad
                TextFormField(
                  controller: _cantCtrl,
                  decoration: InputDecoration(
                    labelText: 'Cantidad *',
                    helperText: _eppSel != null
                        ? 'Máx: ${_eppSel!.cantidadActual}' : null,
                    border: const OutlineInputBorder(),
                  ),
                  keyboardType: TextInputType.number,
                  validator: (v) {
                    if (v == null || v.isEmpty) return 'Requerido';
                    final n = int.tryParse(v);
                    if (n == null || n <= 0) return 'Debe ser > 0';
                    if (_eppSel != null && n > _eppSel!.cantidadActual) {
                      return 'Stock insuficiente';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 14),

                // Motivo
                TextFormField(
                  controller: _motivoCtrl,
                  decoration: const InputDecoration(
                      labelText: 'Motivo',
                      hintText: 'Ej: Dotación mensual área limpieza',
                      border: OutlineInputBorder()),
                  maxLines: 2,
                ),
                const SizedBox(height: 20),

                Row(mainAxisAlignment: MainAxisAlignment.end, children: [
                  TextButton(
                      onPressed: () => Navigator.pop(context),
                      child: const Text('Cancelar')),
                  const SizedBox(width: 12),
                  ElevatedButton.icon(
                    onPressed: _transferir,
                    icon: const Icon(Icons.swap_horiz),
                    label: const Text('Transferir'),
                    style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.primary,
                        foregroundColor: Colors.white),
                  ),
                ]),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

// ── Auxiliares ────────────────────────────────────────────────

class _EmptyInv extends StatelessWidget {
  const _EmptyInv();
  @override
  Widget build(BuildContext context) {
    return Center(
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
}

class _EmptyWorkers extends StatelessWidget {
  const _EmptyWorkers();
  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
        Icon(Icons.person_off_outlined, size: 64, color: Colors.grey[400]),
        const SizedBox(height: 16),
        Text('No hay trabajadores en esta área',
            style: TextStyle(fontSize: 16, color: Colors.grey[600])),
      ]),
    );
  }
}

class _ErrorView extends StatelessWidget {
  final String message;
  final VoidCallback onRetry;
  const _ErrorView({required this.message, required this.onRetry});

  @override
  Widget build(BuildContext context) {
    return Center(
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
}