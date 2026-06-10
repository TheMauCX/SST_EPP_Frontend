// widgets/dashboard_sidebar.dart
// Sidebar de navegación del dashboard.

import 'package:flutter/material.dart';
import 'package:sst_epp_web/core/constants/app_colors.dart';
import 'package:sst_epp_web/presentation/providers/auth_provider.dart';

class DashboardSidebar extends StatelessWidget {
  final AuthProvider auth;

  const DashboardSidebar({super.key, required this.auth});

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
              _navItem(
                context,
                Icons.dashboard_outlined,
                'Dashboard',
                () => Navigator.pushReplacementNamed(context, '/home'),
              ),
              _navItem(
                context,
                Icons.book_outlined,
                'Catálogo de EPPs',
                () => Navigator.pushReplacementNamed(context, '/catalogo'),
              ),
              _navItem(
                context,
                Icons.inventory_2_outlined,
                'Inventario Central',
                () => Navigator.pushReplacementNamed(context, '/inventario'),
              ),
              _navItem(
                context,
                Icons.business_outlined,
                'Gestión de Áreas',
                () => Navigator.pushReplacementNamed(context, '/areas'),
              ),
              _navItem(
                context,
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

  Widget _navItem(
    BuildContext context,
    IconData icon,
    String title,
    VoidCallback onTap, {
    bool selected = false,
  }) {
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
