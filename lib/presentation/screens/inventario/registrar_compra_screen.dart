// ============================================================
// registrar_compra_screen.dart  —  Sprint 4c
// CAMBIOS respecto a Sprint 4b:
//   • Selector de talla en sección "Agregar EPPs":
//     - Aparece solo cuando el EPP seleccionado tiene tallas
//     - Lista ÚNICAMENTE las tallas de ese EPP (tallasDisponibles)
//     - Una sola talla por ítem del carrito
//     - Al limpiar el EPP también limpia la talla seleccionada
//   • El carrito ahora PERMITE el mismo EPP con distintas tallas
//     (son entradas independientes en inventario_central)
//   • La tarjeta del carrito muestra la talla si existe
//   • DetalleCompraRequestDTO.tallaId se envía correctamente
// ============================================================

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:file_picker/file_picker.dart';
import '../../../data/models/catalogo_epp_model.dart';
import '../../../data/models/compra_model.dart';
import '../../providers/catalogo_provider.dart';
import '../../providers/compra_provider.dart';
import '../../widgets/custom_text_field.dart';

class RegistrarCompraScreen extends StatefulWidget {
  const RegistrarCompraScreen({super.key});

  @override
  State<RegistrarCompraScreen> createState() =>
      _RegistrarCompraScreenState();
}

