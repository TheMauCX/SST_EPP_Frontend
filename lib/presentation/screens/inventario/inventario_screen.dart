// ============================================================
// inventario_screen.dart  —  Sprint 6
// CAMBIOS:
//   • Corrección de bug de paginado al retornar de Detalle.
//   • Implementación de modal de Filtros Avanzados (Proveedor, Fecha, Costos).
//   • UI moderna con Material 3 para los filtros activos.
//   • NUEVO: Indicadores de stock (Tipos de EPPs, En página, Stock crítico)
//           consumiendo /inventario-central/alertas/stock-bajo.
//   • NUEVO: Filtro rápido "Solo con alertas" en barra de chips.
//   • Adaptado al API real del provider/PaginationBar/AppColors.
// ============================================================

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../../../data/models/inventario_agrupado_model.dart';
import '../../providers/inventario_provider.dart';
import '../../providers/auth_provider.dart';
import '../../../core/constants/app_colors.dart';
import '../../widgets/pagination_bar.dart';
import 'inventario_detalle_tallas_screen.dart';
import 'registrar_compra_screen.dart';

class InventarioScreen extends StatefulWidget {
  const InventarioScreen({super.key});

  @override
  State<InventarioScreen> createState() => _InventarioScreenState();
}

class _InventarioScreenState extends State<InventarioScreen> {
  final _scaffoldKey = GlobalKey<ScaffoldState>();
  bool _isSidebarOpen = true;

  // Estados de Búsqueda y Filtros
  final _searchCtrl = TextEditingController();
  String _searchQuery = '';

  String? _filtroProveedor;
  DateTimeRange? _filtroFecha;
  RangeValues _filtroCostos = const RangeValues(0, 5000);
  bool _isFiltroCostosActivo = false;
  bool _soloConAlertas = false;

