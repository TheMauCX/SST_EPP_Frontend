// ============================================================
// inventario_screen.dart  —  Sprint 4b
// Filtros: búsqueda, proveedor, estado, sort alfabético,
//          filter stock bajo — chips visibles y responsivos.
// Navigation Drawer consistente con el resto.
// ============================================================

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../data/models/inventario_central_model.dart';
import '../../providers/inventario_provider.dart';
import '../../providers/auth_provider.dart';
import '../../../core/constants/app_colors.dart';
import 'registrar_compra_screen.dart';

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
  String? _proveedor = 'Todos';
  String? _estado = 'Todos';

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<InventarioProvider>().cargarInventario();
    });
  }

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  List<String> _getProveedores(List<InventarioCentral> inv) {
    final set = <String>{'Todos'};
    for (final i in inv) {
      if (i.proveedor?.isNotEmpty == true) set.add(i.proveedor!);
    }
    return set.toList()..sort();
  }

  List<String> _getEstados(List<InventarioCentral> inv) {
    final set = <String>{'Todos'};
    for (final i in inv) { set.add(i.estadoNombre); }
    return set.toList()..sort();
  }

  @override
  Widget build(BuildContext context) {
    final authProvider = context.watch<AuthProvider>();
    final isDesktop = MediaQuery.of(context).size.width > 900;

    return Scaffold(
      key: _scaffoldKey,
      backgroundColor: Colors.grey[100],
      appBar: AppBar(
        backgroundColor: Colors.white,
        foregroundColor: Colors.black87,
        elevation: 1,
        leading: IconButton(
          icon: const Icon(Icons.menu),
          onPressed: () {
            if (isDesktop) setState(() => _isSidebarOpen = !_isSidebarOpen);
            else _scaffoldKey.currentState?.openDrawer();
          },
        ),
        title: const Text('Inventario Central',
            style: TextStyle(fontWeight: FontWeight.bold)),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            tooltip: 'Actualizar',
            onPressed: () {
              final p = context.read<InventarioProvider>();
              p.cargarInventario(sort: p.sort, filter: p.filter);
            },
          ),
          const SizedBox(width: 8),
        ],
      ),
      drawer: isDesktop ? null
          : Drawer(child: _buildSidebar(context, authProvider)),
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
                    child: _buildSidebar(context, authProvider),
                  ),
                ),
              ),
            ),
          Expanded(child: _buildContent(context, isDesktop)),
        ],
      ),
      floatingActionButton: !isDesktop
          ? FloatingActionButton.extended(
              onPressed: _irACompras,
              icon: const Icon(Icons.add_shopping_cart),
              label: const Text('Comprar'),
            )
          : null,
    );
  }

  void _irACompras() {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => const RegistrarCompraScreen()),
    ).then((_) {
      final p = context.read<InventarioProvider>();
      p.cargarInventario(sort: p.sort, filter: p.filter);
    });
  }

  // ── Sidebar ────────────────────────────────────────────────

  Widget _buildSidebar(BuildContext context, AuthProvider auth) {
    final user = auth.user;
    return Column(
      children: [
        UserAccountsDrawerHeader(
          decoration: BoxDecoration(color: Colors.blueGrey[900]),
          accountName: Text(user?.nombreUsuario ?? 'Usuario',
              style: const TextStyle(fontWeight: FontWeight.bold)),
          accountEmail: Text(user?.displayRole ?? '',
              style: const TextStyle(color: Colors.amber)),
          currentAccountPicture: CircleAvatar(
            backgroundColor: Colors.white,
            child: Text(
              (user?.nombreUsuario.isNotEmpty == true)
                  ? user!.nombreUsuario[0].toUpperCase() : 'U',
              style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold,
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
              _navItem(Icons.book_outlined, 'Catálogo de EPPs',
                  () => Navigator.pushReplacementNamed(context, '/catalogo')),
              _navItem(Icons.inventory_2_outlined, 'Inventario Central',
                  () { if (MediaQuery.of(context).size.width <= 900) Navigator.pop(context); },
                  selected: true),
              _navItem(Icons.business_outlined, 'Gestión de Áreas',
                  () => Navigator.pushReplacementNamed(context, '/areas')),
              _navItem(Icons.bar_chart_outlined, 'Reportes',
                  () => Navigator.pushReplacementNamed(context, '/dashboard')),
            ],
          ),
        ),
        const Divider(height: 1),
        ListTile(
          leading: const Icon(Icons.logout, color: Colors.red),
          title: const Text('Cerrar Sesión',
              style: TextStyle(color: Colors.red, fontWeight: FontWeight.bold)),
          onTap: () async {
            final ok = await showDialog<bool>(
              context: context,
              builder: (ctx) => AlertDialog(
                title: const Text('Cerrar Sesión'),
                content: const Text('¿Deseas salir del sistema?'),
                actions: [
                  TextButton(onPressed: () => Navigator.pop(ctx, false),
                      child: const Text('Cancelar')),
                  ElevatedButton(
                    onPressed: () => Navigator.pop(ctx, true),
                    style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
                    child: const Text('Salir', style: TextStyle(color: Colors.white)),
                  ),
                ],
              ),
            );
            if (ok == true && context.mounted) {
              await auth.logout();
              if (context.mounted) Navigator.pushReplacementNamed(context, '/');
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

  // ── Contenido ──────────────────────────────────────────────

  Widget _buildContent(BuildContext context, bool isDesktop) {
    return Consumer<InventarioProvider>(
      builder: (_, provider, __) {
        if (provider.isLoading) {
          return const Center(child: CircularProgressIndicator());
        }
        if (provider.errorMessage != null && provider.inventario.isEmpty) {
          return Center(child: Text('Error: ${provider.errorMessage}',
              style: const TextStyle(color: Colors.red)));
        }

        final proveedores = _getProveedores(provider.inventario);
        final estados = _getEstados(provider.inventario);

        final filtrado = provider.inventario.where((item) {
          final q = _searchQuery.toLowerCase();
          final matchQ = q.isEmpty ||
              item.eppNombre.toLowerCase().contains(q) ||
              (item.proveedor?.toLowerCase().contains(q) ?? false);
          final matchP = _proveedor == 'Todos' || item.proveedor == _proveedor;
          final matchE = _estado == 'Todos' || item.estadoNombre == _estado;
          return matchQ && matchP && matchE;
        }).toList();

        // Estadísticas
        int tipos = provider.inventario.length;
        double valor = provider.inventario.fold(
            0.0, (s, i) => s + i.cantidadActual * (i.costoUnitario ?? 0));
        int alertas = provider.inventario.where((i) => i.necesitaReposicion).length;

        return CustomScrollView(
          slivers: [
            // Stats
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
                child: Wrap(
                  spacing: 12, runSpacing: 12,
                  children: [
                    _StatCard('Tipos de EPPs', '$tipos',
                        Icons.category_outlined, Colors.blue,
                        width: isDesktop ? 220.0 : double.infinity),
                    _StatCard('Valor total stock',
                        'S/. ${valor.toStringAsFixed(2)}',
                        Icons.account_balance_wallet_outlined, Colors.green,
                        width: isDesktop ? 280.0 : double.infinity),
                    _StatCard('Alertas de stock', '$alertas',
                        Icons.warning_amber_rounded,
                        alertas > 0 ? Colors.orange : Colors.grey,
                        width: isDesktop ? 220.0 : double.infinity),
                  ],
                ),
              ),
            ),

            // Barra de filtros
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
                child: _FiltrosInv(
                  isDesktop: isDesktop,
                  searchCtrl: _searchCtrl,
                  proveedores: proveedores,
                  proveedorSel: proveedores.contains(_proveedor) ? _proveedor : 'Todos',
                  estados: estados,
                  estadoSel: estados.contains(_estado) ? _estado : 'Todos',
                  sort: provider.sort,
                  filter: provider.filter,
                  onSearch: (v) => setState(() => _searchQuery = v),
                  onProveedor: (v) => setState(() => _proveedor = v),
                  onEstado: (v) => setState(() => _estado = v),
                  onSort: provider.cambiarSort,
                  onFilter: provider.cambiarFilter,
                  onComprar: isDesktop ? _irACompras : null,
                  total: filtrado.length,
                ),
              ),
            ),

            // Lista
            if (filtrado.isEmpty)
              SliverFillRemaining(
                child: Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.inventory_2_outlined,
                          size: 64, color: Colors.grey[400]),
                      const SizedBox(height: 16),
                      Text('Sin resultados',
                          style: TextStyle(fontSize: 18, color: Colors.grey[600])),
                    ],
                  ),
                ),
              )
            else
              SliverPadding(
                padding: const EdgeInsets.all(16),
                sliver: SliverList(
                  delegate: SliverChildBuilderDelegate(
                    (_, i) => _InventarioCard(item: filtrado[i]),
                    childCount: filtrado.length,
                  ),
                ),
              ),
          ],
        );
      },
    );
  }
}