class _RegistrarCompraScreenState
    extends State<RegistrarCompraScreen> {
  final _facturaKey = GlobalKey<FormState>();
  final _itemKey = GlobalKey<FormState>();

  // ── Datos de la factura ───────────────────────────────────────────────
  final _provCtrl = TextEditingController();
  final _nroFactCtrl = TextEditingController();
  DateTime _fechaCompra = DateTime.now();
  PlatformFile? _facturaArchivo;
  PlatformFile? _cotizacionArchivo;

  // ── Sección "Agregar EPP" ─────────────────────────────────────────────
  CatalogoEpp? _eppSel;           // EPP seleccionado del Autocomplete
  CatalogoTalla? _tallaSel;       // Talla seleccionada (solo si el EPP tiene tallas)
  final _cantCtrl = TextEditingController();
  final _precCtrl = TextEditingController();
  Key _autocompleteKey = UniqueKey(); // Fuerza recrear el Autocomplete al limpiar

  // ── Carrito ───────────────────────────────────────────────────────────
  final List<DetalleCompraRequestDTO> _carrito = [];

  // ── Getters de conveniencia ───────────────────────────────────────────

  /// Tallas disponibles del EPP actualmente seleccionado.
  /// Vacío → EPP sin tallas → no se muestra el selector.
  List<CatalogoTalla> get _tallasDelEpp =>
      _eppSel?.tallasDisponibles ?? [];

  bool get _eppTieneTallas => _tallasDelEpp.isNotEmpty;

  /// Para recalcular IGV en la barra inferior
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
      context.read<CatalogoProvider>().cargarCatalogo();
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

  // ── Acciones ──────────────────────────────────────────────────────────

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

  /// Llamado cuando el usuario selecciona un EPP del Autocomplete.
  /// Limpia la talla anterior porque las tallas son específicas del EPP.
  void _onEppSeleccionado(CatalogoEpp epp) {
    setState(() {
      _eppSel = epp;
      _tallaSel = null; // Limpiar talla al cambiar de EPP
    });
  }

  /// Llamado cuando el texto del Autocomplete cambia manualmente
  /// (el usuario borra el EPP → limpiamos todo).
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

    // Validaciones manuales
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

    // El mismo EPP con la misma talla no se repite en el carrito
    // (el backend lo sumaría, pero aquí lo prevenimos para evitar confusión)
    final yaExiste = _carrito.any((i) =>
        i.eppId == _eppSel!.eppId && i.tallaId == _tallaSel?.tallaId);
    if (yaExiste) {
      final tallaMsg = _tallaSel != null ? ' (talla ${_tallaSel!.nombre})' : '';
      _snack('${_eppSel!.nombreEpp}$tallaMsg ya está en la lista',
          error: true);
      return;
    }

    setState(() {
      _carrito.add(DetalleCompraRequestDTO(
        eppId: _eppSel!.eppId!,
        nombreEppReferencia: _eppSel!.nombreEpp,
        tallaId: _tallaSel?.tallaId,       // null si el EPP no tiene tallas
        tallaNombre: _tallaSel?.nombre,    // solo para mostrar en UI
        cantidad: cant,
        precioUnitario: precio,
      ));

      // Limpiar formulario de ítem
      _eppSel = null;
      _tallaSel = null;
      _cantCtrl.clear();
      _precCtrl.clear();
      _autocompleteKey = UniqueKey(); // Fuerza recrear el Autocomplete limpio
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

  // ── Build ──────────────────────────────────────────────────────────────

  @override
  Widget build(BuildContext context) {
    final isMobile = MediaQuery.of(context).size.width < 600;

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
                  _SeccionCard(
                    icon: Icons.receipt_long,
                    titulo: '1. Datos de la factura',
                    child: Form(
                      key: _facturaKey,
                      child: Column(
                        children: [
                          Wrap(
                            spacing: 14,
                            runSpacing: 14,
                            children: [
                              SizedBox(
                                width:
                                    isMobile ? double.infinity : 280,
                                child: CustomTextField(
                                  controller: _provCtrl,
                                  label: 'Proveedor (razón social) *',
                                  validator: (v) => (v == null ||
                                          v.isEmpty)
                                      ? 'Requerido'
                                      : null,
                                ),
                              ),
                              SizedBox(
                                width:
                                    isMobile ? double.infinity : 180,
                                child: CustomTextField(
                                  controller: _nroFactCtrl,
                                  label: 'N° Factura *',
                                  validator: (v) => (v == null ||
                                          v.isEmpty)
                                      ? 'Requerido'
                                      : null,
                                ),
                              ),
                              SizedBox(
                                width:
                                    isMobile ? double.infinity : 170,
                                child: InkWell(
                                  onTap: _seleccionarFecha,
                                  child: InputDecorator(
                                    decoration: const InputDecoration(
                                        labelText: 'Fecha de compra',
                                        border: OutlineInputBorder()),
                                    child: Row(
                                      mainAxisAlignment:
                                          MainAxisAlignment
                                              .spaceBetween,
                                      children: [
                                        Text(
                                            '${_fechaCompra.day.toString().padLeft(2, '0')}/'
                                            '${_fechaCompra.month.toString().padLeft(2, '0')}/'
                                            '${_fechaCompra.year}'),
                                        const Icon(
                                            Icons.calendar_today,
                                            size: 18,
                                            color: Colors.grey),
                                      ],
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 16),
                          Wrap(
                            spacing: 14,
                            runSpacing: 14,
                            children: [
                              _ArchivoTile(
                                label: 'Factura',
                                requerido: true,
                                archivo: _facturaArchivo,
                                hint: 'PDF o imagen — obligatorio',
                                onTap: () => _seleccionarArchivo(
                                    esFactura: true),
                                onQuitar: () => setState(
                                    () => _facturaArchivo = null),
                                maxWidth:
                                    isMobile ? double.infinity : 280,
                              ),
                              _ArchivoTile(
                                label: 'Cotización',
                                requerido: false,
                                archivo: _cotizacionArchivo,
                                hint: 'PDF o imagen — opcional',
                                onTap: () => _seleccionarArchivo(
                                    esFactura: false),
                                onQuitar: () => setState(
                                    () => _cotizacionArchivo = null),
                                maxWidth:
                                    isMobile ? double.infinity : 280,
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),

                  // ── 2. Agregar EPPs ───────────────────────────────
                  _SeccionCard(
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
                            crossAxisAlignment:
                                CrossAxisAlignment.start,
                            children: [
                              // Fila 1: buscador + cantidad + precio
                              Wrap(
                                spacing: 14,
                                runSpacing: 14,
                                crossAxisAlignment:
                                    WrapCrossAlignment.start,
                                children: [
                                  // Autocomplete de EPP
                                  SizedBox(
                                    width: isMobile
                                        ? double.infinity
                                        : 360,
                                    child: Autocomplete<CatalogoEpp>(
                                      key: _autocompleteKey,
                                      displayStringForOption: (e) =>
                                          e.nombreEpp,
                                      optionsBuilder: (v) =>
                                          v.text.isEmpty
                                              ? activos
                                              : activos.where((e) =>
                                                  e.nombreEpp
                                                      .toLowerCase()
                                                      .contains(v.text
                                                          .toLowerCase())),
                                      onSelected: _onEppSeleccionado,
                                      fieldViewBuilder: (_, ctrl, focus,
                                              _onSubmit) =>
                                          TextFormField(
                                        controller: ctrl,
                                        focusNode: focus,
                                        decoration: InputDecoration(
                                          labelText:
                                              'Buscar y seleccionar EPP *',
                                          border:
                                              const OutlineInputBorder(),
                                          prefixIcon:
                                              const Icon(Icons.search),
                                          suffixIcon: _eppSel != null
                                              ? const Icon(
                                                  Icons.check_circle,
                                                  color: Colors.green)
                                              : null,
                                        ),
                                        onChanged: _onEppTextChanged,
                                        validator: (v) {
                                          if (v == null || v.isEmpty) {
                                            return 'Busca y selecciona un EPP';
                                          }
                                          if (_eppSel == null) {
                                            return 'Selecciona de la lista desplegable';
                                          }
                                          return null;
                                        },
                                      ),
                                    ),
                                  ),

                                  SizedBox(
                                    width: isMobile
                                        ? double.infinity
                                        : 110,
                                    child: CustomTextField(
                                      controller: _cantCtrl,
                                      label: 'Cantidad *',
                                      keyboardType:
                                          TextInputType.number,
                                      validator: (v) =>
                                          (v == null || v.isEmpty)
                                              ? '*'
                                              : null,
                                    ),
                                  ),

                                  SizedBox(
                                    width: isMobile
                                        ? double.infinity
                                        : 140,
                                    child: CustomTextField(
                                      controller: _precCtrl,
                                      label: 'Precio unit. (S/.) *',
                                      keyboardType:
                                          const TextInputType
                                              .numberWithOptions(
                                                  decimal: true),
                                      validator: (v) =>
                                          (v == null || v.isEmpty)
                                              ? '*'
                                              : null,
                                    ),
                                  ),
                                ],
                              ),

                              // ── Selector de talla (solo si el EPP tiene tallas) ──
                              AnimatedSize(
                                duration:
                                    const Duration(milliseconds: 220),
                                curve: Curves.easeInOut,
                                child: _eppTieneTallas
                                    ? Padding(
                                        padding: const EdgeInsets.only(
                                            top: 14),
                                        child: _SelectorTalla(
                                          tallas: _tallasDelEpp,
                                          tallaSeleccionada: _tallaSel,
                                          onSeleccionar: (t) =>
                                              setState(
                                                  () => _tallaSel = t),
                                        ),
                                      )
                                    : const SizedBox.shrink(),
                              ),

                              const SizedBox(height: 14),

                              // Botón añadir
                              ElevatedButton.icon(
                                onPressed: _agregarAlCarrito,
                                icon: const Icon(
                                    Icons.add_shopping_cart),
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
                    const Padding(
                      padding: EdgeInsets.only(left: 4, bottom: 8),
                      child: Text('Lista de ingreso:',
                          style: TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 15,
                              color: Colors.grey)),
                    ),
                    ..._carrito.asMap().entries.map((entry) {
                      final i = entry.key;
                      final item = entry.value;
                      return _CarritoItem(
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
                      child: const Column(
                        children: [
                          Icon(Icons.shopping_cart_outlined,
                              size: 44, color: Colors.grey),
                          SizedBox(height: 8),
                          Text('Aún no hay EPPs en la lista',
                              style: TextStyle(color: Colors.grey)),
                        ],
                      ),
                    ),
                ],
              ),
            ),
          ),

          // ── Barra inferior con totales ────────────────────────────────
          _TotalesBar(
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

// ── Selector de talla del EPP ─────────────────────────────────────────────
//
// Aparece debajo de los campos de cantidad y precio, solo cuando el EPP
// seleccionado tiene tallasDisponibles no vacías.
// Muestra chips seleccionables; solo uno puede estar activo a la vez.

class _SelectorTalla extends StatelessWidget {
  final List<CatalogoTalla> tallas;
  final CatalogoTalla? tallaSeleccionada;
  final ValueChanged<CatalogoTalla?> onSeleccionar;

  const _SelectorTalla({
    required this.tallas,
    required this.tallaSeleccionada,
    required this.onSeleccionar,
  });

  @override
  Widget build(BuildContext context) {
    // Ordenar por ordenVisualizacion si existe
    final ordenadas = [...tallas]
      ..sort((a, b) =>
          (a.ordenVisualizacion ?? 99).compareTo(b.ordenVisualizacion ?? 99));

    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.indigo.withOpacity(0.04),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(
          color: tallaSeleccionada == null
              ? Colors.red.withOpacity(0.4)
              : Colors.indigo.withOpacity(0.3),
          width: 1.5,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.straighten_outlined,
                  size: 16, color: Colors.indigo),
              const SizedBox(width: 6),
              const Text(
                'Talla *',
                style: TextStyle(
                    fontWeight: FontWeight.w600,
                    fontSize: 13,
                    color: Colors.indigo),
              ),
              const SizedBox(width: 6),
              if (tallaSeleccionada == null)
                const Text(
                  '(obligatorio para este EPP)',
                  style: TextStyle(fontSize: 11, color: Colors.red),
                )
              else
                Text(
                  '— ${tallaSeleccionada!.nombre} seleccionada ✓',
                  style: const TextStyle(
                      fontSize: 11,
                      color: Colors.green,
                      fontWeight: FontWeight.w500),
                ),
            ],
          ),
          const SizedBox(height: 10),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: ordenadas.map((talla) {
              final seleccionada =
                  tallaSeleccionada?.tallaId == talla.tallaId;
              return GestureDetector(
                onTap: () => onSeleccionar(
                    seleccionada ? null : talla), // toggle
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 180),
                  padding: const EdgeInsets.symmetric(
                      horizontal: 14, vertical: 8),
                  decoration: BoxDecoration(
                    color: seleccionada
                        ? Colors.indigo
                        : Colors.white,
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(
                      color: seleccionada
                          ? Colors.indigo
                          : Colors.grey.shade300,
                      width: seleccionada ? 2 : 1,
                    ),
                    boxShadow: seleccionada
                        ? [
                            BoxShadow(
                                color: Colors.indigo.withOpacity(0.3),
                                blurRadius: 6,
                                offset: const Offset(0, 2))
                          ]
                        : [],
                  ),
                  child: Text(
                    talla.nombre,
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 13,
                      color: seleccionada
                          ? Colors.white
                          : Colors.black87,
                    ),
                  ),
                ),
              );
            }).toList(),
          ),
        ],
      ),
    );
  }
}

// ── Tarjeta de ítem en el carrito ─────────────────────────────────────────

class _CarritoItem extends StatelessWidget {
  final DetalleCompraRequestDTO item;
  final VoidCallback onEliminar;

  const _CarritoItem(
      {required this.item, required this.onEliminar});

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(10),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(
            horizontal: 16, vertical: 12),
        child: Row(
          children: [
            // Avatar con cantidad
            Container(
              width: 44,
              height: 44,
              decoration: BoxDecoration(
                color: Colors.blue[50],
                borderRadius: BorderRadius.circular(8),
              ),
              child: Center(
                child: Text(
                  '${item.cantidad}',
                  style: TextStyle(
                      color: Colors.blue[800],
                      fontWeight: FontWeight.bold,
                      fontSize: 16),
                ),
              ),
            ),
            const SizedBox(width: 14),

            // Info del ítem
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    item.nombreEppReferencia,
                    style: const TextStyle(
                        fontWeight: FontWeight.bold, fontSize: 14),
                  ),
                  const SizedBox(height: 4),
                  Wrap(
                    spacing: 10,
                    runSpacing: 4,
                    children: [
                      // ── Badge de talla (si existe) ──────────────
                      if (item.tallaNombre != null)
                        Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 8, vertical: 2),
                          decoration: BoxDecoration(
                            color: Colors.indigo.withOpacity(0.08),
                            borderRadius: BorderRadius.circular(6),
                            border: Border.all(
                                color:
                                    Colors.indigo.withOpacity(0.35)),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              const Icon(Icons.straighten_outlined,
                                  size: 11, color: Colors.indigo),
                              const SizedBox(width: 3),
                              Text(
                                'Talla ${item.tallaNombre}',
                                style: const TextStyle(
                                    fontSize: 11,
                                    color: Colors.indigo,
                                    fontWeight: FontWeight.bold),
                              ),
                            ],
                          ),
                        ),
                      Text(
                        'S/. ${item.precioUnitario.toStringAsFixed(2)} c/u',
                        style: TextStyle(
                            color: Colors.grey[600], fontSize: 12),
                      ),
                      Text(
                        'Subtotal: S/. ${item.subtotalItem.toStringAsFixed(2)}',
                        style: const TextStyle(
                            fontWeight: FontWeight.w600,
                            fontSize: 12),
                      ),
                    ],
                  ),
                ],
              ),
            ),

            // Botón eliminar
            IconButton(
              icon: const Icon(Icons.delete_outline, color: Colors.red),
              onPressed: onEliminar,
              tooltip: 'Quitar',
            ),
          ],
        ),
      ),
    );
  }
}