  // Paginación (0-based para PaginationBar, 1-based para el provider)
  int _paginaActual0 = 0; // 0-based, usado por PaginationBar
  int _totalPaginas = 1;
  int _totalElementos = 0;
  final int _tamanioPagina = 10;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      // Cargamos los indicadores de stock-bajo y el listado en paralelo
      context.read<InventarioProvider>().fetchAlertasStockBajo();
      _loadData(page: 1);
    });
  }

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  // Carga de datos unificada enviando los filtros al Provider
  Future<void> _loadData({int page = 1}) async {
    final provider = context.read<InventarioProvider>();

    await provider.fetchInventarioCentral(
      page: page,
      search: _searchQuery,
      proveedor: _filtroProveedor,
      fechaInicio: _filtroFecha?.start,
      fechaFin: _filtroFecha?.end,
      costoMin: _isFiltroCostosActivo ? _filtroCostos.start : null,
      costoMax: _isFiltroCostosActivo ? _filtroCostos.end : null,
      soloConAlertas: _soloConAlertas,
    );

    if (mounted) {
      setState(() {
        _paginaActual0 = provider.currentPage - 1; // convertir a 0-based
        _totalPaginas = provider.totalPages;
        _totalElementos = provider.inventarioAgrupado.length;
      });
    }
  }

  void _abrirFiltros() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
      builder: (context) => _FilterSheet(
        proveedorInicial: _filtroProveedor,
        fechaInicial: _filtroFecha,
        costosInicial: _filtroCostos,
        isCostosActivoInicial: _isFiltroCostosActivo,
        soloConAlertasInicial: _soloConAlertas,
        onAplicar: (proveedor, fechas, costos, isCostosActivo, soloAlertas) {
          setState(() {
            _filtroProveedor =
                proveedor?.trim().isEmpty == true ? null : proveedor;
            _filtroFecha = fechas;
            _filtroCostos = costos;
            _isFiltroCostosActivo = isCostosActivo;
            _soloConAlertas = soloAlertas;
          });
          // Si activamos solo alertas, refrescamos los datos del endpoint
          if (soloAlertas) {
            context.read<InventarioProvider>().fetchAlertasStockBajo();
          }
          _loadData(page: 1);
        },
      ),
    );
  }

  void _removerFiltro(String tipo) {
    setState(() {
      if (tipo == 'proveedor') _filtroProveedor = null;
      if (tipo == 'fecha') _filtroFecha = null;
      if (tipo == 'costo') _isFiltroCostosActivo = false;
      if (tipo == 'alertas') {
        _soloConAlertas = false;
        // Refrescamos los contadores si ya no filtramos por alertas
        context.read<InventarioProvider>().fetchAlertasStockBajo();
      }
    });
    _loadData(page: 1);
  }

  // Navegación con recarga garantizada para evitar el bug de paginación
  void _navegarADetalle(InventarioAgrupadoModel item) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => InventarioDetalleTallasScreen(item: item),
      ),
    ).then((_) {
      // ¡CRUCIAL! Al volver de detalle, forzamos la recarga del estado central
      _loadData(page: _paginaActual0 + 1);
    });
  }

  void _irACompras() {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => const RegistrarCompraScreen()),
    ).then((_) => _loadData(page: _paginaActual0 + 1));
  }

  @override
  Widget build(BuildContext context) {
    final isDesktop = MediaQuery.of(context).size.width > 900;
    final authProvider = context.watch<AuthProvider>();
    final invProvider = context.watch<InventarioProvider>();
    final hayFiltrosActivos = _filtroProveedor != null ||
        _filtroFecha != null ||
        _isFiltroCostosActivo ||
        _soloConAlertas;

    return Scaffold(
      key: _scaffoldKey,
      backgroundColor: Colors.grey[50],
      appBar: AppBar(
        backgroundColor: Colors.white,
        foregroundColor: Colors.black87,
        elevation: 1,
        leading: IconButton(
          icon: const Icon(Icons.menu),
          onPressed: () {
            if (isDesktop) {
              setState(() => _isSidebarOpen = !_isSidebarOpen);
            } else {
              _scaffoldKey.currentState?.openDrawer();
            }
          },
        ),
        title: const Text('Inventario Central',
            style: TextStyle(fontWeight: FontWeight.bold)),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            tooltip: 'Actualizar',
            onPressed: () => _loadData(page: _paginaActual0 + 1),
          ),
          const SizedBox(width: 8),
        ],
      ),
      drawer: isDesktop
          ? null
          : Drawer(child: _buildSidebar(context, authProvider)),
      body: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (isDesktop)
            AnimatedContainer(
              duration: const Duration(milliseconds: 280),
              curve: Curves.easeInOut,
              width: _isSidebarOpen ? 260 : 0,
              child: ClipRect(
                child: SizedBox(
                  width: 260,
                  child: Container(
                    color: Colors.white,
                    child: _buildSidebar(context, authProvider),
                  ),
                ),
              ),
            ),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // ── Indicadores de stock ─────────────────────────────────
                _StatsBar(provider: invProvider),

                // Barra de Búsqueda y Botones
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
                  child: Row(
                    children: [
                      Expanded(
                        child: TextField(
                          controller: _searchCtrl,
                          decoration: InputDecoration(
                            hintText: 'Buscar EPP por nombre',
                            prefixIcon: const Icon(Icons.search),
                            suffixIcon: _searchCtrl.text.isNotEmpty
                                ? IconButton(
                                    icon: const Icon(Icons.clear, size: 18),
                                    onPressed: () {
                                      _searchCtrl.clear();
                                      setState(() => _searchQuery = '');
                                      _loadData(page: 1);
                                    },
                                  )
                                : null,
                            filled: true,
                            fillColor: Colors.white,
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(12),
                              borderSide: BorderSide.none,
                            ),
                          ),
                          onChanged: (val) {
                            setState(() => _searchQuery = val);
                          },
                          onSubmitted: (val) {
                            setState(() => _searchQuery = val);
                            _loadData(page: 1);
                          },
                        ),
                      ),
                      const SizedBox(width: 12),

                      // Botón de Filtros con badge
                      Badge(
                        isLabelVisible: hayFiltrosActivos,
                        child: ElevatedButton.icon(
                          onPressed: _abrirFiltros,
                          icon: const Icon(Icons.tune),
                          label: const Text('Filtros'),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.white,
                            foregroundColor: Colors.black87,
                            elevation: 0,
                            padding: const EdgeInsets.symmetric(
                                horizontal: 16, vertical: 18),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                              side: BorderSide(color: Colors.grey[300]!),
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),

                      // Botón Comprar
                      ElevatedButton.icon(
                        onPressed: _irACompras,
                        icon: const Icon(Icons.add_shopping_cart),
                        label: const Text('Comprar'),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppColors.primary,
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(
                              horizontal: 20, vertical: 18),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),

                // Chips de Filtros Activos
                if (hayFiltrosActivos)
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16)
                        .copyWith(bottom: 8),
                    child: Wrap(
                      spacing: 8,
                      children: [
                        if (_soloConAlertas)
                          InputChip(
                            avatar: const Icon(Icons.warning_amber,
                                size: 16, color: Colors.orange),
                            label: Text(
                              'Solo con alertas  •  ● Talla baja  ● Crítico',
                              style: const TextStyle(fontSize: 12),
                            ),
                            onDeleted: () => _removerFiltro('alertas'),
                            backgroundColor: Colors.orange[50],
                            deleteIconColor: Colors.orange[700],
                            side: BorderSide(color: Colors.orange[200]!),
                          ),
                        if (_filtroProveedor != null)
                          InputChip(
                            label: Text('Prov: $_filtroProveedor'),
                            onDeleted: () => _removerFiltro('proveedor'),
                            backgroundColor: Colors.blue[50],
                          ),
                        if (_filtroFecha != null)
                          InputChip(
                            label: Text(
                              '${DateFormat('dd/MM/yy').format(_filtroFecha!.start)} - ${DateFormat('dd/MM/yy').format(_filtroFecha!.end)}',
                            ),
                            onDeleted: () => _removerFiltro('fecha'),
                            backgroundColor: Colors.blue[50],
                          ),
                        if (_isFiltroCostosActivo)
                          InputChip(
                            label: Text(
                              'S/ ${_filtroCostos.start.toInt()} - S/ ${_filtroCostos.end.toInt()}',
                            ),
                            onDeleted: () => _removerFiltro('costo'),
                            backgroundColor: Colors.blue[50],
                          ),
                      ],
                    ),
                  ),

                // Contenido Principal
                Expanded(
                  child: invProvider.isLoading
                      ? const Center(child: CircularProgressIndicator())
                      : invProvider.error != null
                          ? _ErrorState(
                              message: invProvider.error!,
                              onRetry: () =>
                                  _loadData(page: _paginaActual0 + 1),
                            )
                          : invProvider.inventarioAgrupado.isEmpty
                              ? const _EmptyState()
                              : ListView.builder(
                                  padding: const EdgeInsets.symmetric(
                                      horizontal: 16),
                                  itemCount:
                                      invProvider.inventarioAgrupado.length,
                                  itemBuilder: (context, index) {
                                    final item =
                                        invProvider.inventarioAgrupado[index];
                                    return _AgrupadoCard(
                                      item: item,
                                      onDetalle: () =>
                                          _navegarADetalle(item),
                                    );
                                  },
                                ),
                ),

                // Paginación
                if (!invProvider.isLoading &&
                    invProvider.inventarioAgrupado.isNotEmpty)
                  PaginationBar(
                    paginaActual: _paginaActual0,
                    totalPaginas: _totalPaginas,
                    totalElementos: _totalElementos,
                    tamanioPagina: _tamanioPagina,
                    isLoading: invProvider.isLoading,
                    onPaginaCambia: (page0) => _loadData(page: page0 + 1),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // ── Sidebar ────────────────────────────────────────────────

  Widget _buildSidebar(BuildContext context, AuthProvider auth) {
    final user = auth.user;
    return Column(
      children: [
        UserAccountsDrawerHeader(
          decoration: BoxDecoration(color: Colors.blueGrey[900]),
          accountName: Text(
            user?.displayName ?? 'Usuario',
            style: const TextStyle(fontWeight: FontWeight.bold),
          ),
          accountEmail: Text(
            user?.displayRole ?? '',
            style: const TextStyle(color: Colors.amber),
          ),
          currentAccountPicture: CircleAvatar(
            backgroundColor: Colors.white,
            child: Text(
              user?.initials ?? 'U',
              style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  color: Colors.blueGrey[900]),
            ),
          ),
        ),
        Expanded(
          child: ListView(
            padding: EdgeInsets.zero,
            children: [
              _navItem(Icons.dashboard_outlined, 'Dashboard',
                  () => Navigator.pushReplacementNamed(context, '/home')),
              _navItem(
                  Icons.book_outlined,
                  'Catálogo de EPPs',
                  () =>
                      Navigator.pushReplacementNamed(context, '/catalogo')),
              _navItem(
                Icons.inventory_2_outlined,
                'Inventario Central',
                () {
                  if (MediaQuery.of(context).size.width <= 900) {
                    Navigator.pop(context);
                  }
                },
                selected: true,
              ),
              _navItem(Icons.business_outlined, 'Gestión de Áreas',
                  () => Navigator.pushReplacementNamed(context, '/areas')),
              _navItem(Icons.bar_chart_outlined, 'Reportes',
                  () =>
                      Navigator.pushReplacementNamed(context, '/dashboard')),
            ],
          ),
        ),
        const Divider(height: 1),
        ListTile(
          leading: const Icon(Icons.logout, color: Colors.red),
          title: const Text('Cerrar Sesión',
              style:
                  TextStyle(color: Colors.red, fontWeight: FontWeight.bold)),
          onTap: () async {
            final ok = await showDialog<bool>(
              context: context,
              builder: (ctx) => AlertDialog(
                title: const Text('Cerrar Sesión'),
                content: const Text('¿Deseas salir del sistema?'),
                actions: [
                  TextButton(
                      onPressed: () => Navigator.pop(ctx, false),
                      child: const Text('Cancelar')),
                  ElevatedButton(
                    onPressed: () => Navigator.pop(ctx, true),
                    style:
                        ElevatedButton.styleFrom(backgroundColor: Colors.red),
                    child: const Text('Salir',
                        style: TextStyle(color: Colors.white)),
                  ),
                ],
              ),
            );
            if (ok == true && context.mounted) {
              await auth.logout();
              if (context.mounted) {
                Navigator.pushReplacementNamed(context, '/');
              }
            }
          },
        ),
        const SizedBox(height: 12),
      ],
    );
  }

  Widget _navItem(IconData icon, String title, VoidCallback onTap,
      {bool selected = false}) {
    return ListTile(
      leading: Icon(icon,
          color: selected ? AppColors.primary : Colors.blueGrey[600]),
      title: Text(title,
          style: TextStyle(
              fontWeight: selected ? FontWeight.bold : FontWeight.w500,
              color: selected ? AppColors.primary : null)),
      tileColor: selected ? AppColors.primary.withOpacity(0.06) : null,
      onTap: onTap,
    );
  }
}

