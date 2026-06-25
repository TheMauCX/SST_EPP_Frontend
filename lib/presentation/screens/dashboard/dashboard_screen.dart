// ============================================================
// dashboard_screen.dart  —  Archivo principal (orquestador)
// CAMBIO: se añade tab "Historial Precios" (nuevo tab B).
// Tabs:
//   1. Gastos
//   2. Rotación
//   3. Precios EPP
//   4. Historial Precios   ← NUEVO
//   5. Valorización
//   6. Top Trabajadores
//   7. Compras
// ============================================================

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:sst_epp_web/core/constants/app_colors.dart';
import 'package:sst_epp_web/presentation/providers/reporte_provider.dart';
import 'package:sst_epp_web/presentation/providers/auth_provider.dart';
import 'package:sst_epp_web/presentation/providers/areas_provider.dart';

// Tabs
import 'tabs/gastos_tab.dart';
import 'tabs/rotacion_tab.dart';
import 'tabs/precios_epp_tab.dart';
import 'tabs/historial_precios_epp_tab.dart';
import 'tabs/valorizacion_tab.dart';
import 'tabs/top_trabajadores_tab.dart';
import 'tabs/frecuencia_compras_tab.dart';

// Widgets
import '../../widgets/app_sidebar.dart';

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen>
    with SingleTickerProviderStateMixin {
  final _scaffoldKey = GlobalKey<ScaffoldState>();
  bool _isSidebarOpen = true;

  int _mesesGastos = 12;
  int _mesesRotacion = 3;
  int? _areaFiltro;

  late TabController _tabCtrl;
  static const _tabs = [
    'Gastos',
    'Rotación',
    'Precios EPP',
    'Historial Precios',
    'Valorización',
    'Top Trabajadores',
    'Compras',
  ];

  @override
  void initState() {
    super.initState();
    _tabCtrl = TabController(length: _tabs.length, vsync: this);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final rp = context.read<ReporteProvider>();
      final ap = context.read<AreasProvider>();
      rp.cargarGastos(meses: _mesesGastos);
      rp.cargarRotacion(meses: _mesesRotacion);
      rp.cargarPreciosEpp();
      rp.cargarValorInventario();
      rp.cargarTrabajadoresMayorGasto();
      rp.cargarFrecuenciaCompras();
      ap.cargarAreas();
    });
  }

  @override
  void dispose() {
    _tabCtrl.dispose();
    super.dispose();
  }

  void _recargarTodo() {
    final rp = context.read<ReporteProvider>();
    rp.cargarGastos(meses: _mesesGastos, areaId: _areaFiltro);
    rp.cargarRotacion(meses: _mesesRotacion);
    rp.cargarPreciosEpp();
    rp.cargarValorInventario();
    rp.cargarTrabajadoresMayorGasto();
    rp.cargarFrecuenciaCompras();
  }

  @override
  Widget build(BuildContext context) {
    final isDesktop = MediaQuery.of(context).size.width > 900;
    final authProvider = context.watch<AuthProvider>();

    return Scaffold(
      key: _scaffoldKey,
      backgroundColor: Colors.grey[50],
      appBar: _buildAppBar(isDesktop),
      drawer: isDesktop
          ? null
          : Drawer(child: AppSidebar(auth: authProvider, selectedRoute: '/dashboard')),
      body: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (isDesktop)
            AnimatedContainer(
              duration: const Duration(milliseconds: 280),
              curve: Curves.easeInOut,
              width: _isSidebarOpen ? 260 : 0,
              child: SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                physics: const NeverScrollableScrollPhysics(),
                child: SizedBox(
                  width: 260,
                  child: Container(
                    color: Colors.white,
                    child: AppSidebar(auth: authProvider, selectedRoute: '/dashboard'),
                  ),
                ),
              ),
            ),
          Expanded(
            child: TabBarView(
              controller: _tabCtrl,
              children: [
                GastosTab(
                  meses: _mesesGastos,
                  areaId: _areaFiltro,
                  onMesesChanged: (m) {
                    setState(() => _mesesGastos = m);
                    context.read<ReporteProvider>().cargarGastos(
                        meses: m, areaId: _areaFiltro);
                  },
                  onAreaChanged: (id) {
                    setState(() => _areaFiltro = id);
                    context.read<ReporteProvider>().cargarGastos(
                        meses: _mesesGastos, areaId: id);
                  },
                ),
                RotacionTab(
                  meses: _mesesRotacion,
                  onMesesChanged: (m) {
                    setState(() => _mesesRotacion = m);
                    context.read<ReporteProvider>().cargarRotacion(meses: m);
                  },
                ),
                const PreciosEppTab(),
                // NUEVO: Tab de historial de precios por EPP
                const HistorialPreciosEppTab(),
                const ValorizacionTab(),
                const TopTrabajadoresTab(),
                const FrecuenciaComprasTab(),
              ],
            ),
          ),
        ],
      ),
    );
  }

  PreferredSizeWidget _buildAppBar(bool isDesktop) {
    return AppBar(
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
      title: const Text('Reportes y Estadísticas',
          style: TextStyle(fontWeight: FontWeight.bold)),
      actions: [
        IconButton(
          icon: const Icon(Icons.refresh),
          tooltip: 'Recargar todo',
          onPressed: _recargarTodo,
        ),
        const SizedBox(width: 8),
      ],
      bottom: TabBar(
        controller: _tabCtrl,
        isScrollable: true,
        labelColor: AppColors.primary,
        unselectedLabelColor: Colors.grey[600],
        indicatorColor: AppColors.primary,
        tabAlignment: TabAlignment.start,
        tabs: _tabs.map((t) => Tab(text: t)).toList(),
      ),
    );
  }
}