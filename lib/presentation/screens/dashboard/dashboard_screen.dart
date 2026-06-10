// ============================================================
// dashboard_screen.dart  —  Sprint 5
// CAMBIOS:
//   • Sidebar completo de navegación (igual que catálogo/inventario/áreas)
//   • Se elimina la flecha de retroceso del AppBar
//   • Botón "Comprar" movido a barra de filtros
//   • NUEVAS SECCIONES:
//     A — Precios actuales de todos los EPPs
//     B — Historial de precios (selector de EPP)
//     C — Valorización del inventario
//     D — Trabajadores con mayor gasto
//     E — Frecuencia de compras
// ============================================================

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../core/constants/app_colors.dart';
import '../../providers/reporte_provider.dart';
import '../../providers/auth_provider.dart';
import '../../providers/areas_provider.dart';
import '../../../data/models/reporte_model.dart';
import '../../../data/models/reporte_estadisticas_model.dart';

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen>
    with SingleTickerProviderStateMixin {
  final _scaffoldKey = GlobalKey<ScaffoldState>();
  bool _isSidebarOpen = true;

  // Filtros HU-14/15
  int _mesesGastos = 12;
  int _mesesRotacion = 3;
  int? _areaFiltro;

  // Pestaña activa
  late TabController _tabCtrl;
  static const _tabs = [
    'Gastos',
    'Rotación',
    'Precios EPP',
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
      // ── Sin automáticamente back-arrow: usamos AppBar sin leading en desktop ──
      appBar: AppBar(
        backgroundColor: Colors.white,
        foregroundColor: Colors.black87,
        elevation: 1,
        // automaticallyImplyLeading: false ← no usamos back, usamos el menú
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
      ),
      drawer: isDesktop
          ? null
          : Drawer(child: _buildSidebar(context, authProvider)),
      body: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // ── Sidebar (solo desktop) ──────────────────────────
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
                    child: _buildSidebar(context, authProvider),
                  ),
                ),
              ),
            ),
          // ── Contenido con tabs ──────────────────────────────
          Expanded(
            child: TabBarView(
              controller: _tabCtrl,
              children: [
                _GastosTab(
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
                _RotacionTab(
                  meses: _mesesRotacion,
                  onMesesChanged: (m) {
                    setState(() => _mesesRotacion = m);
                    context
                        .read<ReporteProvider>()
                        .cargarRotacion(meses: m);
                  },
                ),
                const _PreciosEppTab(),
                const _ValorizacionTab(),
                const _TopTrabajadoresTab(),
                const _FrecuenciaComprasTab(),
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
                  () => Navigator.pushReplacementNamed(
                      context, '/inventario')),
              _navItem(
                  Icons.business_outlined,
                  'Gestión de Áreas',
                  () =>
                      Navigator.pushReplacementNamed(context, '/areas')),
              _navItem(
                Icons.bar_chart_outlined,
                'Reportes',
                () {
                  if (MediaQuery.of(context).size.width <= 900) {
                    Navigator.pop(context);
                  }
                },
                selected: true,
              ),
            ],
          ),
        ),
        const Divider(height: 1),
        ListTile(
          leading: const Icon(Icons.logout, color: Colors.red),
          title: const Text('Cerrar Sesión',
              style: TextStyle(
                  color: Colors.red, fontWeight: FontWeight.bold)),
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
                    style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.red),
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
              fontWeight:
                  selected ? FontWeight.bold : FontWeight.w500,
              color: selected ? AppColors.primary : null)),
      tileColor:
          selected ? AppColors.primary.withOpacity(0.06) : null,
      onTap: onTap,
    );
  }
}

// ══════════════════════════════════════════════════════════════
// TAB 1: Gastos mensuales (HU-14)
// ══════════════════════════════════════════════════════════════

class _GastosTab extends StatelessWidget {
  final int meses;
  final int? areaId;
  final ValueChanged<int> onMesesChanged;
  final ValueChanged<int?> onAreaChanged;

