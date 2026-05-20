import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../data/models/catalogo_epp_model.dart';
import '../../providers/catalogo_provider.dart';
import '../../providers/auth_provider.dart';
import 'widgets/catalogo_form_dialog.dart';

class CatalogoScreen extends StatefulWidget {
  const CatalogoScreen({Key? key}) : super(key: key);

  @override
  State<CatalogoScreen> createState() => _CatalogoScreenState();
}

class _CatalogoScreenState extends State<CatalogoScreen> {
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();
  bool _isSidebarOpen = true;

  final TextEditingController _searchCtrl = TextEditingController();
  String _searchQuery = '';
  String? _selectedFabricante = 'Todos';
  String? _selectedTipoUso = 'Todos';

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      Provider.of<CatalogoProvider>(context, listen: false).cargarCatalogo();
    });
  }

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  void _mostrarFormulario([dynamic epp]) {
    showDialog(
      context: context,
      builder: (context) => CatalogoFormDialog(eppToEdit: epp),
    );
  }

  void _mostrarAlerta(String mensaje, {bool esError = false}) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(mensaje),
        backgroundColor: esError ? Colors.red : Colors.green,
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  void _confirmarEliminacion(int id, String nombre) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Eliminar EPP'),
        content: Text('¿Estás seguro de eliminar "$nombre" del catálogo?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: const Text('Cancelar'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            onPressed: () async {
              Navigator.of(ctx).pop();
              final provider = Provider.of<CatalogoProvider>(
                context,
                listen: false,
              );
              final exito = await provider.eliminarEpp(id);
              if (exito) {
                _mostrarAlerta('El EPP "$nombre" fue eliminado.');
              } else {
                _mostrarAlerta(
                  provider.errorMessage ?? 'Error al eliminar.',
                  esError: true,
                );
              }
            },
            child: const Text('Eliminar', style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
  }

  List<String> _getFabricantes(List<CatalogoEpp> epps) {
    final Set<String> fabs = {'Todos'};
    for (var epp in epps) {
      if (epp.fabricante.isNotEmpty) fabs.add(epp.fabricante);
    }
    final list = fabs.toList();
    list.sort(); 
    return list;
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
            if (isDesktop) {
              setState(() => _isSidebarOpen = !_isSidebarOpen);
            } else {
              _scaffoldKey.currentState?.openDrawer();
            }
          },
        ),
        title: const Text(
          'Catálogo de EPPs',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            tooltip: 'Actualizar Catálogo',
            onPressed: () => Provider.of<CatalogoProvider>(
              context,
              listen: false,
            ).cargarCatalogo(),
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
          ? FloatingActionButton(
              onPressed: () => _mostrarFormulario(),
              child: const Icon(Icons.add),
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
                Navigator.pushReplacementNamed(context, '/home');
              }),
              _buildMenuItem(Icons.book, 'Catálogo de EPPs', () {
                // Ya estamos aquí, solo cerramos en móvil
                if (!MediaQuery.of(context).size.width.isFinite || MediaQuery.of(context).size.width <= 900) {
                  Navigator.pop(context);
                }
              }),
              _buildMenuItem(Icons.inventory_2, 'Inventario Central', () {
                Navigator.pushReplacementNamed(context, '/inventario');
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
    return Consumer<CatalogoProvider>(
      builder: (context, provider, child) {
        if (provider.isLoading) {
          return const Center(child: CircularProgressIndicator());
        }

        if (provider.errorMessage != null && provider.catalogoEpps.isEmpty) {
          return Center(
            child: Text(
              'Error: ${provider.errorMessage}',
              style: const TextStyle(color: Colors.red),
            ),
          );
        }

        final fabricantesDisponibles = _getFabricantes(provider.catalogoEpps);

        final listaFiltrada = provider.catalogoEpps.where((epp) {
          final matchSearch = epp.nombreEpp.toLowerCase().contains(_searchQuery.toLowerCase()) ||
                              epp.caracteristicas.toLowerCase().contains(_searchQuery.toLowerCase());
          final matchFabricante = _selectedFabricante == 'Todos' || epp.fabricante == _selectedFabricante;
          final matchTipo = _selectedTipoUso == 'Todos' || epp.tipoUso == _selectedTipoUso;
          return matchSearch && matchFabricante && matchTipo;
        }).toList();

        return Column(
          children: [
            Container(
              padding: const EdgeInsets.all(16.0),
              decoration: BoxDecoration(
                color: Colors.white,
                boxShadow: [
                  BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 4, offset: const Offset(0, 2)),
                ],
              ),
              child: Wrap(
                spacing: 16,
                runSpacing: 16,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  SizedBox(
                    width: 300,
                    child: TextField(
                      controller: _searchCtrl,
                      decoration: InputDecoration(
                        hintText: 'Buscar EPP...',
                        prefixIcon: const Icon(Icons.search),
                        border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
                        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                        filled: true,
                        fillColor: Colors.grey[100],
                      ),
                      onChanged: (val) => setState(() => _searchQuery = val),
                    ),
                  ),
                  SizedBox(
                    width: 220,
                    child: DropdownButtonFormField<String>(
                      isExpanded: true,
                      decoration: InputDecoration(
                        labelText: 'Fabricante',
                        border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
                        contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 14),
                      ),
                      value: fabricantesDisponibles.contains(_selectedFabricante) ? _selectedFabricante : 'Todos',
                      items: fabricantesDisponibles.map((f) {
                        return DropdownMenuItem<String>(
                          value: f,
                          child: Text(f, overflow: TextOverflow.ellipsis),
                        );
                      }).toList(),
                      onChanged: (val) {
                        setState(() => _selectedFabricante = val);
                      },
                    ),
                  ),
                  SizedBox(
                    width: 200,
                    child: DropdownButtonFormField<String>(
                      decoration: InputDecoration(
                        labelText: 'Tipo de Uso',
                        border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
                        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                      ),
                      value: _selectedTipoUso,
                      items: const [
                        DropdownMenuItem(value: 'Todos', child: Text('Todos los tipos')),
                        DropdownMenuItem(value: 'DURADERO', child: Text('DURADERO')),
                        DropdownMenuItem(value: 'CONSUMIBLE', child: Text('CONSUMIBLE')),
                      ],
                      onChanged: (val) => setState(() => _selectedTipoUso = val),
                    ),
                  ),
                  if (MediaQuery.of(context).size.width > 600)
                    ElevatedButton.icon(
                      icon: const Icon(Icons.add),
                      label: const Text('Registrar EPP'),
                      style: ElevatedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                      ),
                      onPressed: () => _mostrarFormulario(),
                    ),
                ],
              ),
            ),

            // Tarjetas Grid
            Expanded(
              child: listaFiltrada.isEmpty
                  ? const Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(Icons.inventory_2_outlined, size: 64, color: Colors.grey),
                          SizedBox(height: 16),
                          Text('No se encontraron EPPs.', style: TextStyle(fontSize: 18, color: Colors.grey)),
                        ],
                      ),
                    )
                  : Padding(
                      padding: const EdgeInsets.all(16.0),
                      child: LayoutBuilder(
                        builder: (context, constraints) {
                          int columns = 1;
                          if (constraints.maxWidth > 1200) {
                            columns = 4;
                          } else if (constraints.maxWidth > 900) {
                            columns = 3;
                          } else if (constraints.maxWidth > 600) {
                            columns = 2;
                          }

                          return GridView.builder(
                            gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                              crossAxisCount: columns,
                              crossAxisSpacing: 16,
                              mainAxisSpacing: 16,
                              childAspectRatio: 0.80,
                            ),
                            itemCount: listaFiltrada.length,
                            itemBuilder: (context, index) {
                              return _buildEppCard(listaFiltrada[index]);
                            },
                          );
                        },
                      ),
                    ),
            ),
          ],
        );
      },
    );
  }

  Widget _buildEppCard(CatalogoEpp epp) {
    final bool isActivo = epp.activo;

    return Card(
      elevation: 3,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: isActivo ? BorderSide.none : BorderSide(color: Colors.red.withOpacity(0.5), width: 2),
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            flex: 4,
            child: Stack(
              fit: StackFit.expand,
              children: [
                epp.fotoReferencia != null && epp.fotoReferencia!.isNotEmpty
                    ? Image.network(
                        epp.fotoReferencia!,
                        fit: BoxFit.cover,
                        errorBuilder: (context, error, stackTrace) => Container(
                          color: Colors.grey[200],
                          child: const Icon(Icons.broken_image, size: 50, color: Colors.grey),
                        ),
                      )
                    : Container(
                        color: Colors.blueGrey[50],
                        child: const Icon(Icons.security, size: 60, color: Colors.blueGrey),
                      ),

                Positioned(
                  top: 8,
                  right: 8,
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                    decoration: BoxDecoration(
                      color: isActivo ? Colors.green : Colors.red,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Text(
                      isActivo ? 'ACTIVO' : 'INACTIVO',
                      style: const TextStyle(color: Colors.white, fontSize: 10, fontWeight: FontWeight.bold),
                    ),
                  ),
                ),
              ],
            ),
          ),

          Expanded(
            flex: 5,
            child: Padding(
              padding: const EdgeInsets.all(12.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    epp.nombreEpp,
                    style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 8),

                  Wrap(
                    spacing: 4,
                    children: [
                      _buildBadge(epp.fabricante, Colors.blueGrey),
                      _buildBadge(epp.tipoUso, epp.tipoUso == 'DURADERO' ? Colors.teal : Colors.orange),
                    ],
                  ),
                  const SizedBox(height: 8),

                  Text(
                    epp.caracteristicas,
                    style: TextStyle(color: Colors.grey[600], fontSize: 13),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const Spacer(),

                  const Divider(),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.end,
                    children: [
                      TextButton.icon(
                        icon: const Icon(Icons.edit, size: 18),
                        label: const Text('Editar'),
                        onPressed: () => _mostrarFormulario(epp),
                      ),
                      IconButton(
                        icon: const Icon(Icons.delete_outline, color: Colors.red),
                        tooltip: 'Eliminar',
                        onPressed: () => _confirmarEliminacion(epp.eppId!, epp.nombreEpp),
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

  Widget _buildBadge(String text, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        border: Border.all(color: color.withOpacity(0.5)),
        borderRadius: BorderRadius.circular(4),
      ),
      child: Text(
        text,
        style: TextStyle(color: color, fontSize: 10, fontWeight: FontWeight.bold),
      ),
    );
  }
}