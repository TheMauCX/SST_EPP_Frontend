// ============================================================
// mantenimiento_screen.dart  —  Hub de Mantenimiento
// Contiene un layout de 3 columnas:
//   1) App Sidebar global (navegación entre módulos principales)
//   2) Mini sidebar de mantenimiento (navegación entre sub-módulos)
//   3) Contenido del sub-módulo activo
// ============================================================

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/auth_provider.dart';
import '../../providers/areas_provider.dart';
import '../../providers/norma_provider.dart';
import '../../providers/talla_provider.dart';
import '../../providers/trabajador_provider.dart';
import '../../widgets/app_sidebar.dart';
import '../../widgets/pagination_bar.dart';
import '../areas/widgets/registrar_area_dialog.dart';
import '../areas/widgets/registrar_trabajador_dialog.dart';
import '../../../core/constants/app_colors.dart';
import '../../../../data/models/norma_model.dart';
import '../../../../data/models/talla_model.dart';

// ── Enum de módulos ───────────────────────────────────────────

enum ModuloMantenimiento { areas, trabajadores, normas, tallas }

// ── Hub principal ─────────────────────────────────────────────

class MantenimientoScreen extends StatefulWidget {
  const MantenimientoScreen({super.key});

  @override
  State<MantenimientoScreen> createState() => _MantenimientoScreenState();
}

class _MantenimientoScreenState extends State<MantenimientoScreen> {
  final _scaffoldKey = GlobalKey<ScaffoldState>();
  bool _isSidebarOpen = true;
  ModuloMantenimiento _moduloActivo = ModuloMantenimiento.areas;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _cargarModulo(_moduloActivo);
    });
  }

  void _cargarModulo(ModuloMantenimiento modulo) {
    switch (modulo) {
      case ModuloMantenimiento.areas:
        context.read<AreasProvider>().cargarTodasAreas();
        break;
      case ModuloMantenimiento.trabajadores:
        context.read<TrabajadorProvider>().cargarTrabajadores();
        break;
      case ModuloMantenimiento.normas:
        context.read<NormaProvider>().cargarTodasNormas();
        break;
      case ModuloMantenimiento.tallas:
        context.read<TallaProvider>().cargarTallas();
        break;
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDesktop = MediaQuery.of(context).size.width > 900;
    final authProvider = context.watch<AuthProvider>();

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
            if (isDesktop) {
              setState(() => _isSidebarOpen = !_isSidebarOpen);
            } else {
              _scaffoldKey.currentState?.openDrawer();
            }
          },
        ),
        title: const Text('Mantenimiento',
            style: TextStyle(fontWeight: FontWeight.bold)),
      ),
      drawer: isDesktop
          ? null
          : Drawer(
              child: AppSidebar(
                  auth: authProvider, selectedRoute: '/mantenimiento')),
      body: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // ── Sidebar global de la app (Desktop) ────────────
          if (isDesktop)
            AnimatedContainer(
              duration: const Duration(milliseconds: 280),
              curve: Curves.easeInOut,
              width: _isSidebarOpen ? 220 : 0,
              child: SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                physics: const NeverScrollableScrollPhysics(),
                child: SizedBox(
                  width: 220,
                  child: Container(
                    color: Colors.white,
                    child: AppSidebar(
                        auth: authProvider, selectedRoute: '/mantenimiento'),
                  ),
                ),
              ),
            ),

          // ── Mini sidebar de mantenimiento ────────────────
          _MantenimientoSidebar(
            moduloActivo: _moduloActivo,
            onModuloChanged: (m) {
              if (m != _moduloActivo) {
                setState(() => _moduloActivo = m);
                _cargarModulo(m);
              }
            },
            isMobile: !isDesktop,
          ),

          // ── Contenido del módulo activo ──────────────────
          Expanded(
            child: _buildContenido(_moduloActivo),
          ),
        ],
      ),
    );
  }

  Widget _buildContenido(ModuloMantenimiento modulo) {
    switch (modulo) {
      case ModuloMantenimiento.areas:
        return const _AreasContent();
      case ModuloMantenimiento.trabajadores:
        return const _TrabajadoresContent();
      case ModuloMantenimiento.normas:
        return const _NormasContent();
      case ModuloMantenimiento.tallas:
        return const _TallasContent();
    }
  }
}

// ── Mini sidebar de Mantenimiento ─────────────────────────────

class _MantenimientoSidebar extends StatelessWidget {
  final ModuloMantenimiento moduloActivo;
  final ValueChanged<ModuloMantenimiento> onModuloChanged;
  final bool isMobile;

  const _MantenimientoSidebar({
    required this.moduloActivo,
    required this.onModuloChanged,
    required this.isMobile,
  });

