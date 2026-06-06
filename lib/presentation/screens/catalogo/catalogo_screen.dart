// ============================================================
// catalogo_screen.dart  —  Sprint 4b
// Filtros completos y responsivos:
//   búsqueda texto, fabricante, tipo uso, rotación, estado activo/inactivo
// Navigation Drawer igual al inventario y home
// ============================================================

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../data/models/catalogo_epp_model.dart';
import '../../providers/catalogo_provider.dart';
import '../../providers/auth_provider.dart';
import '../../../core/constants/app_colors.dart';
import 'widgets/catalogo_form_dialog.dart';

class CatalogoScreen extends StatefulWidget {
  const CatalogoScreen({super.key});

  @override
  State<CatalogoScreen> createState() => _CatalogoScreenState();
}

class _CatalogoScreenState extends State<CatalogoScreen> {
  final _scaffoldKey = GlobalKey<ScaffoldState>();
  bool _isSidebarOpen = true;

  // Filtros
  final _searchCtrl = TextEditingController();
  String _searchQuery = '';
  String? _fabricante = 'Todos';
  String? _tipoUso = 'Todos';
  String? _estadoActivo = 'Todos'; // Todos | Activos | Inactivos
  FiltroRotacion _rotacion = FiltroRotacion.todos;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<CatalogoProvider>().cargarCatalogo();
    });
  }

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  void _mostrarFormulario([CatalogoEpp? epp]) {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (_) => CatalogoFormDialog(eppToEdit: epp),
    );
  }

  void _confirmarEliminacion(int id, String nombre) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Eliminar EPP'),
        content: Text('¿Eliminar "$nombre" del catálogo?'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancelar')),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            onPressed: () async {
              Navigator.pop(ctx);
              final provider = context.read<CatalogoProvider>();
              final ok = await provider.eliminarEpp(id);
              if (!mounted) return;
              ScaffoldMessenger.of(context).showSnackBar(SnackBar(
                content: Text(ok
                    ? 'EPP "$nombre" eliminado'
                    : provider.errorMessage ?? 'Error'),
                backgroundColor: ok ? AppColors.success : AppColors.error,
                behavior: SnackBarBehavior.floating,
              ));
            },
            child: const Text('Eliminar', style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
  }

  List<String> _getFabricantes(List<CatalogoEpp> epps) {
    final set = <String>{'Todos'};
    for (final e in epps) { if (e.fabricante.isNotEmpty) set.add(e.fabricante); }
    return set.toList()..sort();
  }

  List<CatalogoEpp> _aplicarFiltros(List<CatalogoEpp> todos) {
    return todos.where((e) {
      final q = _searchQuery.toLowerCase();
      final matchQ = q.isEmpty ||
          e.nombreEpp.toLowerCase().contains(q) ||
          e.fabricante.toLowerCase().contains(q) ||
          (e.aprobacionesNormas?.toLowerCase().contains(q) ?? false) ||
          (e.color?.toLowerCase().contains(q) ?? false);
      final matchFab = _fabricante == 'Todos' || e.fabricante == _fabricante;
      final matchTipo = _tipoUso == 'Todos' || e.tipoUso == _tipoUso;
      final matchActivo = _estadoActivo == 'Todos' ||
          (_estadoActivo == 'Activos' && e.activo) ||
          (_estadoActivo == 'Inactivos' && !e.activo);
      return matchQ && matchFab && matchTipo && matchActivo;
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    final authProvider = context.watch<AuthProvider>();
    final isDesktop = MediaQuery.of(context).size.width > 900;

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
            if (isDesktop) setState(() => _isSidebarOpen = !_isSidebarOpen);
            else _scaffoldKey.currentState?.openDrawer();
          },
        ),
        title: const Text('Catálogo de EPPs',
            style: TextStyle(fontWeight: FontWeight.bold)),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            tooltip: 'Actualizar',
            onPressed: () => context.read<CatalogoProvider>()
                .cargarCatalogo(filtro: _rotacion),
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
              onPressed: () => _mostrarFormulario(),
              icon: const Icon(Icons.add),
              label: const Text('Nuevo EPP'),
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
                  () { if (MediaQuery.of(context).size.width <= 900) Navigator.pop(context); },
                  selected: true),
              _navItem(Icons.inventory_2_outlined, 'Inventario Central',
                  () => Navigator.pushReplacementNamed(context, '/inventario')),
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

  // ── Contenido principal ────────────────────────────────────

  Widget _buildContent(BuildContext context, bool isDesktop) {
    return Consumer<CatalogoProvider>(
      builder: (_, provider, __) {
        if (provider.isLoading) {
          return const Center(child: CircularProgressIndicator());
        }
        if (provider.errorMessage != null && provider.catalogoEpps.isEmpty) {
          return Center(
            child: Text('Error: ${provider.errorMessage}',
                style: const TextStyle(color: Colors.red)),
          );
        }

        final fabricantes = _getFabricantes(provider.catalogoEpps);
        final filtrados = _aplicarFiltros(provider.catalogoEpps);

        return Column(
          children: [
            _FiltrosBar(
              isDesktop: isDesktop,
              searchCtrl: _searchCtrl,
              fabricantes: fabricantes,
              fabricanteSel: fabricantes.contains(_fabricante) ? _fabricante : 'Todos',
              tipoUsoSel: _tipoUso,
              estadoSel: _estadoActivo,
              rotacionSel: _rotacion,
              onSearch: (v) => setState(() => _searchQuery = v),
              onFabricante: (v) => setState(() => _fabricante = v),
              onTipoUso: (v) => setState(() => _tipoUso = v),
              onEstado: (v) => setState(() => _estadoActivo = v),
              onRotacion: (v) {
                setState(() => _rotacion = v);
                provider.cambiarFiltroRotacion(v);
              },
              onNuevo: isDesktop ? () => _mostrarFormulario() : null,
              totalFiltrados: filtrados.length,
              totalTotal: provider.catalogoEpps.length,
            ),
            Expanded(
              child: filtrados.isEmpty
                  ? const _EmptyState()
                  : _Grid(
                      epps: filtrados,
                      onEdit: _mostrarFormulario,
                      onDelete: _confirmarEliminacion,
                    ),
            ),
          ],
        );
      },
    );
  }
}