  const _GastosTab({
    required this.meses,
    required this.areaId,
    required this.onMesesChanged,
    required this.onAreaChanged,
  });

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _SectionHeader(
            icon: Icons.monetization_on_outlined,
            title: 'Gasto mensual en EPPs',
            subtitle:
                'Cantidad entregada × costo unitario por mes',
            trailing: _FiltrosGastos(
              meses: meses,
              areaId: areaId,
              onMesesChanged: onMesesChanged,
              onAreaChanged: onAreaChanged,
            ),
          ),
          const SizedBox(height: 12),
          Consumer<ReporteProvider>(
            builder: (_, rp, __) {
              if (rp.isLoadingGastos) return const _LoadingCard();
              if (rp.gastos == null) {
                return const _EmptyCard(
                    icon: Icons.bar_chart,
                    message: 'Sin datos de gastos');
              }
              return _GastosCard(data: rp.gastos!);
            },
          ),
        ],
      ),
    );
  }
}

// ══════════════════════════════════════════════════════════════
// TAB 2: Rotación (HU-15)
// ══════════════════════════════════════════════════════════════

class _RotacionTab extends StatelessWidget {
  final int meses;
  final ValueChanged<int> onMesesChanged;

  const _RotacionTab(
      {required this.meses, required this.onMesesChanged});

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _SectionHeader(
            icon: Icons.rotate_right,
            title: 'Análisis de rotación de EPPs',
            subtitle:
                'Identifica qué EPPs se usan más y cuáles están inmovilizados',
            trailing: _SelectorMeses(
              valor: meses,
              opciones: const [1, 3, 6, 12],
              onChanged: onMesesChanged,
            ),
          ),
          const SizedBox(height: 12),
          Consumer<ReporteProvider>(
            builder: (_, rp, __) {
              if (rp.isLoadingRotacion)
                return const _LoadingCard();
              if (rp.rotacion == null) {
                return const _EmptyCard(
                    icon: Icons.analytics_outlined,
                    message: 'Sin datos de rotación');
              }
              return _RotacionSection(
                  data: rp.rotacion!, meses: meses);
            },
          ),
        ],
      ),
    );
  }
}

// ══════════════════════════════════════════════════════════════
// TAB 3: Precios actuales (A)
// ══════════════════════════════════════════════════════════════

class _PreciosEppTab extends StatelessWidget {
  const _PreciosEppTab();

  @override
  Widget build(BuildContext context) {
    return Consumer<ReporteProvider>(
      builder: (_, rp, __) {
        if (rp.isLoadingPrecios) {
          return const Center(child: CircularProgressIndicator());
        }
        if (rp.preciosEpp.isEmpty) {
          return const _EmptyCard(
              icon: Icons.price_change_outlined,
              message: 'Sin datos de precios');
        }
        return SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _SectionHeader(
                icon: Icons.price_change_outlined,
                title: 'Precio unitario actual por EPP',
                subtitle:
                    'Costo del lote más reciente de cada EPP — ordenado de mayor a menor',
              ),
              const SizedBox(height: 16),
              // Gráfico de barras horizontal + tabla
              _PreciosBarChart(items: rp.preciosEpp),
              const SizedBox(height: 24),
              _PreciosTabla(items: rp.preciosEpp),
            ],
          ),
        );
      },
    );
  }
}

class _PreciosBarChart extends StatelessWidget {
  final List<PrecioEppDTO> items;

  const _PreciosBarChart({required this.items});

  @override
  Widget build(BuildContext context) {
    final max = items.isEmpty
        ? 1.0
        : items.fold<double>(
            0, (m, e) => (e.costoUnitario ?? 0) > m ? (e.costoUnitario ?? 0) : m);
    final top = items.take(10).toList();

    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Top 10 EPPs más costosos',
                style: TextStyle(
                    fontWeight: FontWeight.bold,
                    color: Colors.grey[700])),
            const SizedBox(height: 14),
            ...top.map((item) {
              final ratio =
                  max > 0 ? (item.costoUnitario ?? 0) / max : 0.0;
              return Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: Row(children: [
                  SizedBox(
                    width: 140,
                    child: Text(
                      item.eppNombre,
                      style: const TextStyle(fontSize: 12),
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Stack(children: [
                      Container(
                        height: 22,
                        decoration: BoxDecoration(
                          color: Colors.grey[200],
                          borderRadius: BorderRadius.circular(4),
                        ),
                      ),
                      FractionallySizedBox(
                        widthFactor: ratio.clamp(0.0, 1.0),
                        child: Container(
                          height: 22,
                          decoration: BoxDecoration(
                            color: AppColors.primary.withOpacity(0.75),
                            borderRadius: BorderRadius.circular(4),
                          ),
                        ),
                      ),
                    ]),
                  ),
                  const SizedBox(width: 8),
                  SizedBox(
                    width: 70,
                    child: Text(
                      'S/. ${(item.costoUnitario ?? 0).toStringAsFixed(2)}',
                      style: const TextStyle(
                          fontSize: 12, fontWeight: FontWeight.bold),
                      textAlign: TextAlign.right,
                    ),
                  ),
                ]),
              );
            }),
          ],
        ),
      ),
    );
  }
}