  @override
  Widget build(BuildContext context) {
    final items = [
      _SidebarItem(
          icon: Icons.business,
          label: 'Áreas',
          modulo: ModuloMantenimiento.areas,
          color: Colors.blue),
      _SidebarItem(
          icon: Icons.people,
          label: 'Trabajadores',
          modulo: ModuloMantenimiento.trabajadores,
          color: Colors.orange),
      _SidebarItem(
          icon: Icons.gavel,
          label: 'Normas',
          modulo: ModuloMantenimiento.normas,
          color: Colors.green),
      _SidebarItem(
          icon: Icons.straighten,
          label: 'Tallas',
          modulo: ModuloMantenimiento.tallas,
          color: Colors.purple),
    ];

    return Container(
      width: isMobile ? 56 : 180,
      decoration: BoxDecoration(
        color: Colors.white,
        border: const Border(right: BorderSide(color: Color(0xFFE0E0E0))),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (!isMobile)
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 20, 16, 8),
              child: Text(
                'Módulos',
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.bold,
                  color: Colors.grey[500],
                  letterSpacing: 1.2,
                ),
              ),
            ),
          const SizedBox(height: 4),
          ...items.map((item) => _buildItem(context, item)),
        ],
      ),
    );
  }

  Widget _buildItem(BuildContext context, _SidebarItem item) {
    final isSelected = moduloActivo == item.modulo;
    if (isMobile) {
      return Tooltip(
        message: item.label,
        child: InkWell(
          onTap: () => onModuloChanged(item.modulo),
          child: Container(
            width: 56,
            height: 56,
            decoration: BoxDecoration(
              color: isSelected ? item.color.withValues(alpha: 0.12) : null,
              border: isSelected
                  ? Border(left: BorderSide(color: item.color, width: 3))
                  : null,
            ),
            child: Icon(item.icon,
                color: isSelected ? item.color : Colors.grey[500], size: 22),
          ),
        ),
      );
    }

    return ListTile(
      dense: true,
      leading: Icon(item.icon,
          size: 20, color: isSelected ? item.color : Colors.grey[600]),
      title: Text(
        item.label,
        style: TextStyle(
          fontSize: 13,
          fontWeight: isSelected ? FontWeight.bold : FontWeight.w500,
          color: isSelected ? item.color : Colors.grey[800],
        ),
      ),
      tileColor: isSelected ? item.color.withValues(alpha: 0.08) : null,
      shape: isSelected
          ? const Border(left: BorderSide(color: AppColors.primary, width: 3))
          : null,
      onTap: () => onModuloChanged(item.modulo),
    );
  }
}

class _SidebarItem {
  final IconData icon;
  final String label;
  final ModuloMantenimiento modulo;
  final Color color;

  const _SidebarItem(
      {required this.icon,
      required this.label,
      required this.modulo,
      required this.color});
}

// ── Widget compartido: Header de módulo ───────────────────────

class _ModuleHeader extends StatelessWidget {
  final String titulo;
  final String subtitulo;
  final String searchHint;
  final ValueChanged<String> onSearch;
  final String labelBoton;
  final VoidCallback onNuevo;
  final VoidCallback onRefresh;

  const _ModuleHeader({
    required this.titulo,
    required this.subtitulo,
    required this.searchHint,
    required this.onSearch,
    required this.labelBoton,
    required this.onNuevo,
    required this.onRefresh,
  });

  @override
  Widget build(BuildContext context) {
    final isMobile = MediaQuery.of(context).size.width < 700;

    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: isMobile ? 16 : 24,
        vertical: isMobile ? 16 : 20,
      ),
      color: Colors.white,
      child: isMobile
          ? Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(titulo,
                              style: const TextStyle(
                                  fontSize: 20, fontWeight: FontWeight.bold)),
                          Text(subtitulo,
                              style: TextStyle(
                                  color: Colors.grey[600], fontSize: 13)),
                        ],
                      ),
                    ),
                    IconButton(
                        onPressed: onRefresh,
                        icon: const Icon(Icons.refresh),
                        tooltip: 'Actualizar'),
                    FilledButton.icon(
                      onPressed: onNuevo,
                      icon: const Icon(Icons.add, size: 16),
                      label: const Text('Nuevo'),
                      style: FilledButton.styleFrom(
                        backgroundColor: AppColors.primary,
                        padding: const EdgeInsets.symmetric(
                            horizontal: 12, vertical: 10),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                TextField(
                  decoration: InputDecoration(
                    hintText: searchHint,
                    prefixIcon: const Icon(Icons.search, size: 20),
                    border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(8)),
                    contentPadding:
                        const EdgeInsets.symmetric(vertical: 0, horizontal: 16),
                    isDense: true,
                  ),
                  onChanged: onSearch,
                ),
              ],
            )
          : Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(titulo,
                          style: const TextStyle(
                              fontSize: 22, fontWeight: FontWeight.bold)),
                      Text(subtitulo,
                          style: TextStyle(
                              color: Colors.grey[600], fontSize: 13)),
                    ],
                  ),
                ),
                SizedBox(
                  width: 230,
                  child: TextField(
                    decoration: InputDecoration(
                      hintText: searchHint,
                      prefixIcon: const Icon(Icons.search, size: 20),
                      border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(8)),
                      contentPadding: const EdgeInsets.symmetric(
                          vertical: 0, horizontal: 16),
                      isDense: true,
                    ),
                    onChanged: onSearch,
                  ),
                ),
                const SizedBox(width: 12),
                IconButton(
                    onPressed: onRefresh,
                    icon: const Icon(Icons.refresh),
                    tooltip: 'Actualizar'),
                const SizedBox(width: 4),
                FilledButton.icon(
                  onPressed: onNuevo,
                  icon: const Icon(Icons.add, size: 16),
                  label: Text(labelBoton),
                  style: FilledButton.styleFrom(
                    backgroundColor: AppColors.primary,
                    padding: const EdgeInsets.symmetric(
                        horizontal: 16, vertical: 14),
                  ),
                ),
              ],
            ),
    );
  }
}

