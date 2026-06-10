// ============================================================
// home_screen.dart  —  Sprint 4b
// CAMBIOS:
//  - Módulo "Reportes" en accesos rápidos y navigation drawer
//  - Drawer con los 5 módulos: Dashboard, Catálogo, Inventario,
//    Áreas, Reportes
//  - Cards de KPIs actualizadas
// ============================================================

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../core/constants/app_colors.dart';
import '../../providers/auth_provider.dart';
import '../../providers/inventario_provider.dart';
import '../catalogo/catalogo_screen.dart';
import '../catalogo/widgets/catalogo_form_dialog.dart';
import '../inventario/registrar_compra_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final _scaffoldKey = GlobalKey<ScaffoldState>();
  bool _isSidebarOpen = true;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<InventarioProvider>().cargarInventario();
    });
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
        title: const Text('Sistema de Gestión de EPPs',
            style: TextStyle(fontWeight: FontWeight.bold)),
        actions: [
          Consumer<AuthProvider>(
            builder: (_, auth, __) => Padding(
              padding: const EdgeInsets.only(right: 16),
              child: Row(mainAxisSize: MainAxisSize.min, children: [
                const Icon(Icons.account_circle, color: Colors.amber),
                const SizedBox(width: 8),
                Text(
                  '¡Hola, ${auth.user?.nombreCompleto ?? "Usuario"}!',
                  style: const TextStyle(
                      fontWeight: FontWeight.bold, fontSize: 14),
                ),
              ]),
            ),
          ),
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
          Expanded(child: _buildMain(context)),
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
          accountName: Text(user?.nombreCompleto ?? user?.nombreUsuario ?? 'Usuario',
              style: const TextStyle(fontWeight: FontWeight.bold)),
          accountEmail: Text(user?.displayRole ?? '',
              style: const TextStyle(color: Colors.amber)),
          currentAccountPicture: CircleAvatar(
            backgroundColor: Colors.white,
            child: Text(
              (user?.nombreCompleto?.isNotEmpty == true)
                  ? user!.nombreCompleto![0].toUpperCase()
                  : (user?.nombreUsuario.isNotEmpty == true)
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
                  () { if (MediaQuery.of(context).size.width <= 900) Navigator.pop(context); },
                  selected: true),
              _navItem(Icons.book_outlined, 'Catálogo de EPPs', () {
                if (MediaQuery.of(context).size.width <= 900) Navigator.pop(context);
                Navigator.push(context,
                    MaterialPageRoute(builder: (_) => const CatalogoScreen()));
              }),
              _navItem(Icons.inventory_2_outlined, 'Inventario Central', () {
                if (MediaQuery.of(context).size.width <= 900) Navigator.pop(context);
                Navigator.pushNamed(context, '/inventario');
              }),
              _navItem(Icons.business_outlined, 'Gestión de Áreas', () {
                if (MediaQuery.of(context).size.width <= 900) Navigator.pop(context);
                Navigator.pushNamed(context, '/areas');
              }),
              // NUEVO: módulo reportes
              _navItem(Icons.bar_chart_outlined, 'Reportes', () {
                if (MediaQuery.of(context).size.width <= 900) Navigator.pop(context);
                Navigator.pushNamed(context, '/dashboard');
              }),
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
                    child: const Text('Salir',
                        style: TextStyle(color: Colors.white)),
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

  // ── Contenido principal ────────────────────────────────────

  Widget _buildMain(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('Dashboard',
              style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold)),
          const Text('Vista general del sistema de EPPs.',
              style: TextStyle(color: Colors.grey, fontSize: 15)),
          const SizedBox(height: 24),

          // KPIs del inventario
          Consumer<InventarioProvider>(
            builder: (_, invProvider, __) {
              if (invProvider.isLoading) {
                return const Center(child: CircularProgressIndicator());
              }
              final inv = invProvider.inventario;
              final total = inv.length;
              final valor = inv.fold(0.0,
                  (s, i) => s + i.cantidadActual * (i.costoUnitario ?? 0));
              final alertas = inv.where((i) => i.necesitaReposicion).length;

              return LayoutBuilder(builder: (_, c) {
                final cols = c.maxWidth > 900 ? 3
                    : c.maxWidth > 600 ? 2 : 1;
                return GridView.count(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  crossAxisCount: cols,
                  crossAxisSpacing: 16,
                  mainAxisSpacing: 16,
                  childAspectRatio: 2.2,
                  children: [
                    _KpiCard(
                      icon: Icons.inventory,
                      title: 'Tipos de EPPs',
                      value: '$total',
                      color: Colors.blue,
                      onTap: () => Navigator.pushNamed(context, '/inventario'),
                    ),
                    _KpiCard(
                      icon: Icons.monetization_on,
                      title: 'Valor del inventario',
                      value: 'S/. ${valor.toStringAsFixed(2)}',
                      color: Colors.amber.shade700,
                      onTap: () => Navigator.pushNamed(context, '/inventario'),
                    ),
                    _KpiCard(
                      icon: Icons.warning_amber_rounded,
                      title: 'EPPs con stock bajo',
                      value: '$alertas',
                      color: alertas > 0 ? Colors.red : Colors.green,
                      onTap: () => Navigator.pushNamed(context, '/inventario'),
                    ),
                  ],
                );
              });
            },
          ),

          const SizedBox(height: 36),
          const Text('Accesos Rápidos',
              style: TextStyle(
                  fontSize: 22, fontWeight: FontWeight.bold,
                  color: Colors.blueGrey)),
          const SizedBox(height: 16),

          Wrap(
            spacing: 16, runSpacing: 16,
            children: [
              _AccesoCard(
                icon: Icons.add_box,
                title: 'Registrar Nuevo\nEPP al Catálogo',
                color: Colors.purple.shade100,
                iconColor: Colors.purple,
                onTap: () => showDialog(
                  context: context,
                  builder: (_) => const CatalogoFormDialog(),
                ),
              ),
              _AccesoCard(
                icon: Icons.add_shopping_cart,
                title: 'Registrar Compra\nde Stock',
                color: Colors.blue.shade100,
                iconColor: Colors.blue.shade800,
                onTap: () => Navigator.push(context,
                    MaterialPageRoute(
                        builder: (_) => const RegistrarCompraScreen())),
              ),
              _AccesoCard(
                icon: Icons.business,
                title: 'Gestionar\nÁreas',
                color: Colors.teal.shade50,
                iconColor: Colors.teal,
                onTap: () => Navigator.pushNamed(context, '/areas'),
              ),
              // NUEVO: acceso directo a Reportes
              _AccesoCard(
                icon: Icons.bar_chart,
                title: 'Dashboard\nde Reportes',
                color: Colors.orange.shade50,
                iconColor: Colors.orange.shade800,
                onTap: () => Navigator.pushNamed(context, '/dashboard'),
              ),
            ],
          ),

          const SizedBox(height: 36),

          // Módulos del sistema
          const Text('Módulos del Sistema',
              style: TextStyle(
                  fontSize: 22, fontWeight: FontWeight.bold,
                  color: Colors.blueGrey)),
          const SizedBox(height: 16),

          LayoutBuilder(builder: (_, c) {
            final cols = c.maxWidth > 800 ? 3
                : c.maxWidth > 500 ? 2 : 1;
            return GridView.count(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              crossAxisCount: cols,
              crossAxisSpacing: 14,
              mainAxisSpacing: 14,
              childAspectRatio: 2.8,
              children: [
                _ModuloCard(Icons.book_outlined, 'Catálogo de EPPs',
                    'Gestión del catálogo de equipos', Colors.indigo,
                    () => Navigator.push(context,
                        MaterialPageRoute(builder: (_) => const CatalogoScreen()))),
                _ModuloCard(Icons.inventory_2_outlined, 'Inventario Central',
                    'Stock, compras y alertas', Colors.teal,
                    () => Navigator.pushNamed(context, '/inventario')),
                _ModuloCard(Icons.business_outlined, 'Gestión de Áreas',
                    'Áreas, trabajadores y entregas', Colors.blue,
                    () => Navigator.pushNamed(context, '/areas')),
                _ModuloCard(Icons.bar_chart_outlined, 'Reportes',
                    'Gastos, rotación y fichas', Colors.orange,
                    () => Navigator.pushNamed(context, '/dashboard')),
              ],
            );
          }),
        ],
      ),
    );
  }
}