// ============================================================================
// BARRA DE INDICADORES DE STOCK
// ============================================================================
class _StatsBar extends StatelessWidget {
  final InventarioProvider provider;

  const _StatsBar({required this.provider});

  @override
  Widget build(BuildContext context) {
    final totalEpps = provider.totalElementos;
    final enPagina = provider.inventarioAgrupado.length;
    final critico = provider.totalCritico;
    final tallaBaja = provider.totalTallaBaja;
    final cargando = provider.isLoadingAlertas;

    return Container(
      width: double.infinity,
      color: Colors.white,
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.end,
        children: [
          _StatChip(
            icon: Icons.inventory_2_outlined,
            iconColor: AppColors.primary,
            value: '$totalEpps',
            label: 'Tipos de EPPs',
            loading: provider.isLoading,
          ),
          const SizedBox(width: 20),
          _StatChip(
            icon: Icons.format_list_bulleted,
            iconColor: AppColors.info,
            value: '$enPagina',
            label: 'En página',
            loading: provider.isLoading,
          ),
          const SizedBox(width: 20),
          if (tallaBaja > 0) ...[
            _StatChip(
              icon: Icons.warning_amber_rounded,
              iconColor: Colors.orange,
              value: '$tallaBaja',
              label: 'Talla baja',
              loading: cargando,
            ),
            const SizedBox(width: 20),
          ],
          _StatChip(
            icon: Icons.error_outline,
            iconColor: AppColors.error,
            value: '$critico',
            label: 'Stock crítico',
            loading: cargando,
          ),
        ],
      ),
    );
  }
}

