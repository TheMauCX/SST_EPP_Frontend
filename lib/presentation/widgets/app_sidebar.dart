// ============================================================
// app_sidebar.dart — Sprint 6
// Widget de sidebar de navegación compartido por todos los
// módulos: Dashboard, Catálogo, Inventario, Áreas, Reportes.
// ============================================================

import 'package:flutter/material.dart';
import '../../core/constants/app_colors.dart';
import '../providers/auth_provider.dart';

class AppSidebar extends StatelessWidget {
  final AuthProvider auth;
  final String selectedRoute;

  const AppSidebar({
    super.key,
    required this.auth,
    required this.selectedRoute,
  });

  @override
  Widget build(BuildContext context) {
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
                fontSize: 22,
                fontWeight: FontWeight.bold,
                color: Colors.blueGrey[900],
              ),
            ),
          ),
        ),
        Expanded(
          child: ListView(
            padding: EdgeInsets.zero,
            children: [
              _navItem(
                context,
                icon: Icons.dashboard_outlined,
                title: 'Dashboard',
                route: '/home',
              ),
              _navItem(
                context,
                icon: Icons.book_outlined,
                title: 'Catálogo de EPPs',
                route: '/catalogo',
              ),
              _navItem(
                context,
                icon: Icons.inventory_2_outlined,
                title: 'Inventario Central',
                route: '/inventario',
              ),
              _navItem(
                context,
                icon: Icons.business_outlined,
                title: 'Gestión de Áreas',
                route: '/areas',
              ),
              _navItem(
                context,
                icon: Icons.settings_outlined,
                title: 'Mantenimiento',
                route: '/mantenimiento',
              ),
              _navItem(
                context,
                icon: Icons.bar_chart_outlined,
                title: 'Reportes',
                route: '/dashboard',
              ),
            ],
          ),
        ),
        const Divider(height: 1),
        ListTile(
          leading: const Icon(Icons.logout, color: Colors.red),
          title: const Text(
            'Cerrar Sesión',
            style: TextStyle(color: Colors.red, fontWeight: FontWeight.bold),
          ),
          onTap: () async {
            final ok = await showDialog<bool>(
              context: context,
              builder: (ctx) => AlertDialog(
                title: const Text('Cerrar Sesión'),
                content: const Text('¿Deseas salir del sistema?'),
                actions: [
                  TextButton(
                    onPressed: () => Navigator.pop(ctx, false),
                    child: const Text('Cancelar'),
                  ),
                  ElevatedButton(
                    onPressed: () => Navigator.pop(ctx, true),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.red,
                    ),
                    child: const Text(
                      'Salir',
                      style: TextStyle(color: Colors.white),
                    ),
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

  Widget _navItem(
    BuildContext context, {
    required IconData icon,
    required String title,
    required String route,
  }) {
    final isSelected = selectedRoute == route;

    return ListTile(
      leading: Icon(
        icon,
        color: isSelected ? AppColors.primary : Colors.blueGrey[600],
      ),
      title: Text(
        title,
        style: TextStyle(
          fontWeight: isSelected ? FontWeight.bold : FontWeight.w500,
          color: isSelected ? AppColors.primary : null,
        ),
      ),
      tileColor: isSelected ? AppColors.primary.withOpacity(0.06) : null,
      onTap: () {
        final currentRoute = ModalRoute.of(context)?.settings.name;
        if (currentRoute == route) {
          if (MediaQuery.of(context).size.width <= 900) {
            Navigator.pop(context);
          }
        } else {
          if (MediaQuery.of(context).size.width <= 900) {
            Navigator.pop(context);
          }
          Navigator.pushReplacementNamed(context, route);
        }
      },
    );
  }
}