// ── Filtros del inventario ────────────────────────────────────

class _FiltrosInv extends StatelessWidget {
  final bool isDesktop;
  final TextEditingController searchCtrl;
  final List<String> proveedores;
  final String? proveedorSel;
  final List<String> estados;
  final String? estadoSel;
  final SortInventario sort;
  final FilterInventario filter;
  final ValueChanged<String> onSearch;
  final ValueChanged<String?> onProveedor;
  final ValueChanged<String?> onEstado;
  final ValueChanged<SortInventario> onSort;
  final ValueChanged<FilterInventario> onFilter;
  final VoidCallback? onComprar;
  final int total;

  const _FiltrosInv({
    required this.isDesktop, required this.searchCtrl,
    required this.proveedores, required this.proveedorSel,
    required this.estados, required this.estadoSel,
    required this.sort, required this.filter,
    required this.onSearch, required this.onProveedor,
    required this.onEstado, required this.onSort,
    required this.onFilter, required this.onComprar,
    required this.total,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [BoxShadow(
            color: Colors.black.withOpacity(0.03),
            blurRadius: 6, offset: const Offset(0, 2))],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Búsqueda + botón comprar
          Row(
            children: [
              Expanded(
                child: TextField(
                  controller: searchCtrl,
                  decoration: InputDecoration(
                    hintText: 'Buscar por nombre o proveedor…',
                    prefixIcon: const Icon(Icons.search, size: 20),
                    suffixIcon: searchCtrl.text.isNotEmpty
                        ? IconButton(
                            icon: const Icon(Icons.clear, size: 18),
                            onPressed: () {
                              searchCtrl.clear();
                              onSearch('');
                            })
                        : null,
                    border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(8)),
                    contentPadding: const EdgeInsets.symmetric(
                        horizontal: 16, vertical: 10),
                    filled: true, fillColor: Colors.grey[50],
                  ),
                  onChanged: onSearch,
                ),
              ),
              if (onComprar != null) ...[
                const SizedBox(width: 12),
                ElevatedButton.icon(
                  onPressed: onComprar,
                  icon: const Icon(Icons.add_shopping_cart),
                  label: const Text('Comprar'),
                  style: ElevatedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 16, vertical: 14)),
                ),
              ],
            ],
          ),
          const SizedBox(height: 10),

          // Filtros en Wrap
          Wrap(
            spacing: 8, runSpacing: 8,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              _DropFilter<String>(
                icon: Icons.local_shipping_outlined,
                label: 'Proveedor',
                value: proveedorSel ?? 'Todos',
                items: proveedores,
                itemLabel: (v) => v,
                onChanged: onProveedor,
              ),
              _DropFilter<String>(
                icon: Icons.label_outline,
                label: 'Estado',
                value: estadoSel ?? 'Todos',
                items: estados,
                itemLabel: (v) => v,
                onChanged: onEstado,
              ),
              // Ordenar
              _ToggleChip(
                icon: Icons.sort_by_alpha,
                label: 'A–Z',
                active: sort == SortInventario.alpha,
                onTap: () => onSort(sort == SortInventario.alpha
                    ? SortInventario.defecto
                    : SortInventario.alpha),
              ),
              // Filtrar stock bajo
              _ToggleChip(
                icon: Icons.warning_amber_rounded,
                label: 'Stock bajo',
                active: filter == FilterInventario.stockBajo,
                activeColor: Colors.orange,
                onTap: () => onFilter(filter == FilterInventario.stockBajo
                    ? FilterInventario.todos
                    : FilterInventario.stockBajo),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Text('$total resultados',
              style: TextStyle(fontSize: 12, color: Colors.grey[500])),
        ],
      ),
    );
  }
}