class _StatChip extends StatelessWidget {
  final IconData icon;
  final Color iconColor;
  final String value;
  final String label;
  final bool loading;

  const _StatChip({
    required this.icon,
    required this.iconColor,
    required this.value,
    required this.label,
    this.loading = false,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 18, color: iconColor),
        const SizedBox(width: 6),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            loading
                ? SizedBox(
                    width: 28,
                    height: 14,
                    child: LinearProgressIndicator(
                      color: iconColor,
                      backgroundColor: iconColor.withOpacity(0.15),
                    ),
                  )
                : Text(
                    value,
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: iconColor,
                    ),
                  ),
            Text(
              label,
              style: TextStyle(fontSize: 10, color: Colors.grey[600]),
            ),
          ],
        ),
      ],
    );
  }
}

// ============================================================================
// TARJETA AGRUPADA CON ALERTAS DE STOCK
// ============================================================================
class _AgrupadoCard extends StatelessWidget {
  final InventarioAgrupadoModel item;
  final VoidCallback onDetalle;

  const _AgrupadoCard({required this.item, required this.onDetalle});

  @override
  Widget build(BuildContext context) {
    final alerta = item.tipoAlerta;
    final esConsumible = item.tipoUso == 'CONSUMIBLE';

    final Color bordColor;
    final Color stockColor;
    switch (alerta) {
      case TipoAlertaStock.total:
        bordColor = AppColors.error;
        stockColor = AppColors.error;
        break;
      case TipoAlertaStock.tallaParcial:
        bordColor = Colors.orange;
        stockColor = Colors.orange;
        break;
      case TipoAlertaStock.ninguna:
        bordColor = Colors.grey.shade200;
        stockColor = AppColors.success;
    }

    return Card(
      elevation: 1,
      margin: const EdgeInsets.only(bottom: 10),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(10),
        side: BorderSide(
            color: bordColor,
            width: alerta != TipoAlertaStock.ninguna ? 1.5 : 1),
      ),
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(item.eppNombre,
                          style: const TextStyle(
                              fontWeight: FontWeight.bold, fontSize: 15)),
                      const SizedBox(height: 4),
                      Wrap(spacing: 6, runSpacing: 4, children: [
                        _Tag(
                          esConsumible ? 'CONSUMIBLE' : 'DURADERO',
                          esConsumible ? AppColors.secondary : AppColors.info,
                        ),
                        if (alerta == TipoAlertaStock.total)
                          _Tag('STOCK CRÍTICO', AppColors.error),
                        if (alerta == TipoAlertaStock.tallaParcial)
                          _Tag('TALLA BAJA', Colors.orange),
                        if (item.color != null)
                          _Tag(item.color!, Colors.purple),
                      ]),
                    ],
                  ),
                ),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text('${item.totalCantidad}',
                        style: TextStyle(
                            fontSize: 26,
                            fontWeight: FontWeight.bold,
                            color: stockColor)),
                    Text('unidades',
                        style:
                            TextStyle(fontSize: 10, color: Colors.grey[500])),
                  ],
                ),
              ],
            ),
            const SizedBox(height: 10),
            Wrap(spacing: 16, runSpacing: 4, children: [
              if (item.proveedor != null)
                _InfoItem(Icons.local_shipping_outlined, item.proveedor!),
              if (item.lote != null)
                _InfoItem(Icons.layers_outlined, 'Lote: ${item.lote}'),
              if (item.costoPromedio != null)
                _InfoItem(Icons.monetization_on_outlined,
                    'S/. ${item.costoPromedio!.toStringAsFixed(2)} c/u'),
              if (item.cantidadMinima != null)
                _InfoItem(Icons.warning_amber_outlined,
                    'Mín catálogo: ${item.cantidadMinima}'),
            ]),
            const Divider(height: 18),
            Row(children: [
              Expanded(
                child: Wrap(
                  spacing: 6,
                  runSpacing: 6,
                  children: item.detallesPorTalla.map((d) {
                    final tallaBaja = d.stockBajoPara(item.cantidadMinima);
                    final chipColor =
                        tallaBaja ? Colors.orange : AppColors.info;
                    return Tooltip(
                      message: tallaBaja
                          ? 'Stock bajo (mín: ${item.cantidadMinima})'
                          : '',
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 8, vertical: 4),
                        decoration: BoxDecoration(
                          color: chipColor.withOpacity(0.1),
                          borderRadius: BorderRadius.circular(6),
                          border: Border.all(
                              color: chipColor.withOpacity(0.4),
                              width: tallaBaja ? 1.5 : 1),
                        ),
                        child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              if (tallaBaja) ...[
                                Icon(Icons.warning_amber,
                                    size: 11, color: chipColor),
                                const SizedBox(width: 3),
                              ],
                              Text(
                                '${d.tallaDisplay}: ${d.cantidadActual}',
                                style: TextStyle(
                                    fontSize: 11,
                                    fontWeight: FontWeight.bold,
                                    color: chipColor),
                              ),
                            ]),
                      ),
                    );
                  }).toList(),
                ),
              ),
              const SizedBox(width: 12),
              TextButton.icon(
                onPressed: onDetalle,
                icon: const Icon(Icons.open_in_new, size: 15),
                label:
                    const Text('Ver detalle', style: TextStyle(fontSize: 12)),
                style: TextButton.styleFrom(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                  foregroundColor: AppColors.primary,
                ),
              ),
            ]),
          ],
        ),
      ),
    );
  }
}

