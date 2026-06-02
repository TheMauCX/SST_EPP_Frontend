import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../core/constants/app_colors.dart';
import '../../providers/auth_provider.dart';
import '../../providers/inventario_provider.dart';

// Pantallas y Widgets
import '../catalogo/catalogo_screen.dart';
import '../catalogo/widgets/catalogo_form_dialog.dart';
import '../inventario/registrar_compra_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();
  bool _isSidebarOpen = true; // Por defecto abierto en Web/Desktop

  @override
  void initState() {
    super.initState();
    // Cargar inventario al iniciar para tener las estadísticas listas
    WidgetsBinding.instance.addPostFrameCallback((_) {
      Provider.of<InventarioProvider>(context, listen: false).cargarInventario();
    });
  }

  @override
  Widget build(BuildContext context) {
    final authProvider = context.watch<AuthProvider>();
    final user = authProvider.user;
    final isDesktop = MediaQuery.of(context).size.width > 900;

    return Scaffold(
      key: _scaffoldKey,
      backgroundColor: Colors.grey[100], // Fondo claro para resaltar tarjetas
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
        title: const Text('Sistema de Gestión de EPPs', style: TextStyle(fontWeight: FontWeight.bold)),
        actions: [
          Center(
            child: Padding(
              padding: const EdgeInsets.only(right: 16.0),
              child: Row(
                children: [
                  const Icon(Icons.account_circle, color: Colors.amber),
                  const SizedBox(width: 8),
                  Text(
                    '¡Hola, ${user?.nombreUsuario ?? "Usuario"}!',
                    style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
                  ),
                ],
              ),
            ),
          )
        ],
      ),
      // Drawer clásico solo para móviles
      drawer: isDesktop ? null : Drawer(child: _buildSidebarMenu(context, authProvider)),
      body: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Sidebar Responsivo (No tapa el contenido, lo empuja)
          if (isDesktop)
            AnimatedContainer(
              duration: const Duration(milliseconds: 300),
              curve: Curves.easeInOut,
              width: _isSidebarOpen ? 260 : 0,
              child: SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                physics: const NeverScrollableScrollPhysics(),
                child: SizedBox(
                  width: 260,
                  child: Container(
                    color: Colors.white,
                    child: _buildSidebarMenu(context, authProvider),
                  ),
                ),
              ),
            ),
          
          // Contenido Principal
          Expanded(
            child: _buildMainContent(context),
          ),
        ],
      ),
    );
  }

  // =========================================================================
  // MENÚ LATERAL (SIDEBAR / DRAWER) LIMPIO
  // =========================================================================
  Widget _buildSidebarMenu(BuildContext context, AuthProvider authProvider) {
    final user = authProvider.user;
    return Column(
      children: [
        UserAccountsDrawerHeader(
          decoration: BoxDecoration(
            color: Colors.blueGrey[900], // Color corporativo oscuro
          ),
          accountName: Text(
            user?.nombreUsuario ?? 'Usuario',
            style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
          ),
          accountEmail: Text(user?.displayRole ?? 'Administrador', style: const TextStyle(color: Colors.amber)),
          currentAccountPicture: CircleAvatar(
            backgroundColor: Colors.white,
            child: Text(
              user?.nombreUsuario.substring(0, 1).toUpperCase() ?? 'U',
              style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: Colors.blueGrey[900]),
            ),
          ),
        ),
        Expanded(
          child: ListView(
            padding: EdgeInsets.zero,
            children: [
              _buildMenuItem(Icons.dashboard, 'Dashboard', () {
                if (!MediaQuery.of(context).size.width.isFinite || MediaQuery.of(context).size.width <= 900) {
                  Navigator.pop(context);
                }
              }),
              _buildMenuItem(Icons.book, 'Catálogo de EPPs', () {
                Navigator.pop(context);
                Navigator.push(context, MaterialPageRoute(builder: (context) => const CatalogoScreen()));
              }),
              _buildMenuItem(Icons.inventory_2, 'Inventario Central', () {
                Navigator.pop(context);
                Navigator.pushNamed(context, '/inventario');
              }),
              _buildMenuItem(Icons.business, 'Gestión de Áreas', () {
                Navigator.pop(context);
                Navigator.pushNamed(context, '/areas');
              }),
            ],
          ),
        ),
        const Divider(),
        ListTile(
          leading: const Icon(Icons.logout, color: Colors.red),
          title: const Text('Cerrar Sesión', style: TextStyle(color: Colors.red, fontWeight: FontWeight.bold)),
          onTap: () async {
            final confirm = await showDialog<bool>(
              context: context,
              builder: (context) => AlertDialog(
                title: const Text('Cerrar Sesión'),
                content: const Text('¿Estás seguro de que deseas salir del sistema?'),
                actions: [
                  TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('Cancelar')),
                  ElevatedButton(
                    onPressed: () => Navigator.pop(context, true),
                    style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
                    child: const Text('Cerrar Sesión', style: TextStyle(color: Colors.white)),
                  ),
                ],
              ),
            );
            if (confirm == true && context.mounted) {
              await authProvider.logout();
              if (context.mounted) Navigator.pushReplacementNamed(context, '/login');
            }
          },
        ),
        const SizedBox(height: 16),
      ],
    );
  }

  Widget _buildMenuItem(IconData icon, String title, VoidCallback onTap) {
    return ListTile(
      leading: Icon(icon, color: Colors.blueGrey[700]),
      title: Text(title, style: const TextStyle(fontWeight: FontWeight.w500)),
      onTap: onTap,
    );
  }

  // =========================================================================
  // CONTENIDO PRINCIPAL (DASHBOARD)
  // =========================================================================
  Widget _buildMainContent(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(24.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('Dashboard', style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold)),
          const Text('Un vistazo rápido a los datos del inventario.', style: TextStyle(color: Colors.grey, fontSize: 16)),
          const SizedBox(height: 24),

          // TARJETAS ESTADÍSTICAS (Conectadas a InventarioProvider)
          Consumer<InventarioProvider>(
            builder: (context, invProvider, child) {
              if (invProvider.isLoading) return const Center(child: CircularProgressIndicator());

              final inventario = invProvider.inventario;
              int totalEpps = inventario.length;
              double valorTotal = 0.0;
              int stockBajo = 0;

              for (var item in inventario) {
                valorTotal += (item.cantidadActual * (item.costoUnitario ?? 0.0));
                if (item.necesitaReposicion) stockBajo++;
              }

              return LayoutBuilder(
                builder: (context, constraints) {
                  // Responsive Grid para las tarjetas
                  int crossAxisCount = constraints.maxWidth > 1000 ? 3 : (constraints.maxWidth > 600 ? 2 : 1);
                  
                  return GridView.count(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    crossAxisCount: crossAxisCount,
                    crossAxisSpacing: 20,
                    mainAxisSpacing: 20,
                    childAspectRatio: 2.2, // Ajuste para que se vean rectangulares como en la imagen
                    children: [
                      _ModernStatCard(
                        icon: Icons.inventory,
                        title: 'Tipos de EPPs Disponibles',
                        value: '$totalEpps',
                        color: Colors.blue,
                        onTap: () => Navigator.pushNamed(context, '/inventario'),
                      ),
                      _ModernStatCard(
                        icon: Icons.monetization_on,
                        title: 'Valor Total del Inventario',
                        value: 'S/. ${valorTotal.toStringAsFixed(2)}',
                        color: Colors.amber.shade700,
                        onTap: () => Navigator.pushNamed(context, '/inventario'),
                      ),
                      _ModernStatCard(
                        icon: Icons.warning_amber_rounded,
                        title: 'EPPs con Stock Bajo',
                        value: '$stockBajo',
                        color: stockBajo > 0 ? Colors.red : Colors.green,
                        onTap: () => Navigator.pushNamed(context, '/inventario'),
                      ),
                    ],
                  );
                },
              );
            },
          ),

          const SizedBox(height: 40),

          // ACCESOS RÁPIDOS
          const Text('Accesos Rápidos', style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: Colors.blueGrey)),
          const SizedBox(height: 16),
          
          Wrap(
            spacing: 20,
            runSpacing: 20,
            children: [
              _QuickAccessCard(
                icon: Icons.add_box,
                title: 'Registrar Nuevo EPP\nal Catálogo',
                color: Colors.purple.shade100,
                iconColor: Colors.purple,
                onTap: () {
                  // Abre el formulario modal del catálogo directamente
                  showDialog(
                    context: context,
                    builder: (context) => const CatalogoFormDialog(),
                  );
                },
              ),
              _QuickAccessCard(
                icon: Icons.add_shopping_cart,
                title: 'Registrar Compra\nde Stock',
                color: Colors.blue.shade100,
                iconColor: Colors.blue.shade800,
                onTap: () {
                  Navigator.push(context, MaterialPageRoute(builder: (_) => const RegistrarCompraScreen()));
                },
              ),
            ],
          ),
        ],
      ),
    );
  }
}

