import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/norma_provider.dart';
import '../../providers/auth_provider.dart';
import '../../../core/constants/app_colors.dart';
import '../../widgets/app_sidebar.dart';
import '../../widgets/pagination_bar.dart';
import '../../../../data/models/norma_model.dart';

class MantenimientoNormasScreen extends StatefulWidget {
  const MantenimientoNormasScreen({super.key});

  @override
  State<MantenimientoNormasScreen> createState() =>
      _MantenimientoNormasScreenState();
}

class _MantenimientoNormasScreenState extends State<MantenimientoNormasScreen> {
  final _scaffoldKey = GlobalKey<ScaffoldState>();
  bool _isSidebarOpen = true;
  String _searchQuery = '';

  // IDs de normas cuyo cambio de estado está en curso (para mostrar spinner).
  final Set<int> _procesando = {};

  int _paginaActual = 0;
  int _tamanioPagina = 10;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<NormaProvider>().cargarTodasNormas();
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
        title: const Text('Mantenimiento: Normas',
            style: TextStyle(fontWeight: FontWeight.bold)),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: () => context.read<NormaProvider>().cargarTodasNormas(),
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
          'Gestión de Normas',
          style: TextStyle(
              fontSize: isMobile ? 20 : 24, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 4),
        Consumer<NormaProvider>(
          builder: (_, prov, __) => Text(
            '${prov.normas.length} normas registradas',
            style: TextStyle(color: Colors.grey[600], fontSize: 13),
          ),
        ),
      ],
    );

    final buscador = TextField(
      decoration: InputDecoration(
        hintText: 'Buscar norma...',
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
          builder: (_) => const RegistrarNormaDialog(),
        );
      },
      icon: const Icon(Icons.add),
      label: Text(isMobile ? 'Nueva' : 'Nueva Norma'),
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
                (n.organismo?.toLowerCase().contains(q) ?? false) ||
                (n.categoria?.toLowerCase().contains(q) ?? false);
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
              'No se encontraron normas.',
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
                      DataColumn(label: Text('Código')),
                      DataColumn(label: Text('Nombre Corto')),
                      DataColumn(label: Text('Organismo')),
                      DataColumn(label: Text('Categoría')),
                      DataColumn(label: Text('Estado')),
                      DataColumn(label: Text('Acciones')),
                    ],
                    rows: paginatedList.map((norma) {
                      return DataRow(
                        cells: [
                          DataCell(Text(norma.codigo,
                              style: const TextStyle(fontWeight: FontWeight.w500))),
                          DataCell(Text(norma.nombreCorto)),
                          DataCell(Text(norma.organismo ?? '-')),
                          DataCell(Text(norma.categoria ?? '-')),
                          DataCell(_buildEstadoToggle(norma)),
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
                                          RegistrarNormaDialog(normaToEdit: norma),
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

// ── Dialog de Registro ──────────────────────────────────────────

class RegistrarNormaDialog extends StatefulWidget {
  final NormaModel? normaToEdit;

  const RegistrarNormaDialog({super.key, this.normaToEdit});

  @override
  State<RegistrarNormaDialog> createState() => _RegistrarNormaDialogState();
}

class _RegistrarNormaDialogState extends State<RegistrarNormaDialog> {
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
        descripcion: _descripcionCtrl.text.trim().isEmpty ? null : _descripcionCtrl.text.trim(),
        organismo: _organismo,
        categoria: _categoria,
      );
    } else {
      ok = await provider.crearNorma(
        codigo: _codigoCtrl.text.trim(),
        nombreCorto: _nombreCtrl.text.trim(),
        descripcion: _descripcionCtrl.text.trim().isEmpty ? null : _descripcionCtrl.text.trim(),
        organismo: _organismo,
        categoria: _categoria,
      );
    }

    if (!mounted) return;
    setState(() => _isSaving = false);

    if (ok) {
      Navigator.pop(context, true);
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
        content: Text('Norma guardada correctamente'),
        backgroundColor: Colors.green,
      ));
    } else {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
        content: Text(provider.errorMessage ?? 'Error al guardar la norma'),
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
                _esEdicion ? 'Editar Norma' : 'Nueva Norma',
                style:
                    const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _codigoCtrl,
                decoration: const InputDecoration(
                    labelText: 'Código *', border: OutlineInputBorder()),
                validator: (v) =>
                    v == null || v.isEmpty ? 'Campo requerido' : null,
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _nombreCtrl,
                decoration: const InputDecoration(
                    labelText: 'Nombre Corto *', border: OutlineInputBorder()),
                validator: (v) =>
                    v == null || v.isEmpty ? 'Campo requerido' : null,
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _descripcionCtrl,
                decoration: const InputDecoration(
                    labelText: 'Descripción', border: OutlineInputBorder()),
                maxLines: 2,
              ),
              const SizedBox(height: 16),
              DropdownButtonFormField<String>(
                value: _organismo,
                isExpanded: true,
                decoration: const InputDecoration(
                    labelText: 'Organismo *', border: OutlineInputBorder()),
                items: _organismos
                    .map((o) => DropdownMenuItem(value: o, child: Text(o)))
                    .toList(),
                onChanged: (v) => setState(() => _organismo = v),
                validator: (v) => v == null ? 'Seleccione un organismo' : null,
              ),
              const SizedBox(height: 16),
              DropdownButtonFormField<String>(
                value: _categoria,
                isExpanded: true,
                decoration: const InputDecoration(
                    labelText: 'Categoría *', border: OutlineInputBorder()),
                items: _categorias
                    .map((c) => DropdownMenuItem(value: c, child: Text(c)))
                    .toList(),
                onChanged: (v) => setState(() => _categoria = v),
                validator: (v) => v == null ? 'Seleccione una categoría' : null,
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