// ============================================================================
// WIDGET DEL MODAL DE FILTROS AVANZADOS
// ============================================================================
class _FilterSheet extends StatefulWidget {
  final String? proveedorInicial;
  final DateTimeRange? fechaInicial;
  final RangeValues costosInicial;
  final bool isCostosActivoInicial;
  final bool soloConAlertasInicial;
  final Function(String?, DateTimeRange?, RangeValues, bool, bool) onAplicar;

  const _FilterSheet({
    this.proveedorInicial,
    this.fechaInicial,
    required this.costosInicial,
    required this.isCostosActivoInicial,
    required this.soloConAlertasInicial,
    required this.onAplicar,
  });

  @override
  State<_FilterSheet> createState() => _FilterSheetState();
}

class _FilterSheetState extends State<_FilterSheet> {
  late TextEditingController _provCtrl;
  DateTimeRange? _rangoFechas;
  late RangeValues _rangoCostos;
  late bool _activarCostos;
  late bool _soloAlertas;

  @override
  void initState() {
    super.initState();
    _provCtrl = TextEditingController(text: widget.proveedorInicial);
    _rangoFechas = widget.fechaInicial;
    _rangoCostos = widget.costosInicial;
    _activarCostos = widget.isCostosActivoInicial;
    _soloAlertas = widget.soloConAlertasInicial;
  }

