// ============================================================
// inventario_screen.dart  —  Sprint 4e
// CAMBIO PRINCIPAL: usa GET /inventario-central/agrupado.
// Cada tarjeta representa un EPP+proveedor+lote y tiene
// botón "Ver detalle" que navega a InventarioDetalleTallasScreen.
// Se eliminó la vista plana paginada de la pantalla principal.
// ============================================================

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../data/models/inventario_agrupado_model.dart';
import '../../providers/inventario_provider.dart';
import '../../providers/auth_provider.dart';
import '../../../core/constants/app_colors.dart';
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

  final _searchCtrl = TextEditingController();
  String _searchQuery = '';
  bool _soloStockBajo = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<InventarioProvider>().cargarAgrupado();
    });
  }

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  List<InventarioAgrupadoModel> _filtrar(
      List<InventarioAgrupadoModel> lista) {
    return lista.where((item) {
      final q = _searchQuery.toLowerCase();
      final matchQ = q.isEmpty ||
          item.eppNombre.toLowerCase().contains(q) ||
          (item.proveedor?.toLowerCase().contains(q) ?? false) ||
          (item.lote?.toLowerCase().contains(q) ?? false) ||
          item.detallesPorTalla.any((d) =>
              d.tallaDisplay.toLowerCase().contains(q));
      final matchStock = !_soloStockBajo || item.necesitaReposicion;
      return matchQ && matchStock;
    }).toList();
  }

  void _irACompras() {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => const RegistrarCompraScreen()),
    ).then((_) => context.read<InventarioProvider>().cargarAgrupado());
  }

  @override
  Widget build(BuildContext context) {
    final isDesktop = MediaQuery.of(context).size.width > 900;
    final authProvider = context.watch<AuthProvider>();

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
            onPressed: () =>
                context.read<InventarioProvider>().cargarAgrupado(),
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
              backgroundColor: AppColors.primary,
            )
          : null,
    );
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
              user?.nombreUsuario.isNotEmpty == true
                  ? user!.nombreUsuario[0].toUpperCase()
                  : 'U',
              style: TextStyle(
                  fontSize: 22,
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
              _navItem(Icons.book_outlined, 'Catálogo de EPPs',
                  () => Navigator.pushReplacementNamed(context, '/catalogo')),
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
                  () => Navigator.pushReplacementNamed(context, '/dashboard')),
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
      tileColor: selected ? AppColors.primary.withOpacity(0.06) : null,
      onTap: onTap,
    );
  }

  // ── Contenido principal ────────────────────────────────────

  Widget _buildContent(BuildContext context, bool isDesktop) {
    return Consumer<InventarioProvider>(
      builder: (_, provider, __) {
        if (provider.isLoadingAgrupado && provider.agrupado.isEmpty) {
          return const Center(child: CircularProgressIndicator());
        }
        if (provider.errorAgrupado != null &&
            provider.agrupado.isEmpty) {
          return _ErrorState(
            message: provider.errorAgrupado!,
            onRetry: provider.cargarAgrupado,
          );
        }

        final filtrado = _filtrar(provider.agrupado);

        return Column(
          children: [
            // Stats
            _StatsBar(provider: provider),

            // Filtros
            _FiltrosBar(
              searchCtrl: _searchCtrl,
              soloStockBajo: _soloStockBajo,
              isDesktop: isDesktop,
              onSearch: (v) => setState(() => _searchQuery = v),
              onToggleStockBajo: (v) =>
                  setState(() => _soloStockBajo = v),
              onComprar: isDesktop ? _irACompras : null,
              total: filtrado.length,
              totalGeneral: provider.agrupado.length,
            ),

            // Lista
            Expanded(
              child: filtrado.isEmpty
                  ? const _EmptyState()
                  : ListView.builder(
                      padding:
                          const EdgeInsets.fromLTRB(16, 8, 16, 24),
                      itemCount: filtrado.length,
                      itemBuilder: (_, i) => _AgrupadoCard(
                        item: filtrado[i],
                        onDetalle: () => Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) =>
                                InventarioDetalleTallasScreen(
                                    item: filtrado[i]),
                          ),
                        ),
                      ),
                    ),
            ),
          ],
        );
      },
    );
  }
}

// ── Barra de estadísticas ─────────────────────────────────────

class _StatsBar extends StatelessWidget {
  final InventarioProvider provider;

  const _StatsBar({required this.provider});

