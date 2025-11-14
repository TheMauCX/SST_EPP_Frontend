import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/areas_provider.dart';
import '../../providers/auth_provider.dart';
import '../../providers/inventario_provider.dart';
import '../../providers/estado_epp_provider.dart';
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
      // --- CAMBIO DE DISEÑO 2: El AppBar se mueve dentro de NestedScrollView ---
      body: Consumer<AreasProvider>(
        builder: (context, provider, _) {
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

          // --- CAMBIO DE DISEÑO 2: Se usa NestedScrollView para el encabezado colapsable ---
          return NestedScrollView(
            headerSliverBuilder: (context, innerBoxIsScrolled) {
              return [
                SliverAppBar(
                  title: const Text('Detalles del Área'),
                  actions: [
                    IconButton(
                      icon: const Icon(Icons.refresh),
                      onPressed: () {
                        context
                            .read<AreasProvider>()
                            .seleccionarArea(widget.areaId);
                      },
                    ),
                  ],
                  pinned: true, // Mantiene el AppBar (y los tabs) visible
                  floating: true, // Hace que el AppBar aparezca al hacer scroll hacia arriba
                  forceElevated: innerBoxIsScrolled, // Muestra sombra al hacer scroll
                  bottom: TabBar(
                    controller: _tabController,
                    tabs: const [
                      Tab(icon: Icon(Icons.inventory_2), text: 'Inventario'),
                      Tab(icon: Icon(Icons.people), text: 'Trabajadores'),
                    ],
                  ),
                ),
                // Este adaptador contiene el contenido que SÍ se va a colapsar
                SliverToBoxAdapter(
                  child: Column(
                    children: [
                      _AreaHeader(area: area),
                      _AreaStats(provider: provider),
                      const Divider(height: 1),
                    ],
                  ),
                ),
              ];
            },
            // El body es el contenido de los tabs
            body: TabBarView(
              controller: _tabController,
              children: [
                _InventarioTab(areaId: widget.areaId, provider: provider),
                _TrabajadoresTab(areaId: widget.areaId, provider: provider),
              ],
            ),
          );
          // --- FIN CAMBIO DE DISEÑO 2 ---
        },
      ),
    );
  }
}

// ... (Widget _AreaHeader sin cambios) ...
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
          Text(
            area.nombreArea,
            style: const TextStyle(
                fontSize: 24, fontWeight: FontWeight.bold, color: Colors.white),
          ),
          if (area.codigoArea != null) ...[
            const SizedBox(height: 4),
            Text(
              'Código: ${area.codigoArea}',
              style: TextStyle(fontSize: 14, color: Colors.white.withOpacity(0.9)),
            ),
          ],
          if (area.ubicacion != null) ...[
            const SizedBox(height: 4),
            Row(
              children: [
                const Icon(Icons.location_on_outlined, color: Colors.white, size: 18),
                const SizedBox(width: 4),
                Text(
                  area.ubicacion!,
                  style: TextStyle(fontSize: 13, color: Colors.white.withOpacity(0.9)),
                ),
              ],
            ),
          ],
          if (area.nombreResponsable != null) ...[
            const SizedBox(height: 8),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.2),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(Icons.person, color: Colors.white, size: 16),
                  const SizedBox(width: 6),
                  Text(
                    'Jefe: ${area.nombreResponsable}',
                    style: const TextStyle(
                        fontSize: 12, color: Colors.white, fontWeight: FontWeight.w600),
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }
}


// ... (Widget _AreaStats sin cambios) ...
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
          Expanded(
            child: _StatCard(
              icon: Icons.people,
              label: 'Trabajadores',
              value: '${provider.totalTrabajadores}',
              color: AppColors.info,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: _StatCard(
              icon: Icons.inventory_2,
              label: 'EPPs',
              value: '${provider.totalEppsArea}',
              color: AppColors.success,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: _StatCard(
              icon: Icons.warning_amber,
              label: 'Stock Bajo',
              value: '${provider.eppsStockBajo}',
              color: AppColors.error,
            ),
          ),
        ],
      ),
    );
  }
}


// ... (Widget _StatCard sin cambios) ...
class _StatCard extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;
  final Color color;

  const _StatCard({
    required this.icon,
    required this.label,
    required this.value,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: color.withOpacity(0.3)),
      ),
      child: Column(
        children: [
          Icon(icon, color: color, size: 24),
          const SizedBox(height: 6),
          Text(
            value,
            style: TextStyle(
                fontSize: 18, fontWeight: FontWeight.bold, color: color),
          ),
          const SizedBox(height: 2),
          Text(label, style: const TextStyle(fontSize: 11, color: Colors.grey), textAlign: TextAlign.center),
        ],
      ),
    );
  }
}