  @override
  void dispose() {
    _provCtrl.dispose();
    super.dispose();
  }

  Future<void> _seleccionarFechas() async {
    final picked = await showDateRangePicker(
      context: context,
      firstDate: DateTime(2020),
      lastDate: DateTime.now(),
      initialDateRange: _rangoFechas,
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: ColorScheme.light(
              primary: AppColors.primary,
              onPrimary: Colors.white,
              onSurface: Colors.black87,
            ),
          ),
          child: child!,
        );
      },
    );
    if (picked != null) {
      setState(() => _rangoFechas = picked);
    }
  }

  @override
  Widget build(BuildContext context) {
    final viewInsets =
        EdgeInsets.only(bottom: MediaQuery.of(context).viewInsets.bottom);

    return Container(
      padding: const EdgeInsets.all(24).add(viewInsets),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text('Filtros Avanzados',
                  style:
                      TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
              IconButton(
                  icon: const Icon(Icons.close),
                  onPressed: () => Navigator.pop(context)),
            ],
          ),
          const Divider(),
          const SizedBox(height: 16),

          // 0. Filtro rápido: Solo con alertas
          Container(
            decoration: BoxDecoration(
              color: _soloAlertas ? Colors.orange[50] : Colors.grey[50],
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                color: _soloAlertas ? Colors.orange[300]! : Colors.grey[300]!,
              ),
            ),
            child: SwitchListTile(
              title: const Text(
                'Solo con alertas de stock',
                style: TextStyle(fontWeight: FontWeight.w600, fontSize: 14),
              ),
              subtitle: Text(
                'Muestra solo EPPs con talla baja o stock crítico',
                style: TextStyle(fontSize: 12, color: Colors.grey[600]),
              ),
              secondary: Icon(
                Icons.warning_amber_rounded,
                color: _soloAlertas ? Colors.orange : Colors.grey,
              ),
              value: _soloAlertas,
              activeColor: Colors.orange,
              onChanged: (val) => setState(() => _soloAlertas = val),
              contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
            ),
          ),
          const SizedBox(height: 24),

          // 1. Filtro por Proveedor
          const Text('Proveedor',
              style: TextStyle(fontWeight: FontWeight.w600)),
          const SizedBox(height: 8),
          TextField(
            controller: _provCtrl,
            decoration: InputDecoration(
              hintText: 'Ej. 3M, MSA...',
              prefixIcon: const Icon(Icons.business),
              border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12)),
              contentPadding: const EdgeInsets.symmetric(vertical: 12),
            ),
          ),
          const SizedBox(height: 24),

          // 2. Filtro por Fecha
          const Text('Fecha de Adquisición',
              style: TextStyle(fontWeight: FontWeight.w600)),
          const SizedBox(height: 8),
          InkWell(
            onTap: _seleccionarFechas,
            borderRadius: BorderRadius.circular(12),
            child: Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                border: Border.all(color: Colors.grey[400]!),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Row(
                children: [
                  const Icon(Icons.calendar_today, color: Colors.grey),
                  const SizedBox(width: 12),
                  Text(
                    _rangoFechas == null
                        ? 'Seleccionar rango de fechas'
                        : '${DateFormat('dd/MM/yyyy').format(_rangoFechas!.start)} - ${DateFormat('dd/MM/yyyy').format(_rangoFechas!.end)}',
                    style: TextStyle(
                      color: _rangoFechas == null
                          ? Colors.grey[600]
                          : Colors.black87,
                      fontWeight: _rangoFechas == null
                          ? FontWeight.normal
                          : FontWeight.w500,
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 24),

          // 3. Filtro por Rango de Costos
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text('Rango de Costos (S/)',
                  style: TextStyle(fontWeight: FontWeight.w600)),
              Switch(
                value: _activarCostos,
                activeColor: AppColors.primary,
                onChanged: (val) => setState(() => _activarCostos = val),
              ),
            ],
          ),
          if (_activarCostos) ...[
            RangeSlider(
              values: _rangoCostos,
              min: 0,
              max: 10000,
              divisions: 100,
              activeColor: AppColors.primary,
              inactiveColor: Colors.grey[300],
              labels: RangeLabels(
                'S/ ${_rangoCostos.start.toInt()}',
                'S/ ${_rangoCostos.end.toInt()}',
              ),
              onChanged: (values) => setState(() => _rangoCostos = values),
            ),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text('S/ ${_rangoCostos.start.toInt()}',
                    style: const TextStyle(color: Colors.grey)),
                Text('S/ ${_rangoCostos.end.toInt()}',
                    style: const TextStyle(color: Colors.grey)),
              ],
            ),
          ],

          const SizedBox(height: 32),

          // Botones de Acción
          Row(
            children: [
              Expanded(
                child: OutlinedButton(
                  onPressed: () {
                    setState(() {
                      _provCtrl.clear();
                      _rangoFechas = null;
                      _rangoCostos = const RangeValues(0, 5000);
                      _activarCostos = false;
                      _soloAlertas = false;
                    });
                  },
                  style: OutlinedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12)),
                  ),
                  child: const Text('Limpiar'),
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: ElevatedButton(
                  onPressed: () {
                    widget.onAplicar(
                        _provCtrl.text, _rangoFechas, _rangoCostos, _activarCostos, _soloAlertas);
                    Navigator.pop(context);
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primary,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12)),
                  ),
                  child: const Text('Aplicar Filtros'),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
        ],
      ),
    );
  }
}

