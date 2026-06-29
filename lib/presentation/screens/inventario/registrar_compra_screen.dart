// ============================================================
// registrar_compra_screen.dart  —  Sprint 6
// ============================================================

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:file_picker/file_picker.dart';
import '../../../data/models/catalogo_epp_model.dart';
import '../../../data/models/compra_model.dart';
import '../../providers/catalogo_provider.dart';
import '../../providers/compra_provider.dart';
import '../../widgets/custom_text_field.dart';
import 'widgets/selector_talla.dart';
import 'widgets/carrito_item.dart';
import 'widgets/seccion_card.dart';
import 'widgets/archivo_tile.dart';
import 'widgets/totales_bar.dart';

class RegistrarCompraScreen extends StatefulWidget {
  const RegistrarCompraScreen({super.key});

  @override
  State<RegistrarCompraScreen> createState() =>
      _RegistrarCompraScreenState();
}

class _RegistrarCompraScreenState extends State<RegistrarCompraScreen> {
  final _facturaKey = GlobalKey<FormState>();
  final _itemKey = GlobalKey<FormState>();

  final _provCtrl = TextEditingController();
  final _nroFactCtrl = TextEditingController();
  DateTime _fechaCompra = DateTime.now();
  PlatformFile? _facturaArchivo;
  PlatformFile? _cotizacionArchivo;

  CatalogoEpp? _eppSel;
  CatalogoTalla? _tallaSel;
  final _cantCtrl = TextEditingController();
  final _precCtrl = TextEditingController();
  Key _autocompleteKey = UniqueKey();

  final List<DetalleCompraRequestDTO> _carrito = [];

  List<CatalogoTalla> get _tallasDelEpp =>
      _eppSel?.tallasDisponibles ?? [];
  bool get _eppTieneTallas => _tallasDelEpp.isNotEmpty;

  CompraRequestDTO get _compraActual => CompraRequestDTO(
        nroFactura: _nroFactCtrl.text,
        fechaCompra: '',
        proveedor: _provCtrl.text,
        items: _carrito,
      );