class _PreciosTabla extends StatelessWidget {
  final List<PrecioEppDTO> items;

  const _PreciosTabla({required this.items});

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Lista completa (${items.length} EPPs)',
                style: TextStyle(
                    fontWeight: FontWeight.bold,
                    color: Colors.grey[700])),
            const SizedBox(height: 12),
            Table(
              columnWidths: const {
                0: FlexColumnWidth(3),
                1: FlexColumnWidth(2),
                2: FlexColumnWidth(2),
                3: FlexColumnWidth(2),
              },
              children: [
                TableRow(
                  decoration: BoxDecoration(color: Colors.grey[100]),
                  children: ['EPP', 'Costo unit.', 'Proveedor', 'Adquisición']
                      .map((h) => Padding(
                            padding: const EdgeInsets.all(8),
                            child: Text(h,
                                style: const TextStyle(
                                    fontWeight: FontWeight.bold,
                                    fontSize: 12)),
                          ))
                      .toList(),
                ),
                ...items.map((item) => TableRow(
                      children: [
                        _cell(item.eppNombre),
                        _cell(
                            'S/. ${(item.costoUnitario ?? 0).toStringAsFixed(2)}',
                            bold: true,
                            color: AppColors.primary),
                        _cell(item.proveedor ?? '—'),
                        _cell(item.fechaAdquisicion ?? '—'),
                      ],
                    )),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _cell(String text,
      {bool bold = false, Color? color}) {
    return Padding(
      padding: const EdgeInsets.all(8),
      child: Text(
        text,
        style: TextStyle(
          fontSize: 12,
          fontWeight: bold ? FontWeight.bold : FontWeight.normal,
          color: color,
        ),
        overflow: TextOverflow.ellipsis,
      ),
    );
  }
}

// ══════════════════════════════════════════════════════════════
// TAB 4: Valorización del inventario (C)
// ══════════════════════════════════════════════════════════════

class _ValorizacionTab extends StatelessWidget {
  const _ValorizacionTab();

  @override
  Widget build(BuildContext context) {
    return Consumer<ReporteProvider>(
      builder: (_, rp, __) {
        if (rp.isLoadingValor) {
          return const Center(child: CircularProgressIndicator());
        }
        final data = rp.valorInventario;
        if (data == null) {
          return const _EmptyCard(
              icon: Icons.account_balance_wallet_outlined,
              message: 'Sin datos de valorización');
        }
        return SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _SectionHeader(
                icon: Icons.account_balance_wallet_outlined,
                title: 'Valorización del inventario central',
                subtitle:
                    'Capital inmovilizado en stock: cantidad × costo unitario',
              ),
              const SizedBox(height: 12),
              // KPIs
              Row(children: [
                Expanded(
                  child: _KpiCard(
                    label: 'Valor total',
                    value:
                        'S/. ${data.valorTotalCentral.toStringAsFixed(2)}',
                    color: AppColors.primary,
                    icon: Icons.attach_money,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _KpiCard(
                    label: 'Tipos de EPP',
                    value: '${data.totalEppsEnStock}',
                    color: AppColors.info,
                    icon: Icons.category_outlined,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _KpiCard(
                    label: 'Unidades totales',
                    value: '${data.totalUnidadesCentral}',
                    color: AppColors.success,
                    icon: Icons.inventory_2_outlined,
                  ),
                ),
              ]),
              const SizedBox(height: 16),
              // Tabla de desglose
              Card(
                elevation: 2,
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12)),
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text('Desglose por EPP',
                          style: TextStyle(
                              fontWeight: FontWeight.bold)),
                      const SizedBox(height: 12),
                      Table(
                        columnWidths: const {
                          0: FlexColumnWidth(3),
                          1: FlexColumnWidth(1.5),
                          2: FlexColumnWidth(1.5),
                          3: FlexColumnWidth(2),
                          4: FlexColumnWidth(1),
                        },
                        children: [
                          TableRow(
                            decoration:
                                BoxDecoration(color: Colors.grey[100]),
                            children: [
                              'EPP',
                              'Unidades',
                              'Costo unit.',
                              'Valor total',
                              '%'
                            ]
                                .map((h) => Padding(
                                      padding: const EdgeInsets.all(8),
                                      child: Text(h,
                                          style: const TextStyle(
                                              fontWeight: FontWeight.bold,
                                              fontSize: 12)),
                                    ))
                                .toList(),
                          ),
                          ...data.detallePorEpp.map((d) => TableRow(
                                children: [
                                  _tvCell(d.eppNombre),
                                  _tvCell('${d.totalUnidades}'),
                                  _tvCell(d.costoUnitario != null
                                      ? 'S/. ${d.costoUnitario!.toStringAsFixed(2)}'
                                      : '—'),
                                  _tvCell(
                                      'S/. ${d.valorTotal.toStringAsFixed(2)}',
                                      bold: true,
                                      color: AppColors.primary),
                                  _tvCell(d.porcentajeValor != null
                                      ? '${d.porcentajeValor!.toStringAsFixed(1)}%'
                                      : '—'),
                                ],
                              )),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _tvCell(String text,
      {bool bold = false, Color? color}) {
    return Padding(
      padding: const EdgeInsets.all(8),
      child: Text(text,
          style: TextStyle(
              fontSize: 12,
              fontWeight:
                  bold ? FontWeight.bold : FontWeight.normal,
              color: color),
          overflow: TextOverflow.ellipsis),
    );
  }
}

// ══════════════════════════════════════════════════════════════
// TAB 5: Top trabajadores mayor gasto (D)
// ══════════════════════════════════════════════════════════════

class _TopTrabajadoresTab extends StatelessWidget {
  const _TopTrabajadoresTab();

  @override
  Widget build(BuildContext context) {
    return Consumer<ReporteProvider>(
      builder: (_, rp, __) {
        if (rp.isLoadingMayorGasto) {
          return const Center(child: CircularProgressIndicator());
        }
        final data = rp.trabajadoresMayorGasto;
        if (data == null || data.ranking.isEmpty) {
          return const _EmptyCard(
              icon: Icons.person_outline,
              message: 'Sin datos de trabajadores');
        }
        return SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: _SectionHeader(
                      icon: Icons.emoji_events_outlined,
                      title: 'Trabajadores con mayor gasto en EPPs',
                      subtitle:
                          'Ranking por valor total de EPPs recibidos (cantidad × precio unitario)',
                    ),
                  ),
                  const SizedBox(width: 16),
                  // Selector top N
                  Row(children: [
                    Text('Mostrar top:',
                        style: TextStyle(
                            fontSize: 13, color: Colors.grey[600])),
                    const SizedBox(width: 6),
                    DropdownButton<int>(
                      value: rp.topMayorGasto,
                      underline: const SizedBox(),
                      style: const TextStyle(
                          fontSize: 13, color: Colors.black87),
                      items: [5, 10, 20]
                          .map((n) => DropdownMenuItem(
                              value: n,
                              child: Text('$n')))
                          .toList(),
                      onChanged: (v) {
                        if (v != null) {
                          context
                              .read<ReporteProvider>()
                              .cargarTrabajadoresMayorGasto(top: v);
                        }
                      },
                    ),
                  ]),
                ],
              ),
              const SizedBox(height: 8),
              // Total
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: AppColors.primary.withOpacity(0.06),
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(
                      color: AppColors.primary.withOpacity(0.2)),
                ),
                child: Row(children: [
                  const Icon(Icons.summarize_outlined,
                      color: AppColors.primary, size: 18),
                  const SizedBox(width: 10),
                  Text(
                    'Valor total entregado: S/. ${data.valorTotalEntregado.toStringAsFixed(2)}',
                    style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        color: AppColors.primary),
                  ),
                ]),
              ),
              const SizedBox(height: 16),
              ...data.ranking.asMap().entries.map((e) {
                final i = e.key;
                final item = e.value;
                final barRatio = data.valorTotalEntregado > 0
                    ? item.valorAcumulado / data.valorTotalEntregado
                    : 0.0;
                return Card(
                  margin: const EdgeInsets.only(bottom: 10),
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10)),
                  child: Padding(
                    padding: const EdgeInsets.all(14),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(children: [
                          // Posición
                          Container(
                            width: 32, height: 32,
                            decoration: BoxDecoration(
                              color: i == 0
                                  ? Colors.amber
                                  : i == 1
                                      ? Colors.grey[400]!
                                      : i == 2
                                          ? Colors.brown[300]!
                                          : AppColors.primary
                                              .withOpacity(0.1),
                              shape: BoxShape.circle,
                            ),
                            child: Center(
                              child: Text(
                                '${i + 1}',
                                style: TextStyle(
                                    fontWeight: FontWeight.bold,
                                    fontSize: 13,
                                    color: i < 3
                                        ? Colors.white
                                        : AppColors.primary),
                              ),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment:
                                  CrossAxisAlignment.start,
                              children: [
                                Text(item.nombreCompleto,
                                    style: const TextStyle(
                                        fontWeight: FontWeight.bold,
                                        fontSize: 14)),
                                Text(
                                    'DNI: ${item.dni}  ·  ${item.areaNombre}',
                                    style: TextStyle(
                                        fontSize: 12,
                                        color: Colors.grey[600])),
                              ],
                            ),
                          ),
                          Column(
                            crossAxisAlignment:
                                CrossAxisAlignment.end,
                            children: [
                              Text(
                                'S/. ${item.valorAcumulado.toStringAsFixed(2)}',
                                style: const TextStyle(
                                    fontSize: 16,
                                    fontWeight: FontWeight.bold,
                                    color: AppColors.primary),
                              ),
                              Text(
                                '${item.totalEntregas} entregas',
                                style: TextStyle(
                                    fontSize: 11,
                                    color: Colors.grey[500]),
                              ),
                            ],
                          ),
                        ]),
                        const SizedBox(height: 10),
                        // Barra proporcional
                        ClipRRect(
                          borderRadius: BorderRadius.circular(4),
                          child: LinearProgressIndicator(
                            value: barRatio.clamp(0.0, 1.0),
                            minHeight: 6,
                            backgroundColor: Colors.grey[200],
                            valueColor: AlwaysStoppedAnimation<Color>(
                              i == 0
                                  ? Colors.amber
                                  : AppColors.primary,
                            ),
                          ),
                        ),
                        if (item.porcentaje != null)
                          Align(
                            alignment: Alignment.centerRight,
                            child: Text(
                              '${item.porcentaje!.toStringAsFixed(1)}% del total',
                              style: TextStyle(
                                  fontSize: 10,
                                  color: Colors.grey[500]),
                            ),
                          ),
                      ],
                    ),
                  ),
                );
              }),
            ],
          ),
        );
      },
    );
  }
}