// ── Barra de filtros (responsive) ────────────────────────────

class _FiltrosBar extends StatelessWidget {
  final bool isDesktop;
  final TextEditingController searchCtrl;
  final List<String> fabricantes;
  final String? fabricanteSel;
  final String? tipoUsoSel;
  final String? estadoSel;
  final FiltroRotacion rotacionSel;
  final ValueChanged<String> onSearch;
  final ValueChanged<String?> onFabricante;
  final ValueChanged<String?> onTipoUso;
  final ValueChanged<String?> onEstado;
  final ValueChanged<FiltroRotacion> onRotacion;
  final VoidCallback? onNuevo;
  final int totalFiltrados;
  final int totalTotal;

  const _FiltrosBar({
    required this.isDesktop,
    required this.searchCtrl,
    required this.fabricantes,
    required this.fabricanteSel,
    required this.tipoUsoSel,
    required this.estadoSel,
    required this.rotacionSel,
    required this.onSearch,
    required this.onFabricante,
    required this.onTipoUso,
    required this.onEstado,
    required this.onRotacion,
    required this.onNuevo,
    required this.totalFiltrados,
    required this.totalTotal,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        boxShadow: [BoxShadow(
            color: Colors.black.withOpacity(0.04),
            blurRadius: 4, offset: const Offset(0, 2))],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Fila 1: Buscador + botón nuevo (desktop)
          Row(
            children: [
              Expanded(
                child: TextField(
                  controller: searchCtrl,
                  decoration: InputDecoration(
                    hintText: 'Buscar por nombre, fabricante, norma, color…',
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
              if (onNuevo != null) ...[
                const SizedBox(width: 12),
                ElevatedButton.icon(
                  icon: const Icon(Icons.add),
                  label: const Text('Nuevo EPP'),
                  style: ElevatedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 20, vertical: 14)),
                  onPressed: onNuevo,
                ),
              ],
            ],
          ),
          const SizedBox(height: 10),

          // Fila 2: Filtros en Wrap (se adaptan al ancho)
          Wrap(
            spacing: 10,
            runSpacing: 10,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              _FilterChipDrop<String>(
                icon: Icons.factory_outlined,
                label: 'Fabricante',
                value: fabricanteSel ?? 'Todos',
                items: fabricantes,
                itemLabel: (v) => v,
                onChanged: onFabricante,
              ),
              _FilterChipDrop<String>(
                icon: Icons.category_outlined,
                label: 'Tipo de uso',
                value: tipoUsoSel ?? 'Todos',
                items: const ['Todos', 'DURADERO', 'CONSUMIBLE'],
                itemLabel: (v) => v,
                onChanged: onTipoUso,
              ),
              _FilterChipDrop<String>(
                icon: Icons.toggle_on_outlined,
                label: 'Estado',
                value: estadoSel ?? 'Todos',
                items: const ['Todos', 'Activos', 'Inactivos'],
                itemLabel: (v) => v,
                onChanged: onEstado,
              ),
              _FilterChipDrop<FiltroRotacion>(
                icon: Icons.rotate_right_outlined,
                label: 'Rotación',
                value: rotacionSel,
                items: FiltroRotacion.values,
                itemLabel: (v) => switch (v) {
                  FiltroRotacion.todos => 'Todas',
                  FiltroRotacion.alta => 'Alta rotación',
                  FiltroRotacion.nula => 'Sin movimiento',
                },
                onChanged: (v) => v != null ? onRotacion(v) : null,
              ),
            ],
          ),
          const SizedBox(height: 6),

          // Contador
          Text(
            '$totalFiltrados de $totalTotal EPPs',
            style: TextStyle(fontSize: 12, color: Colors.grey[500]),
          ),
        ],
      ),
    );
  }
}