// ... (Widget _InventarioTab sin cambios) ...
class _InventarioTab extends StatelessWidget {
  final int areaId;
  final AreasProvider provider;

  const _InventarioTab({required this.areaId, required this.provider});

  @override
  Widget build(BuildContext context) {
    final authProvider = context.read<AuthProvider>();
    final userRole = RoleHelper.obtenerRolPrimario(authProvider.user?.roles);

    final puedeCrearInventario = RoleHelper.puedeAgregarInventario(userRole);
    final puedeTransferir = RoleHelper.puedeActualizarInventario(userRole);

    return Column(
      children: [
        if (puedeCrearInventario || puedeTransferir)
          Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              children: [
                if (puedeCrearInventario)
                  Expanded(
                    child: ElevatedButton.icon(
                      onPressed: () => _mostrarDialogoCrearInventario(context, areaId),
                      icon: const Icon(Icons.add_circle_outline),
                      label: const Text('Asignar EPP'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.primary,
                        foregroundColor: Colors.white,
                      ),
                    ),
                  ),
                if (puedeCrearInventario && puedeTransferir)
                  const SizedBox(width: 12),
                if (puedeTransferir)
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: () =>
                          _mostrarDialogoTransferir(context, areaId),
                      icon: const Icon(Icons.swap_horiz),
                      label: const Text('Transferir Stock'),
                      style: OutlinedButton.styleFrom(
                        foregroundColor: AppColors.primary,
                      ),
                    ),
                  ),
              ],
            ),
          ),
        Expanded(
          child: provider.inventarioArea.isEmpty
              ? const _EmptyInventory()
              : ListView.builder(
                  // El padding ahora está aquí para que el scroll inicie bien
                  padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                  itemCount: provider.inventarioArea.length,
                  itemBuilder: (context, index) {
                    final item = provider.inventarioArea[index];
                    return _InventarioCard(item: item);
                  },
                ),
        ),
      ],
    );
  }

  void _mostrarDialogoCrearInventario(BuildContext context, int areaId) {
    showDialog(
      context: context,
      builder: (context) => _CrearInventarioDialog(areaId: areaId),
    );
  }

  void _mostrarDialogoTransferir(BuildContext context, int areaId) {
    showDialog(
      context: context,
      builder: (context) => _TransferirStockDialog(areaId: areaId),
    );
  }
}

// ... (Widget _InventarioCard sin cambios) ...
class _InventarioCard extends StatelessWidget {
  final InventarioAreaModel item;
  const _InventarioCard({required this.item});

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: ListTile(
        leading: CircleAvatar(
          backgroundColor: item.colorEstadoStock.withOpacity(0.1),
          child: Icon(Icons.shield_outlined, color: item.colorEstadoStock),
        ),
        title: Text(item.nombreEpp, style: const TextStyle(fontWeight: FontWeight.w600)),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Código: ${item.codigoEpp}'),
            if (item.ubicacion != null) Text('Ubicación: ${item.ubicacion}'),
            const SizedBox(height: 4),
            
            if (item.estadoNombre != null)
              Row(
                children: [
                  Container(
                    width: 8,
                    height: 8,
                    decoration: BoxDecoration(
                      color: item.estadoColor, 
                      shape: BoxShape.circle,
                    ),
                  ),
                  const SizedBox(width: 6),
                  Text(
                    item.estadoNombre!,
                    style: TextStyle(
                      fontSize: 12,
                      color: item.estadoColor,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),

            const SizedBox(height: 4),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
              decoration: BoxDecoration(
                color: item.colorEstadoStock.withOpacity(0.1),
                borderRadius: BorderRadius.circular(4),
              ),
              child: Text(
                item.estadoStock,
                style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.bold,
                    color: item.colorEstadoStock),
              ),
            ),
          ],
        ),
        trailing: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Text(
              '${item.cantidadActual}',
              style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  color: item.colorEstadoStock),
            ),
            Text(
              'Mín: ${item.cantidadMinima}',
              style: TextStyle(fontSize: 11, color: Colors.grey[600]),
            ),
          ],
        ),
      ),
    );
  }
}