// ── Badge de estado ────────────────────────────────────────────

class _StatusBadge extends StatelessWidget {
  final bool activo;
  const _StatusBadge({required this.activo});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: activo
            ? Colors.green.withValues(alpha: 0.12)
            : Colors.grey.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        activo ? 'Activo' : 'Inactivo',
        style: TextStyle(
          color: activo ? Colors.green[700] : Colors.grey[700],
          fontWeight: FontWeight.bold,
          fontSize: 12,
        ),
      ),
    );
  }
}

// ══════════════════════════════════════════════════════════════
// CONTENT: ÁREAS
// ══════════════════════════════════════════════════════════════

class _AreasContent extends StatefulWidget {
  const _AreasContent();

  @override
  State<_AreasContent> createState() => _AreasContentState();
}

class _AreasContentState extends State<_AreasContent> {
  String _searchQuery = '';
  int _paginaActual = 0;
  int _tamanioPagina = 10;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Consumer<AreasProvider>(
          builder: (_, prov, __) => _ModuleHeader(
            titulo: 'Gestión de Áreas',
            subtitulo: '${prov.totalAreas} áreas registradas',
            searchHint: 'Buscar área...',
            onSearch: (v) => setState(() {
              _searchQuery = v;
              _paginaActual = 0;
            }),
            labelBoton: 'Nueva Área',
            onRefresh: () => context.read<AreasProvider>().cargarTodasAreas(),
            onNuevo: () => showDialog(
              context: context,
              barrierDismissible: false,
              builder: (_) => const RegistrarAreaDialog(),
            ),
          ),
        ),
        Expanded(child: _buildTable()),
      ],
    );
  }

  Widget _buildTable() {
    return Consumer<AreasProvider>(
      builder: (_, provider, __) {
        if (provider.isLoading) {
          return const Center(child: CircularProgressIndicator());
        }

        var filtered = provider.areas;
        if (_searchQuery.isNotEmpty) {
          final q = _searchQuery.toLowerCase();
          filtered = filtered.where((a) {
            return a.nombreArea.toLowerCase().contains(q) ||
                (a.codigoArea?.toLowerCase().contains(q) ?? false) ||
                (a.ubicacion?.toLowerCase().contains(q) ?? false);
          }).toList();
        }

        if (filtered.isEmpty) {
          return Center(
            child: Text('No se encontraron áreas.',
                style: TextStyle(color: Colors.grey[600], fontSize: 16)),
          );
        }

        final totalItems = filtered.length;
        final totalPages = (totalItems / _tamanioPagina).ceil().clamp(1, 9999);
        final paginatedList = filtered
            .skip(_paginaActual * _tamanioPagina)
            .take(_tamanioPagina)
            .toList();

        return _TableCard(
          pagination: PaginationBar(
            paginaActual: _paginaActual,
            totalPaginas: totalPages,
            totalElementos: totalItems,
            tamanioPagina: _tamanioPagina,
            isLoading: false,
            onPaginaCambia: (p) => setState(() => _paginaActual = p),
            onTamanioCambia: (t) => setState(() {
              _tamanioPagina = t;
              _paginaActual = 0;
            }),
          ),
          table: DataTable(
            headingTextStyle: const TextStyle(
                fontWeight: FontWeight.bold, color: Colors.black87),
            dataRowMinHeight: 52,
            dataRowMaxHeight: 52,
            columns: const [
              DataColumn(label: Text('Nombre')),
              DataColumn(label: Text('Código')),
              DataColumn(label: Text('Ubicación')),
              DataColumn(label: Text('Estado')),
              DataColumn(label: Text('Acciones')),
            ],
            rows: paginatedList.map((area) {
              return DataRow(cells: [
                DataCell(Text(area.nombreArea,
                    style: const TextStyle(fontWeight: FontWeight.w500))),
                DataCell(Text(area.codigoArea ?? '-')),
                DataCell(Text(area.ubicacion ?? '-')),
                DataCell(_StatusBadge(activo: area.activo)),
                DataCell(Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    IconButton(
                      icon: const Icon(Icons.info_outline, color: Colors.blue),
                      tooltip: 'Ver detalle',
                      iconSize: 18,
                      onPressed: () => Navigator.pushNamed(
                          context, '/area-detalle',
                          arguments: area.areaId),
                    ),
                    IconButton(
                      icon:
                          const Icon(Icons.edit_outlined, color: Colors.orange),
                      tooltip: 'Editar',
                      iconSize: 18,
                      onPressed: () => showDialog(
                        context: context,
                        barrierDismissible: false,
                        builder: (_) => RegistrarAreaDialog(areaToEdit: area),
                      ),
                    ),
                  ],
                )),
              ]);
            }).toList(),
          ),
        );
      },
    );
  }
}

