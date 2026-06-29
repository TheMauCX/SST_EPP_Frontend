import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/trabajador_provider.dart';
import '../../providers/auth_provider.dart';
import '../../../core/constants/app_colors.dart';
import '../../widgets/app_sidebar.dart';
import '../../widgets/pagination_bar.dart';
import '../areas/widgets/registrar_trabajador_dialog.dart';

class MantenimientoTrabajadoresScreen extends StatefulWidget {
  const MantenimientoTrabajadoresScreen({super.key});

  @override
  State<MantenimientoTrabajadoresScreen> createState() =>
      _MantenimientoTrabajadoresScreenState();
}

class _MantenimientoTrabajadoresScreenState
    extends State<MantenimientoTrabajadoresScreen> {
  final _scaffoldKey = GlobalKey<ScaffoldState>();
  bool _isSidebarOpen = true;
  String _searchQuery = '';
  
  int _paginaActual = 0;
  int _tamanioPagina = 10;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<TrabajadorProvider>().cargarTrabajadores();
    });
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
        title: const Text('Mantenimiento: Trabajadores',
            style: TextStyle(fontWeight: FontWeight.bold)),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: () =>
                context.read<TrabajadorProvider>().cargarTrabajadores(),
          ),
          const SizedBox(width: 8),
        ],
      ),
      drawer: isDesktop
          ? null
          : Drawer(
              child: AppSidebar(
                  auth: authProvider, selectedRoute: '/mantenimiento')),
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
                    child: AppSidebar(
                        auth: authProvider, selectedRoute: '/mantenimiento'),
                  ),
                ),
              ),
            ),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                _buildHeader(),
                Expanded(child: _buildTable()),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildHeader() {
    final isMobile = MediaQuery.of(context).size.width < 700;

    final titulo = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Gestión de Trabajadores',
          style: TextStyle(
              fontSize: isMobile ? 20 : 24, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 4),
        Consumer<TrabajadorProvider>(
          builder: (_, prov, __) => Text(
            '${prov.trabajadores.length} trabajadores registrados',
            style: TextStyle(color: Colors.grey[600], fontSize: 13),
          ),
        ),
      ],
    );

    final buscador = TextField(
      decoration: InputDecoration(
        hintText: 'Buscar trabajador...',
        prefixIcon: const Icon(Icons.search),
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
        contentPadding:
            const EdgeInsets.symmetric(vertical: 0, horizontal: 16),
        isDense: true,
      ),
      onChanged: (val) => setState(() => _searchQuery = val),
    );

    final boton = FilledButton.icon(
      onPressed: () {
        showDialog(
          context: context,
          barrierDismissible: false,
          builder: (_) => const RegistrarTrabajadorDialog(areaId: 1),
        );
      },
      icon: const Icon(Icons.add),
      label: Text(isMobile ? 'Nuevo' : 'Nuevo Trabajador'),
      style: FilledButton.styleFrom(
        backgroundColor: AppColors.primary,
        padding: EdgeInsets.symmetric(
            horizontal: isMobile ? 12 : 20, vertical: isMobile ? 12 : 16),
      ),
    );

    return Container(
      padding: EdgeInsets.all(isMobile ? 16 : 24),
      color: Colors.white,
      child: isMobile
          ? Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(children: [Expanded(child: titulo), boton]),
                const SizedBox(height: 12),
                buscador,
              ],
            )
          : Row(
              children: [
                Expanded(child: titulo),
                SizedBox(width: 250, child: buscador),
                const SizedBox(width: 16),
                boton,
              ],
            ),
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

        final totalItems = filtered.length;
        final totalPages = (totalItems / _tamanioPagina).ceil();
        final paginatedList = filtered
            .skip(_paginaActual * _tamanioPagina)
            .take(_tamanioPagina)
            .toList();

        if (filtered.isEmpty) {
          return Center(
            child: Text(
              'No se encontraron trabajadores.',
              style: TextStyle(color: Colors.grey[600], fontSize: 16),
            ),
          );
        }

        return Card(
          margin: const EdgeInsets.all(24.0),
          elevation: 0,
          shape: RoundedRectangleBorder(
            side: BorderSide(color: Colors.grey.shade300),
            borderRadius: BorderRadius.circular(12),
          ),
          clipBehavior: Clip.antiAlias,
          child: Column(
            children: [
              Expanded(
                child: SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: ConstrainedBox(
                    constraints: BoxConstraints(
                        minWidth: MediaQuery.of(context).size.width -
                            (MediaQuery.of(context).size.width < 700
                                ? 48
                                : (_isSidebarOpen ? 308 : 48))),
                    child: SingleChildScrollView(
                      child: DataTable(
                    headingTextStyle: const TextStyle(
                      fontWeight: FontWeight.bold,
                      color: Colors.black87,
                    ),
                    dataRowMinHeight: 56,
                    dataRowMaxHeight: 56,
                    columns: const [
                      DataColumn(label: Text('Nombre Completo')),
                      DataColumn(label: Text('DNI')),
                      DataColumn(label: Text('Cargo')),
                      DataColumn(label: Text('Email')),
                      DataColumn(label: Text('Estado')),
                      DataColumn(label: Text('Acciones')),
                    ],
                    rows: paginatedList.map((trabajador) {
                      return DataRow(
                        cells: [
                          DataCell(Text(trabajador.nombreCompleto,
                              style: const TextStyle(fontWeight: FontWeight.w500))),
                          DataCell(Text(trabajador.dni)),
                          DataCell(Text(trabajador.cargo ?? '-')),
                          DataCell(Text(trabajador.email ?? '-')),
                          DataCell(
                            Container(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 12, vertical: 6),
                              decoration: BoxDecoration(
                                color: trabajador.activo
                                    ? Colors.green.withOpacity(0.1)
                                    : Colors.grey.withOpacity(0.1),
                                borderRadius: BorderRadius.circular(20),
                              ),
                              child: Text(
                                trabajador.activo ? 'Activo' : 'Inactivo',
                                style: TextStyle(
                                  color: trabajador.activo
                                      ? Colors.green[700]
                                      : Colors.grey[700],
                                  fontWeight: FontWeight.bold,
                                  fontSize: 12,
                                ),
                              ),
                            ),
                          ),
                          DataCell(
                            Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                IconButton(
                                  icon: const Icon(Icons.edit_outlined,
                                      color: Colors.blue),
                                  tooltip: 'Editar',
                                  onPressed: () {
                                    showDialog(
                                      context: context,
                                      barrierDismissible: false,
                                      builder: (_) => RegistrarTrabajadorDialog(
                                        areaId: trabajador.areaId,
                                        trabajadorAEditar: trabajador,
                                      ),
                                    );
                                  },
                                ),
                              ],
                            ),
                          ),
                        ],
                      );
                    }).toList(),
                      ),
                    ),
                  ),
                ),
              ),
              PaginationBar(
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
            ],
          ),
        );
      },
    );
  }
}
