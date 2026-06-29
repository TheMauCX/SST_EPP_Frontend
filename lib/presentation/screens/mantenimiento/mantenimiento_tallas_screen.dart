import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/talla_provider.dart';
import '../../providers/auth_provider.dart';
import '../../../core/constants/app_colors.dart';
import '../../widgets/app_sidebar.dart';
import '../../widgets/pagination_bar.dart';
import '../../../../data/models/talla_model.dart';

class MantenimientoTallasScreen extends StatefulWidget {
  const MantenimientoTallasScreen({super.key});

  @override
  State<MantenimientoTallasScreen> createState() =>
      _MantenimientoTallasScreenState();
}

class _MantenimientoTallasScreenState extends State<MantenimientoTallasScreen> {
  final _scaffoldKey = GlobalKey<ScaffoldState>();
  bool _isSidebarOpen = true;
  String _searchQuery = '';
  
  int _paginaActual = 0;
  int _tamanioPagina = 10;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<TallaProvider>().cargarTallas();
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
        title: const Text('Mantenimiento: Tallas',
            style: TextStyle(fontWeight: FontWeight.bold)),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: () => context.read<TallaProvider>().recargar(),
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
    return Container(
      padding: const EdgeInsets.all(24.0),
      color: Colors.white,
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Gestión de Tallas',
                  style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 4),
                Consumer<TallaProvider>(
                  builder: (_, prov, __) => Text(
                    '${prov.tallas.length} tallas registradas',
                    style: TextStyle(color: Colors.grey[600]),
                  ),
                ),
              ],
            ),
          ),
          SizedBox(
            width: 250,
            child: TextField(
              decoration: InputDecoration(
                hintText: 'Buscar talla...',
                prefixIcon: const Icon(Icons.search),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
                contentPadding:
                    const EdgeInsets.symmetric(vertical: 0, horizontal: 16),
              ),
              onChanged: (val) => setState(() => _searchQuery = val),
            ),
          ),
          const SizedBox(width: 16),
          FilledButton.icon(
            onPressed: () {
              showDialog(
                context: context,
                barrierDismissible: false,
                builder: (_) => const RegistrarTallaDialog(),
              );
            },
            icon: const Icon(Icons.add),
            label: const Text('Nueva Talla'),
            style: FilledButton.styleFrom(
              backgroundColor: AppColors.primary,
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
            ),
          ),
        ],
      ),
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
          filtered = filtered.where((t) {
            return t.nombre.toLowerCase().contains(q);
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
              'No se encontraron tallas.',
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
          child: SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: ConstrainedBox(
              constraints: BoxConstraints(
                  minWidth: MediaQuery.of(context).size.width -
                      (_isSidebarOpen ? 308 : 48)),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  DataTable(
                    headingTextStyle: const TextStyle(
                      fontWeight: FontWeight.bold,
                      color: Colors.black87,
                    ),
                    dataRowMinHeight: 56,
                    dataRowMaxHeight: 56,
                    columns: const [
                      DataColumn(label: Text('Nombre de Talla')),
                      DataColumn(label: Text('Orden Visualización')),
                      DataColumn(label: Text('Acciones')),
                    ],
                    rows: paginatedList.map((talla) {
                      return DataRow(
                        cells: [
                          DataCell(Text(talla.nombre,
                              style: const TextStyle(fontWeight: FontWeight.w500))),
                          DataCell(Text('${talla.ordenVisualizacion ?? '-'}')),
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
                                      builder: (_) =>
                                          RegistrarTallaDialog(tallaToEdit: talla),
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
            ),
          ),
        );
      },
    );
  }
}

// ── Dialog de Registro ──────────────────────────────────────────

class RegistrarTallaDialog extends StatefulWidget {
  final TallaModel? tallaToEdit;

  const RegistrarTallaDialog({super.key, this.tallaToEdit});

  @override
  State<RegistrarTallaDialog> createState() => _RegistrarTallaDialogState();
}

class _RegistrarTallaDialogState extends State<RegistrarTallaDialog> {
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
    } catch (e) {
      ok = false;
    }

    if (!mounted) return;
    setState(() => _isSaving = false);

    if (ok) {
      Navigator.pop(context, true);
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
        content: Text('Talla guardada correctamente'),
        backgroundColor: Colors.green,
      ));
    } else {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
        content: Text('Error al guardar la talla (¿Método no implementado en API?)'),
        backgroundColor: Colors.red,
      ));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Container(
        width: 400,
        padding: const EdgeInsets.all(24),
        child: Form(
          key: _formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                _esEdicion ? 'Editar Talla' : 'Nueva Talla',
                style:
                    const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _nombreCtrl,
                decoration: const InputDecoration(
                    labelText: 'Nombre *', border: OutlineInputBorder()),
                validator: (v) =>
                    v == null || v.isEmpty ? 'Campo requerido' : null,
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _ordenCtrl,
                decoration: const InputDecoration(
                    labelText: 'Orden de Visualización',
                    border: OutlineInputBorder()),
                keyboardType: TextInputType.number,
              ),
              const SizedBox(height: 24),
              Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  TextButton(
                    onPressed: () => Navigator.pop(context),
                    child: const Text('Cancelar'),
                  ),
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