// ── Chip-dropdown reutilizable ────────────────────────────────

class _FilterChipDrop<T> extends StatelessWidget {
  final IconData icon;
  final String label;
  final T value;
  final List<T> items;
  final String Function(T) itemLabel;
  final ValueChanged<T?> onChanged;

  const _FilterChipDrop({
    required this.icon,
    required this.label,
    required this.value,
    required this.items,
    required this.itemLabel,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    final isActive = itemLabel(value) != 'Todos' &&
        itemLabel(value) != 'Todas' &&
        itemLabel(value) != 'Todos';

    return Container(
      height: 36,
      padding: const EdgeInsets.symmetric(horizontal: 10),
      decoration: BoxDecoration(
        color: isActive
            ? AppColors.primary.withOpacity(0.1)
            : Colors.grey[100],
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
            color: isActive
                ? AppColors.primary.withOpacity(0.4)
                : Colors.grey.shade300),
      ),
      child: DropdownButtonHideUnderline(
        child: DropdownButton<T>(
          value: value,
          isDense: true,
          icon: const Icon(Icons.keyboard_arrow_down, size: 16),
          style: TextStyle(
              fontSize: 12,
              color: isActive ? AppColors.primary : Colors.black87,
              fontWeight: isActive ? FontWeight.w600 : FontWeight.normal),
          items: items.map((item) => DropdownMenuItem(
            value: item,
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(icon, size: 13, color: Colors.grey[600]),
                const SizedBox(width: 5),
                Text(itemLabel(item), style: const TextStyle(fontSize: 12)),
              ],
            ),
          )).toList(),
          onChanged: onChanged,
        ),
      ),
    );
  }
}

// ── Grid de tarjetas ──────────────────────────────────────────

class _Grid extends StatelessWidget {
  final List<CatalogoEpp> epps;
  final void Function(CatalogoEpp) onEdit;
  final void Function(int, String) onDelete;

  const _Grid({required this.epps, required this.onEdit, required this.onDelete});

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(builder: (_, c) {
      final cols = c.maxWidth > 1100 ? 4 : c.maxWidth > 800 ? 3
          : c.maxWidth > 500 ? 2 : 1;
      return GridView.builder(
        padding: const EdgeInsets.all(16),
        gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: cols,
          crossAxisSpacing: 14, mainAxisSpacing: 14,
          childAspectRatio: 0.78,
        ),
        itemCount: epps.length,
        itemBuilder: (_, i) => _EppCard(
          epp: epps[i],
          onEdit: () => onEdit(epps[i]),
          onDelete: () => onDelete(epps[i].eppId!, epps[i].nombreEpp),
        ),
      );
    });
  }
}

