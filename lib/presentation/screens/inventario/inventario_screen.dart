import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../data/models/inventario_central_model.dart';
import '../../providers/inventario_provider.dart';
import '../../providers/auth_provider.dart';
import 'registrar_compra_screen.dart';

class InventarioScreen extends StatefulWidget {
  const InventarioScreen({Key? key}) : super(key: key);

  @override
  State<InventarioScreen> createState() => _InventarioScreenState();
}

class _InventarioScreenState extends State<InventarioScreen> {
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();
  bool _isSidebarOpen = true;

  final TextEditingController _searchCtrl = TextEditingController();
  String _searchQuery = '';
  String? _selectedProveedor = 'Todos';
  String? _selectedEstado = 'Todos';

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      Provider.of<InventarioProvider>(context, listen: false).cargarInventario();
    });
  }

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  List<String> _getProveedores(List<InventarioCentral> inv) {
    final Set<String> provs = {'Todos'};
    for (var item in inv) {
      if (item.proveedor != null && item.proveedor!.isNotEmpty) {
        provs.add(item.proveedor!);
      }
    }
    final list = provs.toList();
    list.sort();
    return list;
  }

  List<String> _getEstados(List<InventarioCentral> inv) {
    final Set<String> estados = {'Todos'};
    for (var item in inv) {
      estados.add(item.estadoNombre);
    }
    final list = estados.toList();
    list.sort();
    return list;
  }

  void _irARegistrarCompra() {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => const RegistrarCompraScreen()),
    ).then((_) {
      Provider.of<InventarioProvider>(context, listen: false).cargarInventario();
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
        title: const Text('Inventario Central', style: TextStyle(fontWeight: FontWeight.bold)),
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
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            tooltip: 'Actualizar Inventario',
            onPressed: () => Provider.of<InventarioProvider>(context, listen: false).cargarInventario(),
          ),
          const SizedBox(width: 16),
        ],
      ),
      drawer: isDesktop ? null : Drawer(child: _buildSidebarMenu(context, authProvider)),
      body: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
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
          
          Expanded(child: _buildMainContent(context)),
        ],
      ),
      floatingActionButton: !isDesktop
          ? FloatingActionButton.extended(
              onPressed: () => _irARegistrarCompra(),
              icon: const Icon(Icons.add_shopping_cart),
              label: const Text('Ingresar'),
            )
          : null,
    );
  }

  // =========================================================================
  // MENÚ LATERAL (SIDEBAR / DRAWER)
  // =========================================================================
  Widget _buildSidebarMenu(BuildContext context, AuthProvider authProvider) {
    final user = authProvider.user;
    return Column(
      children: [
        UserAccountsDrawerHeader(
          decoration: BoxDecoration(color: Colors.blueGrey[900]),
          accountName: Text(user?.nombreUsuario ?? 'Usuario', style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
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
                Navigator.pushReplacementNamed(context, '/home');
              }),
              _buildMenuItem(Icons.book, 'Catálogo de EPPs', () {
                Navigator.pushReplacementNamed(context, '/catalogo');
              }),
              _buildMenuItem(Icons.inventory_2, 'Inventario Central', () {
                if (!MediaQuery.of(context).size.width.isFinite || MediaQuery.of(context).size.width <= 900) {
                  Navigator.pop(context);
                }
              }),
              _buildMenuItem(Icons.business, 'Gestión de Áreas', () {
                Navigator.pushReplacementNamed(context, '/areas');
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
  // CONTENIDO PRINCIPAL
  // =========================================================================
  Widget _buildMainContent(BuildContext context) {
    final isDesktop = MediaQuery.of(context).size.width > 900;

    return Consumer<InventarioProvider>(
      builder: (context, provider, child) {
        if (provider.isLoading) {
          return const Center(child: CircularProgressIndicator());
        }

        if (provider.errorMessage != null && provider.inventario.isEmpty) {
          return Center(child: Text('Error: ${provider.errorMessage}', style: const TextStyle(color: Colors.red)));
        }

        final inventarioTotal = provider.inventario;

        int totalEppsTipos = inventarioTotal.length;
        double valorTotalStock = 0.0;
        int eppsConBajoStock = 0;

        for (var item in inventarioTotal) {
          valorTotalStock += (item.cantidadActual * (item.costoUnitario ?? 0.0));
          if (item.necesitaReposicion) eppsConBajoStock++;
        }

        final proveedoresDisponibles = _getProveedores(inventarioTotal);
        final estadosDisponibles = _getEstados(inventarioTotal);

        final listaFiltrada = inventarioTotal.where((item) {
          final query = _searchQuery.toLowerCase();
          final matchSearch = item.eppNombre.toLowerCase().contains(query);
          final matchProv = _selectedProveedor == 'Todos' || item.proveedor == _selectedProveedor;
          final matchEstado = _selectedEstado == 'Todos' || item.estadoNombre == _selectedEstado;

          return matchSearch && matchProv && matchEstado;
        }).toList();

        return CustomScrollView(
          slivers: [
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
                child: Wrap(
                  spacing: 16,
                  runSpacing: 16,
                  alignment: WrapAlignment.center,
                  children: [
                    _buildStatCard(
                      title: 'Tipos de EPPs',
                      value: '$totalEppsTipos',
                      icon: Icons.category_outlined,
                      color: Colors.blue,
                      width: isDesktop ? 250 : double.infinity,
                    ),
                    _buildStatCard(
                      title: 'Valor Total Stock',
                      value: 'S/. ${valorTotalStock.toStringAsFixed(2)}',
                      icon: Icons.account_balance_wallet_outlined,
                      color: Colors.green,
                      width: isDesktop ? 300 : double.infinity,
                    ),
                    _buildStatCard(
                      title: 'Alertas de Stock',
                      value: '$eppsConBajoStock',
                      icon: Icons.warning_amber_rounded,
                      color: eppsConBajoStock > 0 ? Colors.orange : Colors.grey,
                      width: isDesktop ? 250 : double.infinity,
                    ),
                  ],
                ),
              ),
            ),

            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
                child: Container(
                  padding: const EdgeInsets.all(16.0),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(12),
                    boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.03), blurRadius: 8, offset: const Offset(0, 2))],
                  ),
                  child: Wrap(
                    spacing: 16,
                    runSpacing: 16,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: [
                      ConstrainedBox(
                        constraints: BoxConstraints(
                          minWidth: 180,
                          maxWidth: isDesktop ? 400 : double.infinity,
                        ),
                        child: TextField(
                          controller: _searchCtrl,
                          decoration: InputDecoration(
                            hintText: 'Buscar EPP por nombre...',
                            prefixIcon: const Icon(Icons.search),
                            border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
                            contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                            filled: true,
                            fillColor: Colors.grey[50],
                          ),
                          onChanged: (val) => setState(() => _searchQuery = val),
                        ),
                      ),
                      ConstrainedBox(
                        constraints: BoxConstraints(
                          minWidth: 140,
                          maxWidth: isDesktop ? 300 : double.infinity,
                        ),
                        child: DropdownButtonFormField<String>(
                          decoration: InputDecoration(
                            labelText: 'Proveedor',
                            border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
                            contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                          ),
                          value: proveedoresDisponibles.contains(_selectedProveedor) ? _selectedProveedor : 'Todos',
                          items: proveedoresDisponibles.map((p) => DropdownMenuItem(value: p, child: Text(p, overflow: TextOverflow.ellipsis))).toList(),
                          onChanged: (val) => setState(() => _selectedProveedor = val),
                        ),
                      ),
                      ConstrainedBox(
                        constraints: BoxConstraints(
                          minWidth: 130,
                          maxWidth: isDesktop ? 240 : double.infinity,
                        ),
                        child: DropdownButtonFormField<String>(
                          decoration: InputDecoration(
                            labelText: 'Estado',
                            border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
                            contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                          ),
                          value: estadosDisponibles.contains(_selectedEstado) ? _selectedEstado : 'Todos',
                          items: estadosDisponibles.map((e) => DropdownMenuItem(value: e, child: Text(e))).toList(),
                          onChanged: (val) => setState(() => _selectedEstado = val),
                        ),
                      ),
                      if (isDesktop)
                        ElevatedButton.icon(
                          icon: const Icon(Icons.add_shopping_cart),
                          label: const Text('Comprar / Ingresar'),
                          style: ElevatedButton.styleFrom(
                            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                          ),
                          onPressed: () => _irARegistrarCompra(),
                        ),
                    ],
                  ),
                ),
              ),
            ),

            if (listaFiltrada.isEmpty)
              SliverFillRemaining(
                child: Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.inventory_2_outlined, size: 64, color: Colors.grey[400]),
                      const SizedBox(height: 16),
                      Text('No hay resultados.', style: TextStyle(fontSize: 18, color: Colors.grey[600])),
                    ],
                  ),
                ),
              )
            else
              SliverPadding(
                padding: const EdgeInsets.all(16.0),
                sliver: SliverList(
                  delegate: SliverChildBuilderDelegate(
                    (context, index) {
                      return _buildInventoryRowCard(listaFiltrada[index]);
                    },
                    childCount: listaFiltrada.length,
                  ),
                ),
              ),
          ],
        );
      },
    );
  }

  Widget _buildStatCard({required String title, required String value, required IconData icon, required Color color, required double width}) {
    return Container(
      width: width,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: color.withOpacity(0.3), width: 1.5),
        boxShadow: [
          BoxShadow(color: color.withOpacity(0.1), blurRadius: 10, offset: const Offset(0, 4)),
        ],
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(color: color.withOpacity(0.1), shape: BoxShape.circle),
            child: Icon(icon, color: color, size: 28),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: TextStyle(color: Colors.grey[600], fontSize: 13, fontWeight: FontWeight.w600)),
                const SizedBox(height: 4),
                Text(value, style: const TextStyle(color: Colors.black87, fontSize: 22, fontWeight: FontWeight.bold)),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildInventoryRowCard(InventarioCentral item) {
    final bool isWarning = item.necesitaReposicion;

    return Card(
      elevation: 1,
      margin: const EdgeInsets.only(bottom: 12),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: BorderSide(color: isWarning ? Colors.orangeAccent : Colors.grey.shade200, width: isWarning ? 2 : 1),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Wrap(
          spacing: 20,
          runSpacing: 16,
          crossAxisAlignment: WrapCrossAlignment.center,
          alignment: WrapAlignment.spaceBetween,
          children: [
            SizedBox(
              width: 250,
              child: Text(
                item.eppNombre,
                style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
              ),
            ),
            Wrap(
              spacing: 24,
              runSpacing: 12,
              children: [
                _buildStatColumn('Costo Unit.', 'S/. ${item.costoUnitario?.toStringAsFixed(2) ?? "0.00"}', Icons.monetization_on_outlined),
                _buildStatColumn('Proveedor', item.proveedor ?? '-', Icons.local_shipping_outlined),
                _buildStatColumn('Lote', item.lote ?? '-', Icons.layers_outlined),
                _buildStatColumn('Adquisición', item.fechaAdquisicion ?? '-', Icons.calendar_today_outlined),
              ],
            ),
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                  decoration: BoxDecoration(
                    color: item.colorEstado.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(color: item.colorEstado.withOpacity(0.5)),
                  ),
                  child: Text(
                    item.estadoNombre,
                    style: TextStyle(color: item.colorEstado, fontWeight: FontWeight.bold, fontSize: 12),
                  ),
                ),
                const SizedBox(width: 16),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                  decoration: BoxDecoration(
                    color: item.necesitaReposicion ? Colors.red[50] : Colors.blue[50],
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: item.necesitaReposicion ? Colors.red : Colors.blue.shade200),
                  ),
                  child: Column(
                    children: [
                      const Text('CANTIDAD', style: TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: Colors.grey)),
                      Text(
                        '${item.cantidadActual}',
                        style: TextStyle(
                          fontSize: 22, 
                          fontWeight: FontWeight.bold, 
                          color: item.necesitaReposicion ? Colors.red : Colors.blue[800]
                        ),
                      ),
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

  Widget _buildStatColumn(String label, String value, IconData icon) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 14, color: Colors.grey[500]),
            const SizedBox(width: 4),
            Text(label, style: TextStyle(color: Colors.grey[500], fontSize: 12)),
          ],
        ),
        const SizedBox(height: 4),
        Text(value, style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 14)),
      ],
    );
  }
}