// =========================================================================
// WIDGETS REUTILIZABLES (Diseño Moderno)
// =========================================================================

class _ModernStatCard extends StatelessWidget {
  final IconData icon;
  final String title;
  final String value;
  final Color color;
  final VoidCallback onTap;

  const _ModernStatCard({
    required this.icon,
    required this.title,
    required this.value,
    required this.color,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      child: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: Colors.grey.shade200),
          boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.04), blurRadius: 10, offset: const Offset(0, 4))],
        ),
        child: Column(
          children: [
            Expanded(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(icon, color: color, size: 32),
                  const SizedBox(height: 4),
                  Text(value, style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 2),
                  Text(title, textAlign: TextAlign.center, style: TextStyle(color: Colors.grey.shade600, fontSize: 12, fontWeight: FontWeight.w500)),
                ],
              ),
            ),
            // Franja inferior estilo botón
            Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(vertical: 8),
              decoration: BoxDecoration(
                color: color.withOpacity(0.2),
                borderRadius: const BorderRadius.only(bottomLeft: Radius.circular(8), bottomRight: Radius.circular(8)),
              ),
              child: Text(
                'Ver Inventario Central >>',
                textAlign: TextAlign.center,
                style: TextStyle(color: color.withOpacity(0.8), fontWeight: FontWeight.bold, fontSize: 12),
              ),
            )
          ],
        ),
      ),
    );
  }
}

class _QuickAccessCard extends StatelessWidget {
  final IconData icon;
  final String title;
  final Color color;
  final Color iconColor;
  final VoidCallback onTap;

  const _QuickAccessCard({
    required this.icon,
    required this.title,
    required this.color,
    required this.iconColor,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16),
      child: Container(
        width: 260,
        padding: const EdgeInsets.symmetric(vertical: 32, horizontal: 16),
        decoration: BoxDecoration(
          color: color.withOpacity(0.4),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: iconColor.withOpacity(0.3), width: 1.5),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(color: iconColor, borderRadius: BorderRadius.circular(12)),
              child: Icon(icon, color: Colors.white, size: 32),
            ),
            const SizedBox(height: 16),
            Text(
              title,
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.blueGrey[800], height: 1.3),
            ),
          ],
        ),
      ),
    );
  }
}