// ... (Widget _EmptyInventory sin cambios) ...
class _EmptyInventory extends StatelessWidget {
  const _EmptyInventory();

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.inventory_2_outlined, size: 64, color: Colors.grey[400]),
          const SizedBox(height: 16),
          Text('No hay EPPs asignados', style: TextStyle(fontSize: 16, color: Colors.grey[600])),
          const SizedBox(height: 8),
          Text(
            'Asigna EPPs desde el inventario central',
            style: TextStyle(fontSize: 13, color: Colors.grey[500]),
          ),
        ],
      ),
    );
  }
}


// ... (Widget _TrabajadoresTab sin cambios) ...
class _TrabajadoresTab extends StatelessWidget {
  final int areaId;
  final AreasProvider provider;

  const _TrabajadoresTab({
    required this.areaId,
    required this.provider,
  });

  @override
  Widget build(BuildContext context) {
    final authProvider = context.read<AuthProvider>();
    final userRole = RoleHelper.obtenerRolPrimario(authProvider.user?.roles);
    final puedeGestionar = RoleHelper.puedeGestionarTrabajadores(userRole);

    return Column(
      children: [
        if (puedeGestionar)
          Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              children: [
                Expanded(
                  child: ElevatedButton.icon(
                    onPressed: () => _mostrarDialogoRegistro(context),
                    icon: const Icon(Icons.person_add_alt_1),
                    label: const Text('Agregar Trabajador'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.info,
                      foregroundColor: Colors.white,
                    ),
                  ),
                ),
              ],
            ),
          ),

        Expanded(
          child: provider.trabajadores.isEmpty
              ? _buildEmptyState()
              : ListView.builder(
                  padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                  itemCount: provider.trabajadores.length,
                  itemBuilder: (context, index) {
                    final trabajador = provider.trabajadores[index];
                    return Card(
                      margin: const EdgeInsets.only(bottom: 12),
                      child: ListTile(
                        leading: CircleAvatar(
                          backgroundColor: AppColors.info.withOpacity(0.1),
                          child: Text(
                            trabajador.nombres[0] + trabajador.apellidos[0],
                            style: const TextStyle(
                                color: AppColors.info,
                                fontWeight: FontWeight.bold),
                          ),
                        ),
                        title: Text(trabajador.nombreCompleto,
                            style:
                                const TextStyle(fontWeight: FontWeight.w600)),
                        subtitle: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text('DNI: ${trabajador.dni}'),
                            if (trabajador.puesto != null)
                              Text('Puesto: ${trabajador.puesto}'),
                          ],
                        ),
                        trailing: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              trabajador.activo ? Icons.check_circle : Icons.cancel,
                              color:
                                  trabajador.activo ? AppColors.success : AppColors.disabled,
                            ),
                            const SizedBox(width: 8),
                            if (RoleHelper.esJefeArea(userRole) || RoleHelper.esSupervisor(userRole))
                              IconButton(
                                icon: const Icon(Icons.add_task),
                                color: AppColors.primary,
                                tooltip: 'Registrar Entrega de EPP',
                                onPressed: () {
                                  Navigator.pushNamed(
                                    context,
                                    '/registrar-entrega',
                                    arguments: trabajador,
                                  );
                                },
                              ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
        ),
      ],
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.person_off_outlined, size: 64, color: Colors.grey[400]),
          const SizedBox(height: 16),
          Text('No hay trabajadores en esta área',
              style: TextStyle(fontSize: 16, color: Colors.grey[600])),
        ],
      ),
    );
  }

  Future<void> _mostrarDialogoRegistro(BuildContext context) async {
    final result = await showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => RegistrarTrabajadorDialog(areaId: areaId),
    );

    if (result == true && context.mounted) {
      context.read<AreasProvider>().seleccionarArea(areaId);
    }
  }
}

// ... (Widget _ErrorView sin cambios) ...
class _ErrorView extends StatelessWidget {
  final String message;
  final VoidCallback onRetry;

  const _ErrorView({required this.message, required this.onRetry});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.error_outline, size: 64, color: Colors.grey[400]),
          const SizedBox(height: 16),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 32),
            child: Text(
              message,
              style: TextStyle(color: Colors.grey[600], fontSize: 16),
              textAlign: TextAlign.center,
            ),
          ),
          const SizedBox(height: 24),
          ElevatedButton.icon(
            onPressed: onRetry,
            icon: const Icon(Icons.refresh),
            label: const Text('Reintentar'),
          ),
        ],
      ),
    );
  }
}