// ── Helpers ────────────────────────────────────────────────────

class _Tag extends StatelessWidget {
  final String label;
  final Color color;
  const _Tag(this.label, this.color);

  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
        decoration: BoxDecoration(
            color: color.withOpacity(0.08),
            borderRadius: BorderRadius.circular(4)),
        child: Text(label,
            style: TextStyle(
                fontSize: 10, fontWeight: FontWeight.bold, color: color)),
      );
}

class _InfoItem extends StatelessWidget {
  final IconData icon;
  final String text;
  const _InfoItem(this.icon, this.text);

  @override
  Widget build(BuildContext context) => Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 12, color: Colors.grey[500]),
          const SizedBox(width: 4),
          Text(text,
              style: TextStyle(fontSize: 12, color: Colors.grey[700])),
        ],
      );
}

class _EmptyState extends StatelessWidget {
  const _EmptyState();
  @override
  Widget build(BuildContext context) => const Center(
        child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
          Icon(Icons.inventory_2_outlined, size: 64, color: Colors.grey),
          SizedBox(height: 16),
          Text('No se encontraron EPPs',
              style: TextStyle(fontSize: 18, color: Colors.grey)),
        ]),
      );
}

class _ErrorState extends StatelessWidget {
  final String message;
  final VoidCallback onRetry;
  const _ErrorState({required this.message, required this.onRetry});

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