// ══════════════════════════════════════════════════════════════
// TAB 6: Frecuencia de compras (E)
// ══════════════════════════════════════════════════════════════

class _FrecuenciaComprasTab extends StatelessWidget {
  const _FrecuenciaComprasTab();

  @override
  Widget build(BuildContext context) {
    return Consumer<ReporteProvider>(
      builder: (_, rp, __) {
        if (rp.isLoadingFrecuencia) {
          return const Center(child: CircularProgressIndicator());
        }
        final data = rp.frecuenciaCompras;
        if (data == null || data.epps.isEmpty) {
          return const _EmptyCard(
              icon: Icons.shopping_cart_outlined,
              message: 'Sin datos de compras');
        }
        return SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _SectionHeader(
                icon: Icons.shopping_cart_outlined,
                title: 'EPPs más comprados',
                subtitle:
                    'Frecuencia en facturas, unidades totales y gasto histórico acumulado',
              ),
              const SizedBox(height: 16),
              Card(
                elevation: 2,
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12)),
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Table(
                    columnWidths: const {
                      0: FixedColumnWidth(36),
                      1: FlexColumnWidth(3),
                      2: FlexColumnWidth(1.5),
                      3: FlexColumnWidth(1.5),
                      4: FlexColumnWidth(2),
                    },
                    children: [
                      TableRow(
                        decoration:
                            BoxDecoration(color: Colors.grey[100]),
                        children: ['#', 'EPP', 'Facturas', 'Unidades', 'Gasto total']
                            .map((h) => Padding(
                                  padding: const EdgeInsets.all(8),
                                  child: Text(h,
                                      style: const TextStyle(
                                          fontWeight: FontWeight.bold,
                                          fontSize: 12)),
                                ))
                            .toList(),
                      ),
                      ...data.epps.asMap().entries.map((e) {
                        final i = e.key;
                        final item = e.value;
                        return TableRow(
                          decoration: BoxDecoration(
                              color: i.isEven
                                  ? Colors.transparent
                                  : Colors.grey[50]),
                          children: [
                            Padding(
                              padding: const EdgeInsets.all(8),
                              child: Text('${i + 1}',
                                  style: TextStyle(
                                      fontSize: 12,
                                      color: Colors.grey[500])),
                            ),
                            Padding(
                              padding: const EdgeInsets.all(8),
                              child: Text(item.eppNombre,
                                  style: const TextStyle(
                                      fontSize: 12,
                                      fontWeight: FontWeight.w500),
                                  overflow: TextOverflow.ellipsis),
                            ),
                            Padding(
                              padding: const EdgeInsets.all(8),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Container(
                                    padding: const EdgeInsets.symmetric(
                                        horizontal: 7, vertical: 3),
                                    decoration: BoxDecoration(
                                        color: AppColors.info
                                            .withOpacity(0.1),
                                        borderRadius:
                                            BorderRadius.circular(8)),
                                    child: Text(
                                      '${item.vecesComprado}',
                                      style: const TextStyle(
                                          fontSize: 12,
                                          fontWeight: FontWeight.bold,
                                          color: AppColors.info),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            Padding(
                              padding: const EdgeInsets.all(8),
                              child: Text(
                                '${item.totalUnidadesCompradas}',
                                style: const TextStyle(fontSize: 12),
                              ),
                            ),
                            Padding(
                              padding: const EdgeInsets.all(8),
                              child: Text(
                                'S/. ${item.gastoTotalHistorico.toStringAsFixed(2)}',
                                style: const TextStyle(
                                    fontSize: 12,
                                    fontWeight: FontWeight.bold,
                                    color: AppColors.success),
                              ),
                            ),
                          ],
                        );
                      }),
                    ],
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

// ══════════════════════════════════════════════════════════════
// Widgets reutilizados del dashboard anterior
// ══════════════════════════════════════════════════════════════

class _GastosCard extends StatelessWidget {
  final DashboardGastosResponse data;

  const _GastosCard({required this.data});

  @override
  Widget build(BuildContext context) {
    final maxGasto = data.maxGasto;

    return Card(
      elevation: 2,
      shape:
          RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Wrap(
              spacing: 24,
              runSpacing: 8,
              children: [
                _KpiSmall(
                    label: 'Total acumulado',
                    value:
                        'S/. ${data.totalAcumulado.toStringAsFixed(2)}',
                    color: AppColors.primary),
                _KpiSmall(
                    label: 'Filtro',
                    value: data.filtroArea,
                    color: Colors.blueGrey),
                _KpiSmall(
                    label: 'Meses',
                    value: '${data.gastosMensuales.length}',
                    color: Colors.grey),
              ],
            ),
            const SizedBox(height: 24),
            SizedBox(
              height: 200,
              child: data.gastosMensuales.isEmpty
                  ? const Center(child: Text('Sin datos'))
                  : _BarChart(
                      items: data.gastosMensuales,
                      maxValue: maxGasto),
            ),
          ],
        ),
      ),
    );
  }
}

class _BarChart extends StatelessWidget {
  final List<GastoMensualDTO> items;
  final double maxValue;

  const _BarChart({required this.items, required this.maxValue});

  @override
  Widget build(BuildContext context) {
    if (maxValue == 0) {
      return const Center(
          child: Text('Sin gastos registrados',
              style: TextStyle(color: Colors.grey)));
    }

    return Row(
      crossAxisAlignment: CrossAxisAlignment.end,
      children: items.map((g) {
        final ratio = maxValue > 0 ? g.totalGasto / maxValue : 0.0;
        return Expanded(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 3),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                if (g.totalGasto > 0)
                  Text(
                    'S/.${_fmt(g.totalGasto)}',
                    style: const TextStyle(
                        fontSize: 9, fontWeight: FontWeight.bold),
                    textAlign: TextAlign.center,
                  ),
                const SizedBox(height: 2),
                AnimatedContainer(
                  duration: const Duration(milliseconds: 600),
                  height: ratio * 160,
                  decoration: BoxDecoration(
                    color: AppColors.primary.withOpacity(0.8),
                    borderRadius:
                        const BorderRadius.vertical(top: Radius.circular(4)),
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  _shortMonth(g.mesNombre),
                  style: const TextStyle(fontSize: 10, color: Colors.grey),
                  textAlign: TextAlign.center,
                ),
              ],
            ),
          ),
        );
      }).toList(),
    );
  }

  String _fmt(double v) {
    if (v >= 1000) return '${(v / 1000).toStringAsFixed(1)}k';
    return v.toStringAsFixed(0);
  }

  String _shortMonth(String full) =>
      full.length >= 3 ? full.substring(0, 3) : full;
}

class _RotacionSection extends StatelessWidget {
  final RotacionConsumoResponse data;
  final int meses;