// ══════════════════════════════════════════════════════════════
// CONTENT: TRABAJADORES
// ══════════════════════════════════════════════════════════════

class _TrabajadoresContent extends StatefulWidget {
  const _TrabajadoresContent();

  @override
  State<_TrabajadoresContent> createState() => _TrabajadoresContentState();
}

class _TrabajadoresContentState extends State<_TrabajadoresContent> {
  String _searchQuery = '';
  int _paginaActual = 0;
  int _tamanioPagina = 10;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Consumer<TrabajadorProvider>(
          builder: (_, prov, __) => _ModuleHeader(
            titulo: 'Gestión de Trabajadores',
            subtitulo:
                '${prov.trabajadores.length} trabajadores registrados',
            searchHint: 'Buscar trabajador...',
            onSearch: (v) => setState(() {
              _searchQuery = v;
              _paginaActual = 0;
            }),
            labelBoton: 'Nuevo Trabajador',
            onRefresh: () =>
                context.read<TrabajadorProvider>().cargarTrabajadores(),
            onNuevo: () => showDialog(
              context: context,
              barrierDismissible: false,
              builder: (_) => const RegistrarTrabajadorDialog(areaId: 1),
            ),
          ),
        ),
        Expanded(child: _buildTable()),
      ],
    );
  }

  Widget _buildTable() {
    return Consumer<TrabajadorProvider>(
      builder: (_, provider, __) {
        if (provider.isLoading) {
          return const Center(child: CircularProgressIndicator());
        }

        var filtered = provider.trabajadores;
        if (_searchQuery.isNotEmpty) {
          final q = _searchQuery.toLowerCase();
          filtered = filtered.where((t) {
            return t.nombreCompleto.toLowerCase().contains(q) ||
                t.dni.toLowerCase().contains(q) ||
                (t.cargo?.toLowerCase().contains(q) ?? false) ||
                (t.email?.toLowerCase().contains(q) ?? false);
          }).toList();
        }

        if (filtered.isEmpty) {
          return Center(
            child: Text('No se encontraron trabajadores.',
                style: TextStyle(color: Colors.grey[600], fontSize: 16)),
          );
        }

        final totalItems = filtered.length;
        final totalPages = (totalItems / _tamanioPagina).ceil().clamp(1, 9999);
        final paginatedList = filtered
            .skip(_paginaActual * _tamanioPagina)
            .take(_tamanioPagina)
            .toList();

        return _TableCard(
          pagination: PaginationBar(
            paginaActual: _paginaActual,
            totalPaginas: totalPages,
            totalElementos: totalItems,
            tamanioPagina: _tamanioPagina,
            isLoading: false,
            onPaginaCambia: (p) => setState(() => _paginaActual = p),
            onTamanioCambia: (t) => setState(() {
              _tamanioPagina = t;
              _paginaActual = 0;
            }),
          ),
          table: DataTable(
            headingTextStyle: const TextStyle(
                fontWeight: FontWeight.bold, color: Colors.black87),
            dataRowMinHeight: 52,
            dataRowMaxHeight: 52,
            columns: const [
              DataColumn(label: Text('Nombre Completo')),
              DataColumn(label: Text('DNI')),
              DataColumn(label: Text('Cargo')),
              DataColumn(label: Text('Email')),
              DataColumn(label: Text('Estado')),
              DataColumn(label: Text('Acciones')),
            ],
            rows: paginatedList.map((t) {
              return DataRow(cells: [
                DataCell(Text(t.nombreCompleto,
                    style: const TextStyle(fontWeight: FontWeight.w500))),
                DataCell(Text(t.dni)),
                DataCell(Text(t.cargo ?? '-')),
                DataCell(Text(t.email ?? '-')),
                DataCell(_StatusBadge(activo: t.activo)),
                DataCell(
                  IconButton(
                    icon:
                        const Icon(Icons.edit_outlined, color: Colors.orange),
                    tooltip: 'Editar',
                    iconSize: 18,
                    onPressed: () => showDialog(
                      context: context,
                      barrierDismissible: false,
                      builder: (_) => RegistrarTrabajadorDialog(
                        areaId: t.areaId,
                        trabajadorAEditar: t,
                      ),
                    ),
                  ),
                ),
              ]);
            }).toList(),
          ),
        );
      },
    );
  }
}

