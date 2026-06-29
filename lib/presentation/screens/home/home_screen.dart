// ============================================================
// home_screen.dart  —  Rediseño UX
// El home deja de duplicar la navegación del sidebar y se
// convierte en un panel operativo accionable:
//   Saludo → KPIs → "Requiere tu atención" → Acciones rápidas
// ============================================================

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../core/constants/app_colors.dart';
import '../../../data/models/inventario_central_model.dart';
import '../../providers/auth_provider.dart';
import '../../providers/inventario_provider.dart';
import '../catalogo/widgets/catalogo_form_dialog.dart';
import '../inventario/registrar_compra_screen.dart';
import '../../widgets/app_sidebar.dart';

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
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: Colors.white,
        foregroundColor: Colors.black87,
        elevation: 1,
        leading: IconButton(
          icon: const Icon(Icons.menu),
          tooltip: 'Menú',
          onPressed: () {
            if (isDesktop) {
              setState(() => _isSidebarOpen = !_isSidebarOpen);
            } else {
              _scaffoldKey.currentState?.openDrawer();
            }
          },
        ),
        title: const Text('Sistema de Gestión de EPPs',
            style: TextStyle(fontWeight: FontWeight.bold)),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            tooltip: 'Actualizar',
            onPressed: () =>
                context.read<InventarioProvider>().cargarInventario(),
          ),
          Consumer<AuthProvider>(
            builder: (_, auth, __) => Padding(
              padding: const EdgeInsets.only(right: 16, left: 4),
              child: Row(mainAxisSize: MainAxisSize.min, children: [
                CircleAvatar(
                  radius: 16,
                  backgroundColor: AppColors.primary,
                  child: Text(
                    auth.user?.initials ?? 'U',
                    style: const TextStyle(
                        color: Colors.white,
                        fontSize: 12,
                        fontWeight: FontWeight.bold),
                  ),
                ),
                const SizedBox(width: 8),
                ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 140),
                  child: Text(
                    auth.user?.displayName ?? 'Usuario',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                        fontWeight: FontWeight.bold, fontSize: 14),
                  ),
                ),
              ]),
            ),
          ),
        ],
      ),
      drawer: isDesktop
          ? null
          : Drawer(
              child: AppSidebar(auth: authProvider, selectedRoute: '/home')),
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
                    child:
                        AppSidebar(auth: authProvider, selectedRoute: '/home'),
                  ),
                ),
              ),
            ),
          Expanded(child: _buildMain(context)),
        ],
      ),
    );
  }

  // ── Contenido principal ────────────────────────────────────

  Widget _buildMain(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 1100),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildGreeting(context),
              const SizedBox(height: 24),
              _buildKpis(context),
              const SizedBox(height: 32),
              _buildAtencion(context),
              const SizedBox(height: 32),
              _buildAccionesRapidas(context),
            ],
          ),
        ),
      ),
    );
  }

  // ── Saludo personalizado ───────────────────────────────────

  Widget _buildGreeting(BuildContext context) {
    final user = context.watch<AuthProvider>().user;
    final hora = DateTime.now().hour;
    final saludo = hora < 12
        ? 'Buenos días'
        : hora < 19
            ? 'Buenas tardes'
            : 'Buenas noches';

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Flexible(
              child: Text(
                '$saludo, ${user?.displayName ?? 'Usuario'}',
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                    fontSize: 26,
                    fontWeight: FontWeight.bold,
                    color: AppColors.textPrimary),
              ),
            ),
            const SizedBox(width: 8),
            const Icon(Icons.waving_hand_rounded,
                color: AppColors.secondary, size: 24),
          ],
        ),
        const SizedBox(height: 4),
        Text(
          'Resumen operativo del inventario de EPPs.',
          style: TextStyle(color: AppColors.textSecondary, fontSize: 15),
        ),
      ],
    );
  }

  // ── KPIs ───────────────────────────────────────────────────

  Widget _buildKpis(BuildContext context) {
    return Consumer<InventarioProvider>(
      builder: (_, invProvider, __) {
        if (invProvider.isLoading) {
          return const SizedBox(
            height: 120,
            child: Center(child: CircularProgressIndicator()),
          );
        }
        final inv = invProvider.inventario;
        final total = inv.length;
        final valor = inv.fold<double>(
            0.0, (s, i) => s + i.cantidadActual * (i.costoUnitario ?? 0));
        final alertas = inv.where((i) => i.necesitaReposicion).length;

        return LayoutBuilder(builder: (_, c) {
          final cols = c.maxWidth > 760
              ? 3
              : c.maxWidth > 480
                  ? 2
                  : 1;
          return GridView.count(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            crossAxisCount: cols,
            crossAxisSpacing: 16,
            mainAxisSpacing: 16,
            childAspectRatio: 2.4,
            children: [
              _KpiCard(
                icon: Icons.inventory_2_outlined,
                title: 'Tipos de EPP registrados',
                value: '$total',
                color: AppColors.info,
                footer: 'Ver inventario',
                onTap: () => Navigator.pushNamed(context, '/inventario'),
              ),
              _KpiCard(
                icon: Icons.payments_outlined,
                title: 'Valor del inventario',
                value: 'S/ ${valor.toStringAsFixed(2)}',
                color: AppColors.secondaryDark,
                footer: 'Ver inventario',
                onTap: () => Navigator.pushNamed(context, '/inventario'),
              ),
              _KpiCard(
                icon: alertas > 0
                    ? Icons.warning_amber_rounded
                    : Icons.check_circle_outline,
                title: 'EPPs con stock bajo',
                value: '$alertas',
                color: alertas > 0 ? AppColors.error : AppColors.success,
                footer: alertas > 0 ? 'Requieren reposición' : 'Todo en orden',
                onTap: () => Navigator.pushNamed(context, '/inventario'),
              ),
            ],
          );
        });
      },
    );
  }

  // ── Requiere tu atención ───────────────────────────────────

  Widget _buildAtencion(BuildContext context) {
    return Consumer<InventarioProvider>(
      builder: (_, invProvider, __) {
        final alertas = invProvider.inventario
            .where((i) => i.necesitaReposicion)
            .toList()
          ..sort((a, b) => a.cantidadActual.compareTo(b.cantidadActual));
        final visibles = alertas.take(6).toList();

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Icon(Icons.notifications_active_outlined,
                    color: AppColors.primary, size: 22),
                const SizedBox(width: 8),
                const Text('Requiere tu atención',
                    style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                        color: AppColors.textPrimary)),
                if (alertas.isNotEmpty) ...[
                  const SizedBox(width: 8),
                  Container(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 8, vertical: 2),
                    decoration: BoxDecoration(
                      color: AppColors.error.withOpacity(0.12),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text('${alertas.length}',
                        style: const TextStyle(
                            color: AppColors.error,
                            fontWeight: FontWeight.bold,
                            fontSize: 12)),
                  ),
                ],
                const Spacer(),
                if (alertas.length > visibles.length)
                  TextButton(
                    onPressed: () =>
                        Navigator.pushNamed(context, '/inventario'),
                    child: const Text('Ver todo'),
                  ),
              ],
            ),
            const SizedBox(height: 12),
            Container(
              decoration: BoxDecoration(
                color: AppColors.surface,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: AppColors.border),
                boxShadow: [
                  BoxShadow(
                      color: Colors.black.withOpacity(0.03),
                      blurRadius: 8,
                      offset: const Offset(0, 3))
                ],
              ),
              child: invProvider.isLoading
                  ? const Padding(
                      padding: EdgeInsets.all(32),
                      child: Center(child: CircularProgressIndicator()),
                    )
                  : visibles.isEmpty
                      ? _buildAtencionVacio()
                      : Column(
                          children: [
                            for (int i = 0; i < visibles.length; i++) ...[
                              _AlertaRow(item: visibles[i]),
                              if (i != visibles.length - 1)
                                const Divider(height: 1),
                            ],
                          ],
                        ),
            ),
          ],
        );
      },
    );
  }

  Widget _buildAtencionVacio() {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 36, horizontal: 16),
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: AppColors.success.withOpacity(0.12),
              shape: BoxShape.circle,
            ),
            child: const Icon(Icons.task_alt_rounded,
                color: AppColors.success, size: 32),
          ),
          const SizedBox(height: 14),
          const Text('Todo en orden',
              style: TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 16,
                  color: AppColors.textPrimary)),
          const SizedBox(height: 4),
          Text('No hay EPPs con stock bajo por ahora.',
              style: TextStyle(color: AppColors.textSecondary, fontSize: 13)),
        ],
      ),
    );
  }

  // ── Acciones rápidas (solo tareas, no navegación) ──────────

  Widget _buildAccionesRapidas(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text('Acciones rápidas',
            style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: AppColors.textPrimary)),
        const SizedBox(height: 12),
        Wrap(
          spacing: 16,
          runSpacing: 16,
          children: [
            _AccionCard(
              icon: Icons.add_box_outlined,
              title: 'Registrar nuevo EPP',
              subtitle: 'Añadir al catálogo',
              color: AppColors.primary,
              onTap: () => showDialog(
                context: context,
                builder: (_) => const CatalogoFormDialog(),
              ),
            ),
            _AccionCard(
              icon: Icons.add_shopping_cart_outlined,
              title: 'Registrar compra',
              subtitle: 'Ingresar stock al inventario',
              color: AppColors.info,
              onTap: () => Navigator.push(
                context,
                MaterialPageRoute(
                    builder: (_) => const RegistrarCompraScreen()),
              ),
            ),
          ],
        ),
      ],
    );
  }
}