  const _RotacionSection({required this.data, required this.meses});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        LayoutBuilder(builder: (_, c) {
          final isWide = c.maxWidth > 600;
          if (isWide) {
            return Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(child: _RotTable(data: data, meses: meses, alta: true)),
                const SizedBox(width: 16),
                Expanded(child: _RotTable(data: data, meses: meses, alta: false)),
              ],
            );
          }
          return Column(children: [
            _RotTable(data: data, meses: meses, alta: true),
            const SizedBox(height: 12),
            _RotTable(data: data, meses: meses, alta: false),
          ]);
        }),
        const SizedBox(height: 8),
        Text(
          'Período analizado desde: ${data.periodoDesde}',
          style: TextStyle(fontSize: 11, color: Colors.grey[500]),
        ),
      ],
    );
  }
}

class _RotTable extends StatelessWidget {
  final RotacionConsumoResponse data;
  final int meses;
  final bool alta;

  const _RotTable(
      {required this.data, required this.meses, required this.alta});

  @override
  Widget build(BuildContext context) {
    final items = alta ? data.mayorRotacion : data.inmovilizados;
    final color = alta ? AppColors.success : AppColors.warning;

    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(children: [
              Icon(
                  alta ? Icons.trending_up : Icons.inventory_2_outlined,
                  color: color,
                  size: 20),
              const SizedBox(width: 8),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                        alta
                            ? 'Mayor rotación'
                            : 'EPPs inmovilizados',
                        style: const TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 14)),
                    Text(
                        alta
                            ? 'Más entregas en $meses mes(es)'
                            : 'Sin entregas en $meses mes(es)',
                        style: TextStyle(
                            fontSize: 11, color: Colors.grey[600])),
                  ],
                ),
              ),
            ]),
            const Divider(height: 16),
            if (items.isEmpty)
              Padding(
                padding:
                    const EdgeInsets.symmetric(vertical: 16),
                child: Center(
                  child: Text(
                    alta
                        ? 'Sin datos de rotación'
                        : '¡Todos los EPPs tuvieron movimiento!',
                    style: TextStyle(
                        color: Colors.grey[500], fontSize: 13),
                    textAlign: TextAlign.center,
                  ),
                ),
              )
            else
              ...items.take(10).toList().asMap().entries.map((e) {
                final i = e.key;
                return Container(
                  padding: const EdgeInsets.symmetric(
                      vertical: 8, horizontal: 4),
                  decoration: BoxDecoration(
                    border: i < items.length - 1
                        ? Border(
                            bottom: BorderSide(
                                color: Colors.grey.shade100))
                        : null,
                  ),
                  child: Row(children: [
                    Container(
                      width: 24, height: 24,
                      decoration: BoxDecoration(
                        color: color.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(4),
                      ),
                      child: Center(
                        child: Text('${i + 1}',
                            style: TextStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.bold,
                                color: color)),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        alta
                            ? (data.mayorRotacion[i]).nombreEpp
                            : (data.inmovilizados[i]).nombreEpp,
                        style: const TextStyle(fontSize: 13),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    if (alta)
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 7, vertical: 3),
                        decoration: BoxDecoration(
                          color: color.withOpacity(0.1),
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Text(
                          '${data.mayorRotacion[i].totalEntregado} entregas',
                          style: TextStyle(
                              fontSize: 10,
                              fontWeight: FontWeight.bold,
                              color: color),
                        ),
                      ),
                  ]),
                );
              }),
          ],
        ),
      ),
    );
  }
}