class _DropFilter<T> extends StatelessWidget {
  final IconData icon;
  final String label;
  final T value;
  final List<T> items;
  final String Function(T) itemLabel;
  final ValueChanged<T?> onChanged;

  const _DropFilter({
    required this.icon, required this.label,
    required this.value, required this.items,
    required this.itemLabel, required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    final isActive = itemLabel(value) != 'Todos';
    return Container(
      height: 34,
      padding: const EdgeInsets.symmetric(horizontal: 8),
      decoration: BoxDecoration(
        color: isActive ? AppColors.primary.withOpacity(0.1) : Colors.grey[100],
        borderRadius: BorderRadius.circular(17),
        border: Border.all(
            color: isActive
                ? AppColors.primary.withOpacity(0.4)
                : Colors.grey.shade300),
      ),
      child: DropdownButtonHideUnderline(
        child: DropdownButton<T>(
          value: value,
          isDense: true,
          icon: const Icon(Icons.keyboard_arrow_down, size: 14),
          style: TextStyle(
              fontSize: 12,
              color: isActive ? AppColors.primary : Colors.black87,
              fontWeight: isActive ? FontWeight.w600 : FontWeight.normal),
          items: items.map((item) => DropdownMenuItem(
            value: item,
            child: Row(mainAxisSize: MainAxisSize.min, children: [
              Icon(icon, size: 12, color: Colors.grey[600]),
              const SizedBox(width: 4),
              Text(itemLabel(item), style: const TextStyle(fontSize: 12)),
            ]),
          )).toList(),
          onChanged: onChanged,
        ),
      ),
    );
  }
}

class _ToggleChip extends StatelessWidget {
  final IconData icon;
  final String label;
  final bool active;
  final Color activeColor;
  final VoidCallback onTap;