class _EppCard extends StatelessWidget {
  final CatalogoEpp epp;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  const _EppCard({required this.epp, required this.onEdit, required this.onDelete});

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: epp.activo
            ? BorderSide.none
            : BorderSide(color: Colors.red.withOpacity(0.4), width: 1.5),
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Imagen
          Expanded(
            flex: 4,
            child: Stack(
              fit: StackFit.expand,
              children: [
                epp.fotoReferencia?.isNotEmpty == true
                    ? Image.network(epp.fotoReferencia!, fit: BoxFit.cover,
                        errorBuilder: (_, __, ___) =>
                            _placeholder())
                    : _placeholder(),
                // Badge activo/inactivo
                Positioned(
                  top: 8, right: 8,
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
                    decoration: BoxDecoration(
                      color: epp.activo ? Colors.green : Colors.red,
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Text(
                      epp.activo ? 'ACTIVO' : 'INACTIVO',
                      style: const TextStyle(
                          color: Colors.white, fontSize: 9,
                          fontWeight: FontWeight.bold),
                    ),
                  ),
                ),
                // Badge ficha PDF
                if (epp.tieneFichaTecnica)
                  Positioned(
                    top: 8, left: 8,
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 3),
                      decoration: BoxDecoration(
                        color: Colors.blue.withOpacity(0.85),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: const Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(Icons.picture_as_pdf,
                              color: Colors.white, size: 10),
                          SizedBox(width: 3),
                          Text('PDF', style: TextStyle(
                              color: Colors.white, fontSize: 9,
                              fontWeight: FontWeight.bold)),
                        ],
                      ),
                    ),
                  ),
              ],
            ),
          ),
          // Info
          Expanded(
            flex: 5,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(12, 10, 12, 8),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(epp.nombreEpp,
                      style: const TextStyle(
                          fontWeight: FontWeight.bold, fontSize: 14),
                      maxLines: 2, overflow: TextOverflow.ellipsis),
                  const SizedBox(height: 6),
                  Wrap(spacing: 4, runSpacing: 4, children: [
                    _Badge(epp.fabricante, Colors.blueGrey),
                    _Badge(epp.tipoUso,
                        epp.tipoUso == 'DURADERO' ? Colors.teal : Colors.orange),
                    if (epp.color != null)
                      _Badge(epp.color!, Colors.purple),
                    if (epp.tieneTallas)
                      _Badge('${epp.tallasDisponibles.length} tallas',
                          Colors.indigo),
                  ]),
                  const SizedBox(height: 6),
                  Text(epp.caracteristicas,
                      style: TextStyle(color: Colors.grey[600], fontSize: 11),
                      maxLines: 2, overflow: TextOverflow.ellipsis),
                  const Spacer(),
                  const Divider(height: 10),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.end,
                    children: [
                      TextButton.icon(
                        icon: const Icon(Icons.edit, size: 15),
                        label: const Text('Editar', style: TextStyle(fontSize: 12)),
                        onPressed: onEdit,
                        style: TextButton.styleFrom(
                            padding: const EdgeInsets.symmetric(horizontal: 8)),
                      ),
                      IconButton(
                        icon: const Icon(Icons.delete_outline,
                            color: Colors.red, size: 18),
                        onPressed: onDelete,
                        tooltip: 'Eliminar',
                        padding: const EdgeInsets.all(4),
                        constraints: const BoxConstraints(),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _placeholder() => Container(
    color: Colors.blueGrey[50],
    child: const Center(
        child: Icon(Icons.security, size: 48, color: Colors.blueGrey)),
  );
}

class _Badge extends StatelessWidget {
  final String text;
  final Color color;

  const _Badge(this.text, this.color);

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        border: Border.all(color: color.withOpacity(0.5)),
        borderRadius: BorderRadius.circular(4),
      ),
      child: Text(text,
          style: TextStyle(
              color: color, fontSize: 10, fontWeight: FontWeight.bold)),
    );
  }
}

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