// ══════════════════════════════════════════════════════════════
// CONTENT: NORMAS
// ══════════════════════════════════════════════════════════════

class _NormasContent extends StatefulWidget {
  const _NormasContent();

  @override
  State<_NormasContent> createState() => _NormasContentState();
}

class _NormasContentState extends State<_NormasContent> {
  String _searchQuery = '';
  int _paginaActual = 0;
  int _tamanioPagina = 10;

  // IDs de normas cuyo cambio de estado está en curso (para mostrar spinner).
  final Set<int> _procesando = {};

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Consumer<NormaProvider>(
          builder: (_, prov, __) => _ModuleHeader(
            titulo: 'Gestión de Normas',
            subtitulo: '${prov.normas.length} normas registradas',
            searchHint: 'Buscar norma...',
            onSearch: (v) => setState(() {
              _searchQuery = v;
              _paginaActual = 0;
            }),
            labelBoton: 'Nueva Norma',
            onRefresh: () => context.read<NormaProvider>().cargarTodasNormas(),
            onNuevo: () => showDialog(
              context: context,
              barrierDismissible: false,
              builder: (_) => const _NormaDialog(),
            ),
          ),
        ),
        Expanded(child: _buildTable()),
      ],
    );
  }

  Widget _buildTable() {
    return Consumer<NormaProvider>(
      builder: (_, provider, __) {
        if (provider.isLoading) {
          return const Center(child: CircularProgressIndicator());
        }

        var filtered = provider.normas;
        if (_searchQuery.isNotEmpty) {
          final q = _searchQuery.toLowerCase();
          filtered = filtered.where((n) {
            return n.codigo.toLowerCase().contains(q) ||
                n.nombreCorto.toLowerCase().contains(q) ||
                (n.organismo.toLowerCase().contains(q)) ||
                (n.categoria.toLowerCase().contains(q));
          }).toList();
        }

        if (filtered.isEmpty) {
          return Center(
            child: Text('No se encontraron normas.',
                style: TextStyle(color: Colors.grey[600], fontSize: 16)),
          );
        }

        final totalItems = filtered.length;
        final totalPages = (totalItems / _tamanioPagina).ceil().clamp(1, 9999);
        final paginatedList = filtered
            .skip(_paginaActual * _tamanioPagina)
            .take(_tamanioPagina)
            .toList();

        return _TableCard(
          pagination: PaginationBar(
            paginaActual: _paginaActual,
            totalPaginas: totalPages,
            totalElementos: totalItems,
            tamanioPagina: _tamanioPagina,
            isLoading: false,
            onPaginaCambia: (p) => setState(() => _paginaActual = p),
            onTamanioCambia: (t) => setState(() {
              _tamanioPagina = t;
              _paginaActual = 0;
            }),
          ),
          table: DataTable(
            headingTextStyle: const TextStyle(
                fontWeight: FontWeight.bold, color: Colors.black87),
            dataRowMinHeight: 52,
            dataRowMaxHeight: 52,
            columns: const [
              DataColumn(label: Text('Código')),
              DataColumn(label: Text('Nombre Corto')),
              DataColumn(label: Text('Organismo')),
              DataColumn(label: Text('Categoría')),
              DataColumn(label: Text('Estado')),
              DataColumn(label: Text('Acciones')),
            ],
            rows: paginatedList.map((norma) {
              return DataRow(cells: [
                DataCell(Text(norma.codigo,
                    style: const TextStyle(fontWeight: FontWeight.w500))),
                DataCell(Text(norma.nombreCorto)),
                DataCell(Text(norma.organismo.isEmpty ? '-' : norma.organismo)),
                DataCell(Text(norma.categoria.isEmpty ? '-' : norma.categoria)),
                DataCell(_buildEstadoToggle(norma)),
                DataCell(
                  IconButton(
                    icon: const Icon(Icons.edit_outlined,
                        color: Colors.orange),
                    tooltip: 'Editar',
                    iconSize: 18,
                    onPressed: () => showDialog(
                      context: context,
                      barrierDismissible: false,
                      builder: (_) => _NormaDialog(normaToEdit: norma),
                    ),
                  ),
                ),
              ]);
            }).toList(),
          ),
        );
      },
    );
  }

  /// Switch inline que muestra y controla el estado activo/inactivo.
  Widget _buildEstadoToggle(NormaModel norma) {
    final procesando = _procesando.contains(norma.normaId);
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        SizedBox(
          width: 44,
          height: 44,
          child: Center(
            child: procesando
                ? const SizedBox(
                    width: 18,
                    height: 18,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : Switch(
                    value: norma.activo,
                    activeColor: Colors.green[600],
                    onChanged: (v) => _toggleEstado(norma, v),
                  ),
          ),
        ),
        const SizedBox(width: 6),
        Text(
          norma.activo ? 'Activo' : 'Inactivo',
          style: TextStyle(
            color: norma.activo ? Colors.green[700] : Colors.grey[600],
            fontWeight: FontWeight.w600,
            fontSize: 12,
          ),
        ),
      ],
    );
  }

  Future<void> _toggleEstado(NormaModel norma, bool activar) async {
    setState(() => _procesando.add(norma.normaId));
    final provider = context.read<NormaProvider>();
    final ok = await provider.cambiarEstadoNorma(norma.normaId, activar);
    if (!mounted) return;
    setState(() => _procesando.remove(norma.normaId));

    final messenger = ScaffoldMessenger.of(context);
    messenger.clearSnackBars();
    if (ok) {
      messenger.showSnackBar(SnackBar(
        content: Text(activar
            ? 'Norma "${norma.codigo}" activada'
            : 'Norma "${norma.codigo}" desactivada'),
        backgroundColor: activar ? Colors.green[700] : Colors.grey[800],
        behavior: SnackBarBehavior.floating,
        duration: const Duration(seconds: 4),
        action: SnackBarAction(
          label: 'DESHACER',
          textColor: Colors.white,
          onPressed: () => _toggleEstado(norma, !activar),
        ),
      ));
    } else {
      messenger.showSnackBar(SnackBar(
        content: Text(provider.errorMessage ?? 'No se pudo cambiar el estado'),
        backgroundColor: Colors.red,
        behavior: SnackBarBehavior.floating,
      ));
    }
  }
}