  @override
  Widget build(BuildContext context) {
    return Container(
      color: Colors.white,
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
      child: Row(
        children: [
          _Stat(
            icon: Icons.category_outlined,
            label: 'Tipos de EPPs',
            value: '${provider.totalTipos}',
            color: AppColors.info,
          ),
          const SizedBox(width: 20),
          _Stat(
            icon: Icons.layers_outlined,
            label: 'Unidades totales',
            value: '${provider.totalUnidades}',
            color: AppColors.success,
          ),
          const SizedBox(width: 20),
          _Stat(
            icon: Icons.warning_amber_outlined,
            label: 'Stock bajo',
            value: '${provider.alertasStockBajo}',
            color: provider.alertasStockBajo > 0
                ? AppColors.error
                : AppColors.disabled,
          ),
          const SizedBox(width: 20),
          _Stat(
            icon: Icons.account_balance_wallet_outlined,
            label: 'Valor aprox.',
            value: 'S/. ${provider.valorTotal.toStringAsFixed(0)}',
            color: Colors.amber.shade700,
          ),
        ],
      ),
    );
  }
}

class _Stat extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;
  final Color color;

  const _Stat({
    required this.icon,
    required this.label,
    required this.value,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, color: color, size: 18),
        const SizedBox(width: 6),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(value,
                style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: color)),
            Text(label,
                style:
                    TextStyle(fontSize: 10, color: Colors.grey[600])),
          ],
        ),
      ],
    );
  }
}

// ── Barra de filtros ──────────────────────────────────────────

class _FiltrosBar extends StatelessWidget {
  final TextEditingController searchCtrl;
  final bool soloStockBajo;
  final bool isDesktop;
  final ValueChanged<String> onSearch;
  final ValueChanged<bool> onToggleStockBajo;
  final VoidCallback? onComprar;
  final int total;
  final int totalGeneral;

  const _FiltrosBar({
    required this.searchCtrl,
    required this.soloStockBajo,
    required this.isDesktop,
    required this.onSearch,
    required this.onToggleStockBajo,
    required this.onComprar,
    required this.total,
    required this.totalGeneral,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(16, 10, 16, 10),
      color: Colors.grey[50],
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: TextField(
                  controller: searchCtrl,
                  decoration: InputDecoration(
                    hintText: 'Buscar por EPP, proveedor, lote o talla…',
                    prefixIcon:
                        const Icon(Icons.search, size: 20),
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
                    filled: true,
                    fillColor: Colors.white,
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
                          horizontal: 16, vertical: 14),
                      backgroundColor: AppColors.primary,
                      foregroundColor: Colors.white),
                ),
              ],
            ],
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              _ToggleChip(
                icon: Icons.warning_amber_rounded,
                label: 'Solo stock bajo',
                active: soloStockBajo,
                activeColor: AppColors.error,
                onTap: () => onToggleStockBajo(!soloStockBajo),
              ),
              const SizedBox(width: 12),
              Text(
                '$total de $totalGeneral EPPs',
                style:
                    TextStyle(fontSize: 12, color: Colors.grey[500]),
              ),
            ],
          ),
        ],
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
    required this.icon,
    required this.label,
    required this.active,
    required this.activeColor,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        height: 32,
        padding: const EdgeInsets.symmetric(horizontal: 12),
        decoration: BoxDecoration(
          color: active
              ? activeColor.withOpacity(0.12)
              : Colors.grey[100],
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
              color: active
                  ? activeColor.withOpacity(0.5)
                  : Colors.grey.shade300),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon,
                size: 14,
                color:
                    active ? activeColor : Colors.grey[600]),
            const SizedBox(width: 5),
            Text(label,
                style: TextStyle(
                    fontSize: 12,
                    color: active ? activeColor : Colors.black87,
                    fontWeight: active
                        ? FontWeight.w600
                        : FontWeight.normal)),
          ],
        ),
      ),
    );
  }
}

// ── Tarjeta agrupada ──────────────────────────────────────────

class _AgrupadoCard extends StatelessWidget {
  final InventarioAgrupadoModel item;
  final VoidCallback onDetalle;

  const _AgrupadoCard({required this.item, required this.onDetalle});

  Color get _stockColor =>
      item.necesitaReposicion ? AppColors.error : AppColors.success;