// ── Widgets auxiliares genéricos ──────────────────────────────

class _SectionHeader extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final Widget? trailing;

  const _SectionHeader({
    required this.icon,
    required this.title,
    required this.subtitle,
    this.trailing,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, color: AppColors.primary, size: 22),
        const SizedBox(width: 10),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(title,
                  style: const TextStyle(
                      fontSize: 18, fontWeight: FontWeight.bold)),
              Text(subtitle,
                  style: TextStyle(
                      fontSize: 12, color: Colors.grey[600])),
            ],
          ),
        ),
        if (trailing != null) trailing!,
      ],
    );
  }
}

class _KpiCard extends StatelessWidget {
  final String label;
  final String value;
  final Color color;
  final IconData icon;

  const _KpiCard({
    required this.label,
    required this.value,
    required this.color,
    required this.icon,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: color.withOpacity(0.08),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: color.withOpacity(0.25)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: color, size: 18),
          const SizedBox(height: 6),
          Text(value,
              style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: color)),
          Text(label,
              style: TextStyle(
                  fontSize: 10, color: Colors.grey[600])),
        ],
      ),
    );
  }
}

class _KpiSmall extends StatelessWidget {
  final String label;
  final String value;
  final Color color;

  const _KpiSmall(
      {required this.label,
      required this.value,
      required this.color});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label,
            style: TextStyle(fontSize: 11, color: Colors.grey[500])),
        Text(value,
            style: TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.bold,
                color: color)),
      ],
    );
  }
}

