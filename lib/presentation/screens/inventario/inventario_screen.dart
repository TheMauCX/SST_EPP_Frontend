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
import '../../widgets/app_sidebar.dart';
import 'widgets/stats_bar.dart';
import 'widgets/agrupado_card.dart';
import 'widgets/filter_sheet.dart';
import 'widgets/inventario_empty_states.dart';

class InventarioScreen extends StatefulWidget {
  const InventarioScreen({super.key});

  @override
  State<InventarioScreen> createState() => _InventarioScreenState();
}

class _InventarioScreenState extends State<InventarioScreen> {
  final _scaffoldKey = GlobalKey<ScaffoldState>();
  bool _isSidebarOpen = true;

  final _searchCtrl = TextEditingController();
  String _searchQuery = '';

  String? _filtroProveedor;
  DateTimeRange? _filtroFecha;
  RangeValues? _filtroCostos;  // null = usa el rango dinámico del provider
  bool _isFiltroCostosActivo = false;
  bool _soloConAlertas = false;

  int _paginaActual0 = 0;
  int _totalPaginas = 1;
  int _totalElementos = 0;
  final int _tamanioPagina = 10;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final provider = context.read<InventarioProvider>();
      provider.fetchAlertasStockBajo();
      provider.fetchRangoCostos(); // calcula rango real de costos
      _loadData(page: 1);
    });
  }

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  Future<void> _loadData({int page = 1}) async {
    final provider = context.read<InventarioProvider>();

    await provider.fetchInventarioCentral(
      page: page,
      search: _searchQuery,
      proveedor: _filtroProveedor,
      fechaInicio: _filtroFecha?.start,
      fechaFin: _filtroFecha?.end,
      costoMin: _isFiltroCostosActivo ? _filtroCostos?.start : null,
      costoMax: _isFiltroCostosActivo ? _filtroCostos?.end : null,
      soloConAlertas: _soloConAlertas,
    );

    if (mounted) {
      setState(() {
        _paginaActual0 = provider.currentPage - 1;
        _totalPaginas = provider.totalPages;
        _totalElementos = provider.inventarioAgrupado.length;
      });
    }
  }

  void _abrirFiltros() {
    final invProvider = context.read<InventarioProvider>();
    final rangoMin = invProvider.costoGlobalMin;
    final rangoMax = invProvider.costoGlobalMax;
    // El valor actual del filtro: si es null, inicializamos al rango completo
    final costosActual = _filtroCostos ?? RangeValues(rangoMin, rangoMax);

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
      builder: (context) => FilterSheet(
        proveedorInicial: _filtroProveedor,
        fechaInicial: _filtroFecha,
        costosInicial: costosActual,
        isCostosActivoInicial: _isFiltroCostosActivo,
        soloConAlertasInicial: _soloConAlertas,
        costoRangoMin: rangoMin,
        costoRangoMax: rangoMax,
        onAplicar: (proveedor, fechas, costos, isCostosActivo, soloAlertas) {
          setState(() {
            _filtroProveedor =
                proveedor?.trim().isEmpty == true ? null : proveedor;
            _filtroFecha = fechas;
            _filtroCostos = costos;
            _isFiltroCostosActivo = isCostosActivo;
            _soloConAlertas = soloAlertas;
          });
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
        context.read<InventarioProvider>().fetchAlertasStockBajo();
      }
    });
    _loadData(page: 1);
  }

  void _navegarADetalle(InventarioAgrupadoModel item) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => InventarioDetalleTallasScreen(item: item),
      ),
    ).then((_) {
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
          : Drawer(child: AppSidebar(auth: authProvider, selectedRoute: '/inventario')),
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
                    child: AppSidebar(auth: authProvider, selectedRoute: '/inventario'),
                  ),
                ),
              ),
            ),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                StatsBar(provider: invProvider),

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
                            label: const Text(
                              'Solo con alertas  •  ● Talla baja  ● Crítico',
                              style: TextStyle(fontSize: 12),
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
                              'S/ ${_filtroCostos?.start.toInt() ?? 0} - S/ ${_filtroCostos?.end.toInt() ?? 0}',
                            ),
                            onDeleted: () => _removerFiltro('costo'),
                            backgroundColor: Colors.blue[50],
                          ),
                      ],
                    ),
                  ),

                Expanded(
                  child: invProvider.isLoading
                      ? const Center(child: CircularProgressIndicator())
                      : invProvider.error != null
                          ? ErrorStateWidget(
                              message: invProvider.error!,
                              onRetry: () =>
                                  _loadData(page: _paginaActual0 + 1),
                            )
                          : invProvider.inventarioAgrupado.isEmpty
                              ? const EmptyState()
                              : ListView.builder(
                                  padding: const EdgeInsets.symmetric(
                                      horizontal: 16),
                                  itemCount:
                                      invProvider.inventarioAgrupado.length,
                                  itemBuilder: (context, index) {
                                    final item =
                                        invProvider.inventarioAgrupado[index];
                                    return AgrupadoCard(
                                      item: item,
                                      onDetalle: () =>
                                          _navegarADetalle(item),
                                    );
                                  },
                                ),
                ),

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
}