// ── Sección card con título ───────────────────────────────────────────────

class _SeccionCard extends StatelessWidget {
  final IconData icon;
  final String titulo;
  final Widget child;

  const _SeccionCard(
      {required this.icon,
      required this.titulo,
      required this.child});

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(icon, color: Colors.blue[800], size: 20),
                const SizedBox(width: 8),
                Text(titulo,
                    style: const TextStyle(
                        fontWeight: FontWeight.bold, fontSize: 15)),
              ],
            ),
            const SizedBox(height: 16),
            child,
          ],
        ),
      ),
    );
  }
}

// ── Tile de archivo ───────────────────────────────────────────────────────

class _ArchivoTile extends StatelessWidget {
  final String label;
  final bool requerido;
  final PlatformFile? archivo;
  final String hint;
  final VoidCallback onTap;
  final VoidCallback onQuitar;
  final double maxWidth;

  const _ArchivoTile({
    required this.label,
    required this.requerido,
    required this.archivo,
    required this.hint,
    required this.onTap,
    required this.onQuitar,
    required this.maxWidth,
  });

  @override
  Widget build(BuildContext context) {
    final subido = archivo != null;
    final borderColor = requerido && !subido
        ? Colors.red.shade300
        : subido
            ? Colors.green.shade400
            : Colors.grey.shade300;
    final bgColor = subido
        ? Colors.green.withOpacity(0.05)
        : requerido
            ? Colors.red.withOpacity(0.03)
            : Colors.grey[50]!;

    return SizedBox(
      width: maxWidth,
      child: InkWell(
        onTap: subido ? null : onTap,
        borderRadius: BorderRadius.circular(8),
        child: Container(
          padding:
              const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
          decoration: BoxDecoration(
            color: bgColor,
            border: Border.all(color: borderColor, width: 1.5),
            borderRadius: BorderRadius.circular(8),
          ),
          child: Row(
            children: [
              Icon(
                subido ? Icons.check_circle : Icons.upload_file,
                color: subido
                    ? Colors.green
                    : (requerido ? Colors.red : Colors.grey),
                size: 22,
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(children: [
                      Text(label,
                          style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                              color: subido
                                  ? Colors.green[700]
                                  : Colors.black87)),
                      if (requerido) ...[
                        const SizedBox(width: 3),
                        const Text('*',
                            style: TextStyle(
                                color: Colors.red,
                                fontWeight: FontWeight.bold)),
                      ],
                    ]),
                    Text(
                      subido ? archivo!.name : hint,
                      style: TextStyle(
                          fontSize: 11,
                          color: subido
                              ? Colors.green[600]
                              : Colors.grey[500]),
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ),
              if (subido)
                IconButton(
                  icon: const Icon(Icons.close, size: 16),
                  onPressed: onQuitar,
                  padding: EdgeInsets.zero,
                  constraints: const BoxConstraints(),
                  color: Colors.grey,
                )
              else
                TextButton(
                  onPressed: onTap,
                  style: TextButton.styleFrom(
                      padding:
                          const EdgeInsets.symmetric(horizontal: 8),
                      minimumSize: Size.zero,
                      tapTargetSize: MaterialTapTargetSize.shrinkWrap),
                  child: const Text('Subir',
                      style: TextStyle(fontSize: 12)),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

// ── Barra de totales con IGV ──────────────────────────────────────────────

class _TotalesBar extends StatelessWidget {
  final CompraRequestDTO? compra;
  final bool puedeRegistrar;
  final bool facturaSubida;
  final VoidCallback onRegistrar;

  const _TotalesBar({
    required this.compra,
    required this.puedeRegistrar,
    required this.facturaSubida,
    required this.onRegistrar,
  });

  @override
  Widget build(BuildContext context) {
    final total = compra?.montoTotal ?? 0.0;
    final subtotal = compra?.subtotal ?? 0.0;
    final igv = compra?.igv ?? 0.0;

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: const BoxDecoration(
        color: Colors.white,
        boxShadow: [
          BoxShadow(
              color: Colors.black12,
              blurRadius: 8,
              offset: Offset(0, -4))
        ],
      ),
      child: Row(
        children: [
          Expanded(
            child: Wrap(
              spacing: 20,
              runSpacing: 4,
              children: [
                _Monto('Subtotal (sin IGV)',
                    'S/. ${subtotal.toStringAsFixed(2)}',
                    color: Colors.grey[700]!),
                _Monto('IGV (18%)',
                    'S/. ${igv.toStringAsFixed(2)}',
                    color: Colors.orange[700]!),
                _Monto('Total',
                    'S/. ${total.toStringAsFixed(2)}',
                    color: Colors.blue[800]!,
                    bold: true,
                    large: true),
              ],
            ),
          ),
          const SizedBox(width: 16),
          Consumer<CompraProvider>(
            builder: (_, p, __) => Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              mainAxisSize: MainAxisSize.min,
              children: [
                if (!puedeRegistrar && !p.isLoading)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 4),
                    child: Text(
                      !facturaSubida
                          ? 'Adjunta la factura primero'
                          : 'Agrega al menos un EPP',
                      style: const TextStyle(
                          color: Colors.red, fontSize: 11),
                    ),
                  ),
                SizedBox(
                  width: 200,
                  height: 46,
                  child: ElevatedButton(
                    onPressed: (p.isLoading || !puedeRegistrar)
                        ? null
                        : onRegistrar,
                    style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.blue),
                    child: Text(
                      p.isLoading
                          ? 'Procesando…'
                          : 'Finalizar e Ingresar',
                      style: const TextStyle(color: Colors.white),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _Monto extends StatelessWidget {
  final String label;
  final String value;
  final Color color;
  final bool bold;
  final bool large;

  const _Monto(this.label, this.value,
      {required this.color, this.bold = false, this.large = false});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(label,
            style: TextStyle(color: Colors.grey[500], fontSize: 11)),
        Text(value,
            style: TextStyle(
                color: color,
                fontSize: large ? 20 : 14,
                fontWeight:
                    bold ? FontWeight.bold : FontWeight.normal)),
      ],
    );
  }
}