class _SelectorMeses extends StatelessWidget {
  final int valor;
  final List<int> opciones;
  final ValueChanged<int> onChanged;

  const _SelectorMeses(
      {required this.valor,
      required this.opciones,
      required this.onChanged});

  @override
  Widget build(BuildContext context) {
    return DropdownButton<int>(
      value: valor,
      underline: const SizedBox(),
      style: const TextStyle(fontSize: 13, color: Colors.black87),
      items: opciones
          .map((m) => DropdownMenuItem(
              value: m,
              child: Text('$m mes${m > 1 ? 'es' : ''}')))
          .toList(),
      onChanged: (v) => v != null ? onChanged(v) : null,
    );
  }
}

class _FiltrosGastos extends StatelessWidget {
  final int meses;
  final int? areaId;
  final ValueChanged<int> onMesesChanged;
  final ValueChanged<int?> onAreaChanged;

  const _FiltrosGastos({
    required this.meses,
    required this.areaId,
    required this.onMesesChanged,
    required this.onAreaChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Consumer<AreasProvider>(
      builder: (_, ap, __) => Wrap(
        spacing: 8,
        crossAxisAlignment: WrapCrossAlignment.center,
        children: [
          _SelectorMeses(
            valor: meses,
            opciones: const [3, 6, 12, 24],
            onChanged: onMesesChanged,
          ),
          DropdownButton<int?>(
            value: areaId,
            underline: const SizedBox(),
            style:
                const TextStyle(fontSize: 13, color: Colors.black87),
            hint: const Text('Todas las áreas',
                style: TextStyle(fontSize: 13)),
            items: [
              const DropdownMenuItem<int?>(
                  value: null,
                  child: Text('Todas las áreas')),
              ...ap.areas.map((a) => DropdownMenuItem<int?>(
                    value: a.areaId,
                    child: Text(a.nombreArea,
                        overflow: TextOverflow.ellipsis),
                  )),
            ],
            onChanged: onAreaChanged,
          ),
        ],
      ),
    );
  }
}

class _LoadingCard extends StatelessWidget {
  const _LoadingCard();

  @override
  Widget build(BuildContext context) {
    return const Card(
      child: Padding(
        padding: EdgeInsets.all(40),
        child: Center(child: CircularProgressIndicator()),
      ),
    );
  }
}

class _EmptyCard extends StatelessWidget {
  final IconData icon;
  final String message;

  const _EmptyCard({required this.icon, required this.message});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(40),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, size: 64, color: Colors.grey[400]),
            const SizedBox(height: 16),
            Text(message,
                style: TextStyle(
                    color: Colors.grey[600], fontSize: 15)),
          ],
        ),
      ),
    );
  }
}