  bool get _puedeRegistrar =>
      _facturaArchivo != null && _carrito.isNotEmpty;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<CatalogoProvider>().cargarCatalogo(filtro: FiltroRotacion.todos);
    });
  }

  @override
  void dispose() {
    _provCtrl.dispose();
    _nroFactCtrl.dispose();
    _cantCtrl.dispose();
    _precCtrl.dispose();
    super.dispose();
  }

  Future<void> _seleccionarFecha() async {
    final d = await showDatePicker(
      context: context,
      initialDate: _fechaCompra,
      firstDate: DateTime(2000),
      lastDate: DateTime.now(),
    );
    if (d != null) setState(() => _fechaCompra = d);
  }

  Future<void> _seleccionarArchivo({required bool esFactura}) async {
    final r = await FilePicker.pickFiles(
      type: FileType.custom,
      allowedExtensions: ['pdf', 'jpg', 'jpeg', 'png'],
      withData: true,
    );
    if (r == null) return;
    setState(() {
      if (esFactura) {
        _facturaArchivo = r.files.first;
      } else {
        _cotizacionArchivo = r.files.first;
      }
    });
  }

  void _onEppSeleccionado(CatalogoEpp epp) {
    setState(() {
      _eppSel = epp;
      _tallaSel = null;
    });
  }

  void _onEppTextChanged(String value) {
    if (_eppSel != null && value != _eppSel!.nombreEpp) {
      setState(() {
        _eppSel = null;
        _tallaSel = null;
      });
    }
  }

  void _agregarAlCarrito() {
    if (!_itemKey.currentState!.validate()) return;
    if (_eppSel == null) {
      _snack('Selecciona un EPP de la lista', error: true);
      return;
    }
    if (_eppTieneTallas && _tallaSel == null) {
      _snack('Selecciona una talla para este EPP', error: true);
      return;
    }

    final cant = int.tryParse(_cantCtrl.text.trim()) ?? 0;
    final precio =
        double.tryParse(_precCtrl.text.trim().replaceAll(',', '.')) ?? 0.0;

    if (cant <= 0) {
      _snack('La cantidad debe ser mayor a 0', error: true);
      return;
    }
    if (precio <= 0) {
      _snack('El precio debe ser mayor a 0', error: true);
      return;
    }

    final yaExiste = _carrito.any((i) =>
        i.eppId == _eppSel!.eppId && i.tallaId == _tallaSel?.tallaId);
    if (yaExiste) {
      final tallaMsg =
          _tallaSel != null ? ' (talla ${_tallaSel!.nombre})' : '';
      _snack('${_eppSel!.nombreEpp}$tallaMsg ya está en la lista',
          error: true);
      return;
    }

    setState(() {
      _carrito.add(DetalleCompraRequestDTO(
        eppId: _eppSel!.eppId!,
        nombreEppReferencia: _eppSel!.nombreEpp,
        tallaId: _tallaSel?.tallaId,
        tallaNombre: _tallaSel?.nombre,
        cantidad: cant,
        precioUnitario: precio,
      ));
      _eppSel = null;
      _tallaSel = null;
      _cantCtrl.clear();
      _precCtrl.clear();
      _autocompleteKey = UniqueKey();
    });
  }

  void _snack(String msg, {bool error = false}) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(
      content: Text(msg),
      backgroundColor: error ? Colors.red : Colors.green,
      behavior: SnackBarBehavior.floating,
    ));
  }

  Future<void> _registrar() async {
    if (!_facturaKey.currentState!.validate()) {
      _snack('Completa los datos de la factura', error: true);
      return;
    }
    if (_facturaArchivo == null) {
      _snack('La factura es obligatoria', error: true);
      return;
    }
    if (_carrito.isEmpty) {
      _snack('Agrega al menos un EPP a la compra', error: true);
      return;
    }

    final fechaFmt =
        '${_fechaCompra.year}-${_fechaCompra.month.toString().padLeft(2, '0')}-${_fechaCompra.day.toString().padLeft(2, '0')}';

    final compra = CompraRequestDTO(
      nroFactura: _nroFactCtrl.text.trim(),
      fechaCompra: fechaFmt,
      proveedor: _provCtrl.text.trim(),
      items: _carrito,
    );

    final provider = context.read<CompraProvider>();
    final ok = await provider.registrarCompraMasiva(
      compra,
      archivoBytes: _facturaArchivo!.bytes,
      archivoNombre: _facturaArchivo!.name,
      cotizacionBytes: _cotizacionArchivo?.bytes,
      cotizacionNombre: _cotizacionArchivo?.name,
    );

    if (ok && mounted) {
      _snack('Compra registrada exitosamente');
      Navigator.pop(context);
    } else if (mounted) {
      _snack(provider.errorMessage ?? 'Error al registrar', error: true);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[100],
      appBar: AppBar(
        title: const Text('Registrar Compra / Ingreso',
            style: TextStyle(fontWeight: FontWeight.bold)),
      ),
      body: Column(
        children: [
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // ── 1. Datos de la factura ────────────────────────
                  SeccionCard(
                    icon: Icons.receipt_long,
                    titulo: '1. Datos de la factura',
                    child: Form(
                      key: _facturaKey,
                      child: Column(
                        children: [
                          // Proveedor (fila completa)
                          TextFormField(
                            controller: _provCtrl,
                            decoration: const InputDecoration(
                              labelText: 'Proveedor (razón social) *',
                              border: OutlineInputBorder(),
                              prefixIcon: Icon(Icons.store_outlined),
                            ),
                            validator: (v) =>
                                (v == null || v.isEmpty) ? 'Requerido' : null,
                          ),
                          const SizedBox(height: 14),

                          // N° Factura + Fecha en la misma fila
                          Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Expanded(
                                flex: 3,
                                child: TextFormField(
                                  controller: _nroFactCtrl,
                                  decoration: const InputDecoration(
                                    labelText: 'N° Factura *',
                                    border: OutlineInputBorder(),
                                    prefixIcon:
                                        Icon(Icons.numbers_outlined),
                                  ),
                                  validator: (v) => (v == null || v.isEmpty)
                                      ? 'Requerido'
                                      : null,
                                ),
                              ),
                              const SizedBox(width: 14),
                              Expanded(
                                flex: 2,
                                child: InkWell(
                                  onTap: _seleccionarFecha,
                                  borderRadius: BorderRadius.circular(4),
                                  child: InputDecorator(
                                    decoration: const InputDecoration(
                                      labelText: 'Fecha de compra',
                                      border: OutlineInputBorder(),
                                      prefixIcon: Icon(
                                          Icons.calendar_today_outlined),
                                    ),
                                    child: Text(
                                      '${_fechaCompra.day.toString().padLeft(2, '0')}/'
                                      '${_fechaCompra.month.toString().padLeft(2, '0')}/'
                                      '${_fechaCompra.year}',
                                      style: const TextStyle(fontSize: 14),
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 14),

                          // Archivos: factura + cotización
                          Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Expanded(
                                child: ArchivoTile(
                                  label: 'Factura',
                                  requerido: true,
                                  archivo: _facturaArchivo,
                                  hint: 'PDF o imagen — obligatorio',
                                  onTap: () => _seleccionarArchivo(
                                      esFactura: true),
                                  onQuitar: () => setState(
                                      () => _facturaArchivo = null),
                                ),
                              ),
                              const SizedBox(width: 14),
                              Expanded(
                                child: ArchivoTile(
                                  label: 'Cotización',
                                  requerido: false,
                                  archivo: _cotizacionArchivo,
                                  hint: 'PDF o imagen — opcional',
                                  onTap: () => _seleccionarArchivo(
                                      esFactura: false),
                                  onQuitar: () => setState(
                                      () => _cotizacionArchivo = null),
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),

                  // ── 2. Agregar EPPs ───────────────────────────────
                  SeccionCard(
                    icon: Icons.add_box_outlined,
                    titulo: '2. Agregar EPPs a la compra',
                    child: Form(
                      key: _itemKey,
                      child: Consumer<CatalogoProvider>(
                        builder: (_, catProvider, __) {
                          if (catProvider.isLoading) {
                            return const LinearProgressIndicator();
                          }
                          final activos = catProvider.catalogoEpps
                              .where((e) => e.activo)
                              .toList();

                          return Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              // Búsqueda de EPP (fila completa)
                              Autocomplete<CatalogoEpp>(
                                key: _autocompleteKey,
                                displayStringForOption: (e) => e.nombreEpp,
                                optionsBuilder: (v) => v.text.isEmpty
                                    ? activos
                                    : activos.where((e) => e.nombreEpp
                                        .toLowerCase()
                                        .contains(v.text.toLowerCase())),
                                onSelected: _onEppSeleccionado,
                                fieldViewBuilder: (_, ctrl, focus, _onSubmit) =>
                                    TextFormField(
                                  controller: ctrl,
                                  focusNode: focus,
                                  decoration: InputDecoration(
                                    labelText:
                                        'Buscar y seleccionar EPP *',
                                    border: const OutlineInputBorder(),
                                    prefixIcon: const Icon(Icons.search),
                                    suffixIcon: _eppSel != null
                                        ? const Icon(Icons.check_circle,
                                            color: Colors.green)
                                        : null,
                                  ),
                                  onChanged: _onEppTextChanged,
                                  validator: (v) {
                                    if (v == null || v.isEmpty) {
                                      return 'Busca y selecciona un EPP';
                                    }
                                    if (_eppSel == null) {
                                      return 'Selecciona de la lista';
                                    }
                                    return null;
                                  },
                                ),
                              ),
                              const SizedBox(height: 14),

                              // Cantidad + Precio en fila
                              Row(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Expanded(
                                    child: CustomTextField(
                                      controller: _cantCtrl,
                                      label: 'Cantidad *',
                                      keyboardType: TextInputType.number,
                                      validator: (v) =>
                                          (v == null || v.isEmpty)
                                              ? 'Requerido'
                                              : null,
                                    ),
                                  ),
                                  const SizedBox(width: 14),
                                  Expanded(
                                    child: CustomTextField(
                                      controller: _precCtrl,
                                      label: 'Precio unit. (S/.) *',
                                      keyboardType: const TextInputType
                                          .numberWithOptions(decimal: true),
                                      validator: (v) =>
                                          (v == null || v.isEmpty)
                                              ? 'Requerido'
                                              : null,
                                    ),
                                  ),
                                ],
                              ),

                              // Selector de talla
                              AnimatedSize(
                                duration:
                                    const Duration(milliseconds: 220),
                                curve: Curves.easeInOut,
                                child: _eppTieneTallas
                                    ? Padding(
                                        padding:
                                            const EdgeInsets.only(top: 14),
                                        child: SelectorTalla(
                                          tallas: _tallasDelEpp,
                                          tallaSeleccionada: _tallaSel,
                                          onSeleccionar: (t) =>
                                              setState(() => _tallaSel = t),
                                        ),
                                      )
                                    : const SizedBox.shrink(),
                              ),

                              const SizedBox(height: 14),
                              ElevatedButton.icon(
                                onPressed: _agregarAlCarrito,
                                icon: const Icon(Icons.add_shopping_cart),
                                label: const Text('Añadir al carrito'),
                                style: ElevatedButton.styleFrom(
                                  padding: const EdgeInsets.symmetric(
                                      vertical: 14, horizontal: 20),
                                  backgroundColor: Colors.blueGrey[800],
                                  foregroundColor: Colors.white,
                                ),
                              ),
                            ],
                          );
                        },
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),

                  // ── 3. Carrito ────────────────────────────────────
                  if (_carrito.isNotEmpty) ...[
                    Padding(
                      padding: const EdgeInsets.only(left: 4, bottom: 8),
                      child: Text('Lista de ingreso:',
                          style: TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 15,
                              color: Colors.grey[700])),
                    ),
                    ..._carrito.asMap().entries.map((entry) {
                      final i = entry.key;
                      final item = entry.value;
                      return CarritoItem(
                        item: item,
                        onEliminar: () =>
                            setState(() => _carrito.removeAt(i)),
                      );
                    }),
                  ] else
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(28),
                      decoration: BoxDecoration(
                        border: Border.all(
                            color: Colors.grey.shade300, width: 1.5),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: const Column(children: [
                        Icon(Icons.shopping_cart_outlined,
                            size: 44, color: Colors.grey),
                        SizedBox(height: 8),
                        Text('Aún no hay EPPs en la lista',
                            style: TextStyle(color: Colors.grey)),
                      ]),
                    ),
                ],
              ),
            ),
          ),

          // ── Barra de totales ──────────────────────────────────
          TotalesBar(
            compra: _carrito.isNotEmpty ? _compraActual : null,
            puedeRegistrar: _puedeRegistrar,
            facturaSubida: _facturaArchivo != null,
            onRegistrar: _registrar,
          ),
        ],
      ),
    );
  }
}