// ── Dialog Norma ────────────────────────────────────────────────

class _NormaDialog extends StatefulWidget {
  final NormaModel? normaToEdit;
  const _NormaDialog({this.normaToEdit});

  @override
  State<_NormaDialog> createState() => _NormaDialogState();
}

class _NormaDialogState extends State<_NormaDialog> {
  // Valores válidos del backend (enums NormaEpp.Organismo / Categoria)
  static const List<String> _organismos = [
    'ANSI', 'ISO', 'NTP', 'NIOSH', 'EN', 'OSHA', 'GB', 'AS_NZS', 'OTRO',
  ];
  static const List<String> _categorias = [
    'CABEZA', 'OJOS', 'OIDOS', 'RESPIRATORIA', 'MANOS', 'PIES',
    'CAIDAS', 'CUERPO', 'SENALIZACION', 'MULTIPLE',
  ];

  final _formKey = GlobalKey<FormState>();
  late TextEditingController _codigoCtrl;
  late TextEditingController _nombreCtrl;
  late TextEditingController _descripcionCtrl;
  String? _organismo;
  String? _categoria;
  bool _isSaving = false;

  bool get _esEdicion => widget.normaToEdit != null;

  @override
  void initState() {
    super.initState();
    final n = widget.normaToEdit;
    _codigoCtrl = TextEditingController(text: n?.codigo ?? '');
    _nombreCtrl = TextEditingController(text: n?.nombreCorto ?? '');
    _descripcionCtrl = TextEditingController(text: n?.descripcion ?? '');
    _organismo = _organismos.contains(n?.organismo) ? n!.organismo : null;
    _categoria = _categorias.contains(n?.categoria) ? n!.categoria : null;
  }

  @override
  void dispose() {
    _codigoCtrl.dispose();
    _nombreCtrl.dispose();
    _descripcionCtrl.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _isSaving = true);

    final provider = context.read<NormaProvider>();
    bool ok = false;
    if (_esEdicion) {
      ok = await provider.actualizarNorma(
        id: widget.normaToEdit!.normaId,
        codigo: _codigoCtrl.text.trim(),
        nombreCorto: _nombreCtrl.text.trim(),
        descripcion: _descripcionCtrl.text.trim().isEmpty
            ? null
            : _descripcionCtrl.text.trim(),
        organismo: _organismo,
        categoria: _categoria,
      );
    } else {
      ok = await provider.crearNorma(
        codigo: _codigoCtrl.text.trim(),
        nombreCorto: _nombreCtrl.text.trim(),
        descripcion: _descripcionCtrl.text.trim().isEmpty
            ? null
            : _descripcionCtrl.text.trim(),
        organismo: _organismo,
        categoria: _categoria,
      );
    }

    if (!mounted) return;
    setState(() => _isSaving = false);