// ── Widgets del dashboard ─────────────────────────────────────

class _KpiCard extends StatelessWidget {
  final IconData icon;
  final String title;
  final String value;
  final Color color;
  final VoidCallback onTap;

  const _KpiCard({
    required this.icon, required this.title,
    required this.value, required this.color, required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      child: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: Colors.grey.shade200),
          boxShadow: [BoxShadow(
              color: Colors.black.withOpacity(0.04),
              blurRadius: 8, offset: const Offset(0, 3))],
        ),
        child: Column(
          children: [
            Expanded(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(icon, color: color, size: 30),
                  const SizedBox(height: 4),
                  Text(value,
                      style: const TextStyle(
                          fontSize: 22, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 2),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 8),
                    child: Text(title,
                        textAlign: TextAlign.center,
                        style: TextStyle(
                            color: Colors.grey.shade600,
                            fontSize: 11,
                            fontWeight: FontWeight.w500)),
                  ),
                ],
              ),
            ),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(vertical: 7),
              decoration: BoxDecoration(
                color: color.withOpacity(0.15),
                borderRadius: const BorderRadius.vertical(
                    bottom: Radius.circular(10)),
              ),
              child: Text('Ver Inventario Central',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                      color: color, fontWeight: FontWeight.bold,
                      fontSize: 11)),
            ),
          ],
        ),
      ),
    );
  }
}

class _AccesoCard extends StatelessWidget {
  final IconData icon;
  final String title;
  final Color color;
  final Color iconColor;
  final VoidCallback onTap;

  const _AccesoCard({
    required this.icon, required this.title,
    required this.color, required this.iconColor, required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(14),
      child: Container(
        width: 210,
        padding: const EdgeInsets.symmetric(vertical: 28, horizontal: 16),
        decoration: BoxDecoration(
          color: color.withOpacity(0.5),
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: iconColor.withOpacity(0.3), width: 1.5),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                  color: iconColor,
                  borderRadius: BorderRadius.circular(10)),
              child: Icon(icon, color: Colors.white, size: 28),
            ),
            const SizedBox(height: 14),
            Text(title,
                textAlign: TextAlign.center,
                style: TextStyle(
                    fontSize: 15, fontWeight: FontWeight.bold,
                    color: Colors.blueGrey[800], height: 1.35)),
          ],
        ),
      ),
    );
  }
}

class _ModuloCard extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final Color color;
  final VoidCallback onTap;

  const _ModuloCard(this.icon, this.title, this.subtitle, this.color, this.onTap);

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(10),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: Colors.grey.shade200),
        ),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                  color: color.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(8)),
              child: Icon(icon, color: color, size: 22),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title,
                      style: const TextStyle(
                          fontWeight: FontWeight.bold, fontSize: 13)),
                  Text(subtitle,
                      style: TextStyle(
                          fontSize: 11, color: Colors.grey[500])),
                ],
              ),
            ),
            Icon(Icons.arrow_forward_ios, size: 14, color: Colors.grey[400]),
          ],
        ),
      ),
    );
  }
}