// ... (Widget _CrearInventarioDialog sin cambios) ...
class _CrearInventarioDialog extends StatefulWidget {
  final int areaId;
  const _CrearInventarioDialog({required this.areaId});

  @override
  State<_CrearInventarioDialog> createState() => _CrearInventarioDialogState();
}

class _CrearInventarioDialogState extends State<_CrearInventarioDialog> {
  final _formKey = GlobalKey<FormState>();
  final _cantidadActualController = TextEditingController();
  final _cantidadMinimaController = TextEditingController();
  final _cantidadMaximaController = TextEditingController();
  final _observacionesController = TextEditingController();
  int? _eppSeleccionado;
  int? _estadoSeleccionado;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<InventarioProvider>().cargarCatalogos();
      context.read<EstadoEppProvider>().cargarEstados();
    });
  }

  @override
  void dispose() {
    _cantidadActualController.dispose();
    _cantidadMinimaController.dispose();
    _cantidadMaximaController.dispose();
    _observacionesController.dispose();
    super.dispose();
  }

  Future<void> _crear() async {
    if (!_formKey.currentState!.validate()) return;
    if (_eppSeleccionado == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Selecciona un EPP')),
      );
      return;
    }
    if (_estadoSeleccionado == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Selecciona un estado')),
      );
      return;
    }

    final areasProvider = context.read<AreasProvider>();
    final success = await areasProvider.crearInventarioArea(
      areaId: widget.areaId,
      eppId: _eppSeleccionado!,
      estadoId: _estadoSeleccionado!,
      cantidadActual: int.parse(_cantidadActualController.text),
      cantidadMinima: int.parse(_cantidadMinimaController.text),
      cantidadMaxima: _cantidadMaximaController.text.isNotEmpty
          ? int.parse(_cantidadMaximaController.text)
          : null,
      observaciones: _observacionesController.text.isNotEmpty
          ? _observacionesController.text
          : null,
    );

    if (!mounted) return;

    if (success) {
      Navigator.pop(context);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Row(
            children: [
              const Icon(Icons.check_circle_outline, color: Colors.white),
              const SizedBox(width: 12),
              Text(areasProvider.successMessage ?? 'EPP asignado correctamente'),
            ],
          ),
          backgroundColor: AppColors.success,
          behavior: SnackBarBehavior.floating,
        ),
      );
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Row(
            children: [
              const Icon(Icons.error_outline, color: Colors.white),
              const SizedBox(width: 12),
              Expanded(
                child: Text(areasProvider.errorMessage ?? 'Error al asignar EPP'),
              ),
            ],
          ),
          backgroundColor: AppColors.error,
          behavior: SnackBarBehavior.floating,
        ),
      );
    }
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
                const Text('Asignar EPP al Área',
                    style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
                const SizedBox(height: 8),
                Text(
                  'Registra un nuevo EPP en el inventario de esta área',
                  style: TextStyle(fontSize: 14, color: Colors.grey[600]),
                ),
                const SizedBox(height: 24),
                Consumer<InventarioProvider>(
                  builder: (context, provider, _) {
                    if (provider.catalogos.isEmpty) {
                      return const Center(
                          child: Padding(
                              padding: EdgeInsets.all(16),
                              child: CircularProgressIndicator()));
                    }

                    return DropdownButtonFormField<int>(
                      decoration: const InputDecoration(
                          labelText: 'EPP *', border: OutlineInputBorder()),
                      value: _eppSeleccionado,
                      isExpanded: true,
                      items: provider.catalogos.map((catalogo) {
                        return DropdownMenuItem(
                          value: catalogo.catalogoEppId,
                          child: Text(
                            '${catalogo.nombreEpp} (${catalogo.codigoIdentificacion})',
                            overflow: TextOverflow.ellipsis,
                            maxLines: 1,
                          ),
                        );
                      }).toList(),
                      onChanged: (value) {
                        setState(() {
                          _eppSeleccionado = value;
                        });
                      },
                      validator: (value) =>
                          value == null ? 'Selecciona un EPP' : null,
                    );
                  },
                ),
                const SizedBox(height: 16),
                Consumer<EstadoEppProvider>(
                  builder: (context, provider, _) {
                    if (provider.estados.isEmpty) {
                      return const Center(child: Text("Cargando estados..."));
                    }
                    return DropdownButtonFormField<int>(
                      decoration: const InputDecoration(
                          labelText: 'Estado Inicial *',
                          border: OutlineInputBorder()),
                      value: _estadoSeleccionado,
                      items: provider.estados.map((estado) {
                        return DropdownMenuItem(
                          value: estado.estadoId,
                          child: Text(estado.nombre),
                        );
                      }).toList(),
                      onChanged: (value) {
                        setState(() {
                          _estadoSeleccionado = value;
                        });
                      },
                      validator: (value) =>
                          value == null ? 'Selecciona un estado' : null,
                    );
                  },
                ),
                const SizedBox(height: 16),
                TextFormField(
                  controller: _cantidadActualController,
                  decoration: const InputDecoration(
                    labelText: 'Cantidad inicial *',
                    helperText: 'Cantidad a registrar en el área',
                    border: OutlineInputBorder(),
                  ),
                  keyboardType: TextInputType.number,
                  validator: (value) {
                    if (value == null || value.isEmpty)
                      return 'Ingresa la cantidad';
                    if (int.tryParse(value) == null || int.parse(value) < 0)
                      return 'Ingresa un número válido ≥ 0';
                    return null;
                  },
                ),
                const SizedBox(height: 16),
                TextFormField(
                  controller: _cantidadMinimaController,
                  decoration: const InputDecoration(
                    labelText: 'Stock mínimo *',
                    helperText: 'Alerta cuando sea menor',
                    border: OutlineInputBorder(),
                  ),
                  keyboardType: TextInputType.number,
                  validator: (value) {
                    if (value == null || value.isEmpty)
                      return 'Ingresa el stock mínimo';
                    if (int.tryParse(value) == null || int.parse(value) < 0)
                      return 'Ingresa un número válido ≥ 0';
                    return null;
                  },
                ),
                const SizedBox(height: 16),
                TextFormField(
                  controller: _cantidadMaximaController,
                  decoration: const InputDecoration(
                      labelText: 'Stock máximo (opcional)',
                      border: OutlineInputBorder()),
                  keyboardType: TextInputType.number,
                  validator: (value) {
                    if (value != null && value.isNotEmpty) {
                      if (int.tryParse(value) == null || int.parse(value) < 0)
                        return 'Ingresa un número válido';
                      final minimo =
                          int.tryParse(_cantidadMinimaController.text);
                      if (minimo != null && int.parse(value) < minimo)
                        return 'El máximo debe ser mayor al mínimo';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 16),
                TextFormField(
                  controller: _observacionesController,
                  decoration: const InputDecoration(
                      labelText: 'Observaciones (opcional)',
                      border: OutlineInputBorder()),
                  maxLines: 3,
                ),
                const SizedBox(height: 24),
                Row(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    TextButton(
                      onPressed: () => Navigator.pop(context),
                      child: const Text('Cancelar'),
                    ),
                    const SizedBox(width: 12),
                    ElevatedButton.icon(
                      onPressed: _crear,
                      icon: const Icon(Icons.add),
                      label: const Text('Asignar'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.primary,
                        foregroundColor: Colors.white,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}


// --- CAMBIO DE DISEÑO 1: Diálogo "Transferir Stock" ---
class _TransferirStockDialog extends StatefulWidget {
  final int areaId;

  const _TransferirStockDialog({required this.areaId});

  @override
  State<_TransferirStockDialog> createState() => _TransferirStockDialogState();
}

class _TransferirStockDialogState extends State<_TransferirStockDialog> {
  final _formKey = GlobalKey<FormState>();
  final _cantidadController = TextEditingController();
  final _motivoController = TextEditingController();
  InventarioCentralModel? _itemSeleccionado;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      // Cargar inventario que tenga stock y sea usable
      context.read<InventarioProvider>().cargarInventarioStockAdecuado();
    });
  }

  @override
  void dispose() {
    _cantidadController.dispose();
    _motivoController.dispose();
    super.dispose();
  }

  Future<void> _transferir() async {
    if (!_formKey.currentState!.validate()) return;
    if (_itemSeleccionado == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
            content: Text('Selecciona un EPP del inventario central')),
      );
      return;
    }

    final areasProvider = context.read<AreasProvider>();
    final authProvider = context.read<AuthProvider>();

    final inventarioCentralEppId = _itemSeleccionado!.eppId;

    final success = await areasProvider.transferirStock(
      inventarioCentralId: inventarioCentralEppId,
      areaId: widget.areaId,
      cantidad: int.parse(_cantidadController.text),
      supervisorId: authProvider.currentUser?.userId,
      motivo: _motivoController.text,
    );

    if (!mounted) return;

    if (success) {
      Navigator.pop(context);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Row(
            children: [
              const Icon(Icons.check_circle_outline, color: Colors.white),
              const SizedBox(width: 12),
              Text(areasProvider.successMessage ?? 'Stock transferido'),
            ],
          ),
          backgroundColor: AppColors.success,
          behavior: SnackBarBehavior.floating,
        ),
      );
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Row(
            children: [
              const Icon(Icons.error_outline, color: Colors.white),
              const SizedBox(width: 12),
              Expanded(
                child:
                    Text(areasProvider.errorMessage ?? 'Error al transferir'),
              ),
            ],
          ),
          backgroundColor: AppColors.error,
          behavior: SnackBarBehavior.floating,
        ),
      );
    }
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
                const Text(
                  'Transferir Stock',
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  'Transfiere stock del inventario central a esta área',
                  style: TextStyle(
                    fontSize: 14,
                    color: Colors.grey[600],
                  ),
                ),
                const SizedBox(height: 24),
                Consumer<InventarioProvider>(
                  builder: (context, provider, _) {
                    if (provider.isLoading) {
                      return const Center(
                        child: Padding(
                          padding: EdgeInsets.all(16),
                          child: CircularProgressIndicator(),
                        ),
                      );
                    }
                    if (provider.inventario.isEmpty) {
                      return const Text(
                          'No hay items con stock en el inventario central.');
                    }

                    return DropdownButtonFormField<InventarioCentralModel>(
                      decoration: const InputDecoration(
                        labelText: 'EPP del Inventario Central *',
                        border: OutlineInputBorder(),
                      ),
                      isExpanded: true,
                      value: _itemSeleccionado,
                      items: provider.inventario.map((inv) {
                        return DropdownMenuItem(
                          value: inv,
                          // --- CAMBIO DE DISEÑO 1: Mostrar stock al final ---
                          child: Row(
                            children: [
                              Container(
                                width: 12,
                                height: 12,
                                decoration: BoxDecoration(
                                  color: inv.estadoColor, // Color de estado
                                  shape: BoxShape.circle,
                                ),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Text(
                                  inv.eppNombre ?? 'EPP sin nombre', // Se quita el estado
                                  overflow: TextOverflow.ellipsis,
                                  maxLines: 1,
                                ),
                              ),
                              const SizedBox(width: 8),
                              Text(
                                'Disp: ${inv.cantidadActual}', // Se añade la cantidad
                                style: TextStyle(
                                  fontSize: 14,
                                  color: Colors.grey[600],
                                ),
                              )
                            ],
                          ),
                          // --- FIN CAMBIO DE DISEÑO 1 ---
                        );
                      }).toList(),
                      onChanged: (value) {
                        setState(() {
                          _itemSeleccionado = value;
                        });
                      },
                      validator: (value) {
                        if (value == null) return 'Selecciona un EPP';
                        return null;
                      },
                    );
                  },
                ),
                const SizedBox(height: 16),
                TextFormField(
                  controller: _cantidadController,
                  decoration: const InputDecoration(
                    labelText: 'Cantidad a transferir *',
                    helperText: 'Cantidad a mover al área',
                    border: OutlineInputBorder(),
                  ),
                  keyboardType: TextInputType.number,
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return 'Ingresa la cantidad';
                    }
                    if (int.tryParse(value) == null || int.parse(value) <= 0) {
                      return 'Ingresa un número válido > 0';
                    }
                    if (_itemSeleccionado != null &&
                        int.parse(value) > _itemSeleccionado!.cantidadActual) {
                      return 'Stock insuficiente (${_itemSeleccionado!.cantidadActual} disp.)';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 16),
                TextFormField(
                  controller: _motivoController,
                  decoration: const InputDecoration(
                    labelText: 'Motivo *',
                    helperText: 'Ej: Reposición mensual programada',
                    border: OutlineInputBorder(),
                  ),
                  maxLines: 2,
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return 'Ingresa el motivo';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 24),
                Row(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    TextButton(
                      onPressed: () => Navigator.pop(context),
                      child: const Text('Cancelar'),
                    ),
                    const SizedBox(width: 12),
                    ElevatedButton.icon(
                      onPressed: _transferir,
                      icon: const Icon(Icons.swap_horiz),
                      label: const Text('Transferir'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.primary,
                        foregroundColor: Colors.white,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}