    if (ok) {
      Navigator.pop(context);
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
          content: Text('Norma guardada'),
          backgroundColor: Colors.green));
    } else {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
          content: Text(provider.errorMessage ?? 'Error al guardar la norma'),
          backgroundColor: Colors.red));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Container(
        width: 420,
        padding: const EdgeInsets.all(24),
        child: Form(
          key: _formKey,
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(_esEdicion ? 'Editar Norma' : 'Nueva Norma',
                    style: const TextStyle(
                        fontSize: 20, fontWeight: FontWeight.bold)),
                const SizedBox(height: 16),
                TextFormField(
                  controller: _codigoCtrl,
                  decoration: const InputDecoration(
                      labelText: 'Código *', border: OutlineInputBorder()),
                  validator: (v) =>
                      v == null || v.isEmpty ? 'Campo requerido' : null,
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: _nombreCtrl,
                  decoration: const InputDecoration(
                      labelText: 'Nombre Corto *',
                      border: OutlineInputBorder()),
                  validator: (v) =>
                      v == null || v.isEmpty ? 'Campo requerido' : null,
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: _descripcionCtrl,
                  decoration: const InputDecoration(
                      labelText: 'Descripción', border: OutlineInputBorder()),
                  maxLines: 2,
                ),
                const SizedBox(height: 12),
                DropdownButtonFormField<String>(
                  value: _organismo,
                  isExpanded: true,
                  decoration: const InputDecoration(
                      labelText: 'Organismo *', border: OutlineInputBorder()),
                  items: _organismos
                      .map((o) => DropdownMenuItem(value: o, child: Text(o)))
                      .toList(),
                  onChanged: (v) => setState(() => _organismo = v),
                  validator: (v) =>
                      v == null ? 'Seleccione un organismo' : null,
                ),
                const SizedBox(height: 12),
                DropdownButtonFormField<String>(
                  value: _categoria,
                  isExpanded: true,
                  decoration: const InputDecoration(
                      labelText: 'Categoría *', border: OutlineInputBorder()),
                  items: _categorias
                      .map((c) => DropdownMenuItem(value: c, child: Text(c)))
                      .toList(),
                  onChanged: (v) => setState(() => _categoria = v),
                  validator: (v) =>
                      v == null ? 'Seleccione una categoría' : null,
                ),
                const SizedBox(height: 20),
                Row(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    TextButton(
                        onPressed: () => Navigator.pop(context),
                        child: const Text('Cancelar')),
                    const SizedBox(width: 8),
                    FilledButton(
                      onPressed: _isSaving ? null : _submit,
                      child: _isSaving
                          ? const SizedBox(
                              width: 16,
                              height: 16,
                              child: CircularProgressIndicator(
                                  strokeWidth: 2, color: Colors.white))
                          : Text(_esEdicion ? 'Actualizar' : 'Crear'),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

// ══════════════════════════════════════════════════════════════
// CONTENT: TALLAS
// ══════════════════════════════════════════════════════════════

class _TallasContent extends StatefulWidget {
  const _TallasContent();

  @override
  State<_TallasContent> createState() => _TallasContentState();
}

class _TallasContentState extends State<_TallasContent> {
  String _searchQuery = '';
  int _paginaActual = 0;
  int _tamanioPagina = 10;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Consumer<TallaProvider>(
          builder: (_, prov, __) => _ModuleHeader(
            titulo: 'Gestión de Tallas',
            subtitulo: '${prov.tallas.length} tallas registradas',
            searchHint: 'Buscar talla...',
            onSearch: (v) => setState(() {
              _searchQuery = v;
              _paginaActual = 0;
            }),
            labelBoton: 'Nueva Talla',
            onRefresh: () => context.read<TallaProvider>().recargar(),
            onNuevo: () => showDialog(
              context: context,
              barrierDismissible: false,
              builder: (_) => const _TallaDialog(),
            ),
          ),
        ),
        Expanded(child: _buildTable()),
      ],
    );
  }

  Widget _buildTable() {
    return Consumer<TallaProvider>(
      builder: (_, provider, __) {
        if (provider.isLoading) {
          return const Center(child: CircularProgressIndicator());
        }

        var filtered = provider.tallas;
        if (_searchQuery.isNotEmpty) {
          final q = _searchQuery.toLowerCase();
          filtered =
              filtered.where((t) => t.nombre.toLowerCase().contains(q)).toList();
        }

        if (filtered.isEmpty) {
          return Center(
            child: Text('No se encontraron tallas.',
                style: TextStyle(color: Colors.grey[600], fontSize: 16)),
          );
        }

        final totalItems = filtered.length;
        final totalPages = (totalItems / _tamanioPagina).ceil().clamp(1, 9999);
        final paginatedList = filtered
            .skip(_paginaActual * _tamanioPagina)
            .take(_tamanioPagina)
            .toList();

        return _TableCard(
          pagination: PaginationBar(
            paginaActual: _paginaActual,
            totalPaginas: totalPages,
            totalElementos: totalItems,
            tamanioPagina: _tamanioPagina,
            isLoading: false,
            onPaginaCambia: (p) => setState(() => _paginaActual = p),
            onTamanioCambia: (t) => setState(() {
              _tamanioPagina = t;
              _paginaActual = 0;
            }),
          ),
          table: DataTable(
            headingTextStyle: const TextStyle(
                fontWeight: FontWeight.bold, color: Colors.black87),
            dataRowMinHeight: 52,
            dataRowMaxHeight: 52,
            columns: const [
              DataColumn(label: Text('Nombre de Talla')),
              DataColumn(label: Text('Orden')),
              DataColumn(label: Text('Acciones')),
            ],
            rows: paginatedList.map((talla) {
              return DataRow(cells: [
                DataCell(Text(talla.nombre,
                    style: const TextStyle(fontWeight: FontWeight.w500))),
                DataCell(Text('${talla.ordenVisualizacion ?? '-'}')),
                DataCell(
                  IconButton(
                    icon:
                        const Icon(Icons.edit_outlined, color: Colors.orange),
                    tooltip: 'Editar',
                    iconSize: 18,
                    onPressed: () => showDialog(
                      context: context,
                      barrierDismissible: false,
                      builder: (_) => _TallaDialog(tallaToEdit: talla),
                    ),
                  ),
                ),
              ]);
            }).toList(),
          ),
        );
      },
    );
  }
}

// ── Dialog Talla ────────────────────────────────────────────────

class _TallaDialog extends StatefulWidget {
  final TallaModel? tallaToEdit;
  const _TallaDialog({this.tallaToEdit});

  @override
  State<_TallaDialog> createState() => _TallaDialogState();
}

class _TallaDialogState extends State<_TallaDialog> {
  final _formKey = GlobalKey<FormState>();
  late TextEditingController _nombreCtrl;
  late TextEditingController _ordenCtrl;
  bool _isSaving = false;

  bool get _esEdicion => widget.tallaToEdit != null;

  @override
  void initState() {
    super.initState();
    final t = widget.tallaToEdit;
    _nombreCtrl = TextEditingController(text: t?.nombre ?? '');
    _ordenCtrl = TextEditingController(
        text: t?.ordenVisualizacion != null
            ? t!.ordenVisualizacion.toString()
            : '');
  }

  @override
  void dispose() {
    _nombreCtrl.dispose();
    _ordenCtrl.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _isSaving = true);

    final provider = context.read<TallaProvider>();
    bool ok = false;
    try {
      if (_esEdicion) {
        ok = await provider.actualizarTalla(
          id: widget.tallaToEdit!.tallaId,
          nombre: _nombreCtrl.text.trim(),
          orden: int.tryParse(_ordenCtrl.text.trim()),
        );
      } else {
        ok = await provider.crearTalla(
          nombre: _nombreCtrl.text.trim(),
          orden: int.tryParse(_ordenCtrl.text.trim()),
        );
      }
    } catch (_) {
      ok = false;
    }

    if (!mounted) return;
    setState(() => _isSaving = false);

    if (ok) {
      Navigator.pop(context);
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
          content: Text('Talla actualizada correctamente'),
          backgroundColor: Colors.green));
    } else {
      final errMsg = context.read<TallaProvider>().errorMessage ??
          'Error al guardar la talla';
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
          content: Text(errMsg), backgroundColor: Colors.red));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Container(
        width: 380,
        padding: const EdgeInsets.all(24),
        child: Form(
          key: _formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(_esEdicion ? 'Editar Talla' : 'Nueva Talla',
                  style: const TextStyle(
                      fontSize: 20, fontWeight: FontWeight.bold)),
              const SizedBox(height: 16),
              TextFormField(
                controller: _nombreCtrl,
                decoration: const InputDecoration(
                    labelText: 'Nombre *', border: OutlineInputBorder()),
                validator: (v) =>
                    v == null || v.isEmpty ? 'Campo requerido' : null,
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _ordenCtrl,
                decoration: const InputDecoration(
                    labelText: 'Orden de Visualización',
                    border: OutlineInputBorder()),
                keyboardType: TextInputType.number,
              ),
              const SizedBox(height: 20),
              Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  TextButton(
                      onPressed: () => Navigator.pop(context),
                      child: const Text('Cancelar')),
                  const SizedBox(width: 8),
                  FilledButton(
                    onPressed: _isSaving ? null : _submit,
                    child: _isSaving
                        ? const SizedBox(
                            width: 16,
                            height: 16,
                            child: CircularProgressIndicator(
                                strokeWidth: 2, color: Colors.white))
                        : Text(_esEdicion ? 'Actualizar' : 'Crear'),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ── Card contenedor de tabla ─────────────────────────────────

class _TableCard extends StatelessWidget {
  final DataTable table;
  final PaginationBar pagination;

  const _TableCard({required this.table, required this.pagination});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(16.0),
      child: Card(
        elevation: 0,
        shape: RoundedRectangleBorder(
          side: BorderSide(color: Colors.grey.shade300),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Expanded(
              child: SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: SingleChildScrollView(
                  child: table,
                ),
              ),
            ),
            const Divider(height: 1),
            pagination,
          ],
        ),
      ),
    );
  }
}