  const _ToggleChip({
    required this.icon, required this.label,
    required this.active, required this.onTap,
    this.activeColor = AppColors.primary,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        height: 34,
        padding: const EdgeInsets.symmetric(horizontal: 12),
        decoration: BoxDecoration(
          color: active ? activeColor.withOpacity(0.12) : Colors.grey[100],
          borderRadius: BorderRadius.circular(17),
          border: Border.all(
              color: active ? activeColor.withOpacity(0.5) : Colors.grey.shade300),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 14,
                color: active ? activeColor : Colors.grey[600]),
            const SizedBox(width: 5),
            Text(label,
                style: TextStyle(
                    fontSize: 12,
                    color: active ? activeColor : Colors.black87,
                    fontWeight: active ? FontWeight.w600 : FontWeight.normal)),
          ],
        ),
      ),
    );
  }
}

// ── Tarjeta de inventario ─────────────────────────────────────

class _InventarioCard extends StatelessWidget {
  final InventarioCentral item;

  const _InventarioCard({required this.item});

  @override
  Widget build(BuildContext context) {
    final isWarning = item.necesitaReposicion;
    return Card(
      elevation: 1,
      margin: const EdgeInsets.only(bottom: 10),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(10),
        side: BorderSide(
            color: isWarning ? Colors.orangeAccent : Colors.grey.shade200,
            width: isWarning ? 1.5 : 1),
      ),
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Wrap(
          spacing: 16, runSpacing: 10,
          crossAxisAlignment: WrapCrossAlignment.center,
          alignment: WrapAlignment.spaceBetween,
          children: [
            SizedBox(
              width: 220,
              child: Text(item.eppNombre,
                  style: const TextStyle(
                      fontWeight: FontWeight.bold, fontSize: 15)),
            ),
            Wrap(
              spacing: 20, runSpacing: 8,
              children: [
                _Col('Costo unit.',
                    'S/. ${item.costoUnitario?.toStringAsFixed(2) ?? "—"}',
                    Icons.monetization_on_outlined),
                _Col('Proveedor', item.proveedor ?? '—',
                    Icons.local_shipping_outlined),
                _Col('Lote', item.lote ?? '—', Icons.layers_outlined),
                _Col('Adquisición', item.fechaAdquisicion ?? '—',
                    Icons.calendar_today_outlined),
              ],
            ),
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(
                      horizontal: 10, vertical: 5),
                  decoration: BoxDecoration(
                    color: item.colorEstado.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(
                        color: item.colorEstado.withOpacity(0.5)),
                  ),
                  child: Text(item.estadoNombre,
                      style: TextStyle(
                          color: item.colorEstado,
                          fontWeight: FontWeight.bold,
                          fontSize: 11)),
                ),
                const SizedBox(width: 12),
                Container(
                  padding: const EdgeInsets.symmetric(
                      horizontal: 14, vertical: 10),
                  decoration: BoxDecoration(
                    color: isWarning ? Colors.red[50] : Colors.blue[50],
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(
                        color: isWarning
                            ? Colors.red : Colors.blue.shade200),
                  ),
                  child: Column(
                    children: [
                      const Text('CANTIDAD',
                          style: TextStyle(
                              fontSize: 10,
                              fontWeight: FontWeight.bold,
                              color: Colors.grey)),
                      Text('${item.cantidadActual}',
                          style: TextStyle(
                              fontSize: 20,
                              fontWeight: FontWeight.bold,
                              color: isWarning
                                  ? Colors.red : Colors.blue[800])),
                    ],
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

class _Col extends StatelessWidget {
  final String label;
  final String value;
  final IconData icon;

  const _Col(this.label, this.value, this.icon);

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(mainAxisSize: MainAxisSize.min, children: [
          Icon(icon, size: 12, color: Colors.grey[500]),
          const SizedBox(width: 4),
          Text(label, style: TextStyle(color: Colors.grey[500], fontSize: 11)),
        ]),
        const SizedBox(height: 3),
        Text(value,
            style: const TextStyle(
                fontWeight: FontWeight.w600, fontSize: 13)),
      ],
    );
  }
}

class _StatCard extends StatelessWidget {
  final String title;
  final String value;
  final IconData icon;
  final Color color;
  final double width;

  const _StatCard(this.title, this.value, this.icon, this.color,
      {required this.width});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: width,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: color.withOpacity(0.3), width: 1.5),
        boxShadow: [BoxShadow(
            color: color.withOpacity(0.08),
            blurRadius: 8, offset: const Offset(0, 3))],
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
                color: color.withOpacity(0.1), shape: BoxShape.circle),
            child: Icon(icon, color: color, size: 24),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title,
                    style: TextStyle(
                        color: Colors.grey[600],
                        fontSize: 12,
                        fontWeight: FontWeight.w600)),
                const SizedBox(height: 2),
                Text(value,
                    style: const TextStyle(
                        fontSize: 20, fontWeight: FontWeight.bold)),
              ],
            ),
          ),
        ],
      ),
    );
  }
}