  @override
  Widget build(BuildContext context) {
    final esConsumible = item.tipoUso == 'CONSUMIBLE';

    return Card(
      elevation: 1,
      margin: const EdgeInsets.only(bottom: 10),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(10),
        side: BorderSide(
            color: item.necesitaReposicion
                ? Colors.orangeAccent
                : Colors.grey.shade200,
            width: item.necesitaReposicion ? 1.5 : 1),
      ),
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // ── Fila superior ─────────────────────────────
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        item.eppNombre,
                        style: const TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 15),
                      ),
                      const SizedBox(height: 4),
                      Wrap(
                        spacing: 6,
                        runSpacing: 4,
                        children: [
                          _Tag(
                            esConsumible ? 'CONSUMIBLE' : 'DURADERO',
                            esConsumible
                                ? AppColors.secondary
                                : AppColors.info,
                          ),
                          if (item.detallesPorTalla.isNotEmpty)
                            _Tag(
                              '${item.detallesPorTalla.length} talla${item.detallesPorTalla.length > 1 ? "s" : ""}',
                              Colors.indigo,
                            ),
                          if (item.color != null)
                            _Tag(item.color!, Colors.purple),
                        ],
                      ),
                    ],
                  ),
                ),

                // Total de unidades
                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text(
                      '${item.totalCantidad}',
                      style: TextStyle(
                          fontSize: 26,
                          fontWeight: FontWeight.bold,
                          color: _stockColor),
                    ),
                    Text('unidades',
                        style: TextStyle(
                            fontSize: 10,
                            color: Colors.grey[500])),
                    if (item.necesitaReposicion)
                      Container(
                        margin: const EdgeInsets.only(top: 2),
                        padding: const EdgeInsets.symmetric(
                            horizontal: 7, vertical: 2),
                        decoration: BoxDecoration(
                          color: AppColors.error.withOpacity(0.1),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: const Text('STOCK BAJO',
                            style: TextStyle(
                                fontSize: 9,
                                fontWeight: FontWeight.bold,
                                color: AppColors.error)),
                      ),
                  ],
                ),
              ],
            ),
            const SizedBox(height: 10),

            // ── Info de lote/proveedor ─────────────────────
            Wrap(
              spacing: 16,
              runSpacing: 4,
              children: [
                if (item.proveedor != null)
                  _InfoItem(Icons.local_shipping_outlined,
                      item.proveedor!),
                if (item.lote != null)
                  _InfoItem(Icons.layers_outlined, 'Lote: ${item.lote}'),
                if (item.costoPromedio != null)
                  _InfoItem(Icons.monetization_on_outlined,
                      'S/. ${item.costoPromedio!.toStringAsFixed(2)} c/u'),
                if (item.cantidadMinima != null)
                  _InfoItem(Icons.warning_amber_outlined,
                      'Mín catálogo: ${item.cantidadMinima}'),
              ],
            ),
            const Divider(height: 18),

            // ── Tallas en chips + botón ver detalle ────────
            Row(
              children: [
                Expanded(
                  child: Wrap(
                    spacing: 6,
                    runSpacing: 6,
                    children: item.detallesPorTalla.map((d) {
                      return Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 8, vertical: 4),
                        decoration: BoxDecoration(
                          color: AppColors.info.withOpacity(0.08),
                          borderRadius: BorderRadius.circular(6),
                          border: Border.all(
                              color:
                                  AppColors.info.withOpacity(0.3)),
                        ),
                        child: Text(
                          '${d.tallaDisplay}: ${d.cantidadActual}',
                          style: const TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.bold,
                              color: AppColors.info),
                        ),
                      );
                    }).toList(),
                  ),
                ),
                const SizedBox(width: 12),
                TextButton.icon(
                  onPressed: onDetalle,
                  icon: const Icon(Icons.open_in_new, size: 15),
                  label: const Text('Ver detalle',
                      style: TextStyle(fontSize: 12)),
                  style: TextButton.styleFrom(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 10, vertical: 6),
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
              fontSize: 10,
              fontWeight: FontWeight.bold,
              color: color)),
    );
  }
}

class _InfoItem extends StatelessWidget {
  final IconData icon;
  final String text;

  const _InfoItem(this.icon, this.text);

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 12, color: Colors.grey[500]),
        const SizedBox(width: 4),
        Text(text,
            style: TextStyle(fontSize: 12, color: Colors.grey[700])),
      ],
    );
  }
}

// ── Estados auxiliares ────────────────────────────────────────

class _EmptyState extends StatelessWidget {
  const _EmptyState();

  @override
  Widget build(BuildContext context) {
    return const Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.inventory_2_outlined, size: 64, color: Colors.grey),
          SizedBox(height: 16),
          Text('No se encontraron EPPs',
              style: TextStyle(fontSize: 18, color: Colors.grey)),
        ],
      ),
    );
  }
}

class _ErrorState extends StatelessWidget {
  final String message;
  final VoidCallback onRetry;

  const _ErrorState({required this.message, required this.onRetry});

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
            child: Text(message,
                style: TextStyle(
                    color: Colors.grey[600], fontSize: 14),
                textAlign: TextAlign.center),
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