// ── KPI card ───────────────────────────────────────────────────

class _KpiCard extends StatelessWidget {
  final IconData icon;
  final String title;
  final String value;
  final Color color;
  final String footer;
  final VoidCallback onTap;

  const _KpiCard({
    required this.icon,
    required this.title,
    required this.value,
    required this.color,
    required this.footer,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.surface,
      borderRadius: BorderRadius.circular(12),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Ink(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: AppColors.border),
            boxShadow: [
              BoxShadow(
                  color: Colors.black.withOpacity(0.03),
                  blurRadius: 8,
                  offset: const Offset(0, 3))
            ],
          ),
          padding: const EdgeInsets.fromLTRB(16, 14, 16, 12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: color.withOpacity(0.12),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Icon(icon, color: color, size: 22),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(value,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                            fontSize: 22,
                            fontWeight: FontWeight.bold,
                            color: AppColors.textPrimary)),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              Text(title,
                  style: TextStyle(
                      color: AppColors.textSecondary,
                      fontSize: 13,
                      fontWeight: FontWeight.w500)),
              const SizedBox(height: 6),
              Row(
                children: [
                  Text(footer,
                      style: TextStyle(
                          color: color,
                          fontSize: 12,
                          fontWeight: FontWeight.w600)),
                  const SizedBox(width: 4),
                  Icon(Icons.arrow_forward, size: 13, color: color),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ── Fila de alerta de stock ────────────────────────────────────

class _AlertaRow extends StatelessWidget {
  final InventarioCentral item;
  const _AlertaRow({required this.item});

  @override
  Widget build(BuildContext context) {
    final agotado = item.cantidadActual <= 0;
    final color = agotado ? AppColors.error : AppColors.warning;
    final etiqueta = agotado ? 'Agotado' : 'Stock bajo';
    final min = item.cantidadMinima ?? 0;
    final progreso =
        min > 0 ? (item.cantidadActual / min).clamp(0.0, 1.0) : 0.0;

    final porVencer = item.diasParaVencer != null && item.diasParaVencer! <= 30;

    return InkWell(
      onTap: () => Navigator.pushNamed(context, '/inventario'),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: color.withOpacity(0.12),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Icon(Icons.inventory_2_outlined, color: color, size: 20),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Flexible(
                        child: Text(
                          item.eppNombre,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                              fontWeight: FontWeight.w600,
                              fontSize: 14,
                              color: AppColors.textPrimary),
                        ),
                      ),
                      if (item.tallaNombre != null &&
                          item.tallaNombre!.isNotEmpty) ...[
                        const SizedBox(width: 8),
                        Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 6, vertical: 1),
                          decoration: BoxDecoration(
                            color: AppColors.border,
                            borderRadius: BorderRadius.circular(4),
                          ),
                          child: Text('Talla ${item.tallaNombre}',
                              style: const TextStyle(
                                  fontSize: 10,
                                  color: AppColors.textSecondary,
                                  fontWeight: FontWeight.w600)),
                        ),
                      ],
                    ],
                  ),
                  const SizedBox(height: 6),
                  Row(
                    children: [
                      Text(
                        'Stock: ${item.cantidadActual}'
                        '${min > 0 ? '  ·  mín. $min' : ''}',
                        style: TextStyle(
                            fontSize: 12, color: AppColors.textSecondary),
                      ),
                      if (porVencer) ...[
                        const SizedBox(width: 8),
                        Icon(Icons.schedule,
                            size: 12, color: AppColors.warning),
                        const SizedBox(width: 2),
                        Text('Vence en ${item.diasParaVencer}d',
                            style: const TextStyle(
                                fontSize: 11,
                                color: AppColors.warning,
                                fontWeight: FontWeight.w600)),
                      ],
                    ],
                  ),
                  if (min > 0) ...[
                    const SizedBox(height: 8),
                    ClipRRect(
                      borderRadius: BorderRadius.circular(4),
                      child: LinearProgressIndicator(
                        value: progreso,
                        minHeight: 5,
                        backgroundColor: AppColors.border,
                        valueColor: AlwaysStoppedAnimation(color),
                      ),
                    ),
                  ],
                ],
              ),
            ),
            const SizedBox(width: 12),
            Container(
              padding:
                  const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
              decoration: BoxDecoration(
                color: color.withOpacity(0.12),
                borderRadius: BorderRadius.circular(20),
              ),
              child: Text(etiqueta,
                  style: TextStyle(
                      color: color,
                      fontWeight: FontWeight.bold,
                      fontSize: 11)),
            ),
          ],
        ),
      ),
    );
  }
}

// ── Acción rápida (tarea) ──────────────────────────────────────

class _AccionCard extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final Color color;
  final VoidCallback onTap;

  const _AccionCard({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.color,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.surface,
      borderRadius: BorderRadius.circular(12),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Ink(
          width: 280,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: AppColors.border),
          ),
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: color,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(icon, color: Colors.white, size: 24),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(title,
                        style: const TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 14,
                            color: AppColors.textPrimary)),
                    const SizedBox(height: 2),
                    Text(subtitle,
                        style: TextStyle(
                            fontSize: 12, color: AppColors.textSecondary)),
                  ],
                ),
              ),
              const Icon(Icons.add, size: 18, color: AppColors.textSecondary),
            ],
          ),
        ),
      ),
    );
  }
}
