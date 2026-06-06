// ============================================================
// registrar_compra_screen.dart  —  Sprint 4b
// CAMBIOS:
//  - 2 archivos: facturaArchivo (requerido) + cotizacionArchivo (opcional)
//  - Solo PDF e imagen (pdf, jpg, jpeg, png)
//  - Estado visual claro por archivo (verde=subido, rojo=requerido)
//  - Autocomplete se resetea tras agregar un EPP al carrito
// ============================================================

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:file_picker/file_picker.dart';
import '../../../data/models/catalogo_epp_model.dart';
import '../../../data/models/compra_model.dart';
import '../../providers/catalogo_provider.dart';
import '../../providers/compra_provider.dart';
import '../../widgets/custom_button.dart';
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

  final _provCtrl = TextEditingController();
  final _nroFactCtrl = TextEditingController();
  DateTime _fechaCompra = DateTime.now();

  PlatformFile? _facturaArchivo;
  PlatformFile? _cotizacionArchivo;

  // Para el autocomplete
  CatalogoEpp? _eppSel;
  final _cantCtrl = TextEditingController();
  final _precCtrl = TextEditingController();
  // Key que se resetea para limpiar el Autocomplete
  Key _autocompleteKey = UniqueKey();

  final List<DetalleCompraRequestDTO> _carrito = [];

  CompraRequestDTO get _compraActual => CompraRequestDTO(
    nroFactura: _nroFactCtrl.text,
    fechaCompra: '',
    proveedor: _provCtrl.text,
    items: _carrito,
  );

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
      if (esFactura) _facturaArchivo = r.files.first;
      else _cotizacionArchivo = r.files.first;
    });
  }

  void _agregarAlCarrito() {
    if (!_itemKey.currentState!.validate()) return;
    if (_eppSel == null) {
      _snack('Selecciona un EPP de la lista', error: true);
      return;
    }
    final cant = int.tryParse(_cantCtrl.text) ?? 0;
    final precio = double.tryParse(_precCtrl.text) ?? 0.0;
    if (cant <= 0 || precio <= 0) {
      _snack('Cantidad y precio deben ser > 0', error: true);
      return;
    }
    if (_carrito.any((i) => i.eppId == _eppSel!.eppId)) {
      _snack('Este EPP ya está en la lista', error: true);
      return;
    }

    setState(() {
      _carrito.add(DetalleCompraRequestDTO(
        eppId: _eppSel!.eppId!,
        nombreEppReferencia: _eppSel!.nombreEpp,
        cantidad: cant,
        precioUnitario: precio,
      ));
      // CORRECCIÓN: resetear autocomplete y campos
      _eppSel = null;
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
      _snack('Agrega al menos un EPP', error: true);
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
      // cotización se envía si existe (campo adicional en el repo)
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

  bool get _puedeRegistrar =>
      _facturaArchivo != null && _carrito.isNotEmpty;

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
                  // ── Sección 1: Datos de factura ────────────
                  _SeccionCard(
                    icon: Icons.receipt_long,
                    titulo: '1. Datos de la factura',
                    child: Form(
                      key: _facturaKey,
                      child: Column(
                        children: [
                          Wrap(
                            spacing: 14, runSpacing: 14,
                            children: [
                              SizedBox(
                                width: isMobile ? double.infinity : 280,
                                child: CustomTextField(
                                  controller: _provCtrl,
                                  label: 'Proveedor (razón social) *',
                                  validator: (v) =>
                                      (v == null || v.isEmpty) ? 'Requerido' : null,
                                ),
                              ),
                              SizedBox(
                                width: isMobile ? double.infinity : 180,
                                child: CustomTextField(
                                  controller: _nroFactCtrl,
                                  label: 'N° Factura *',
                                  validator: (v) =>
                                      (v == null || v.isEmpty) ? 'Requerido' : null,
                                ),
                              ),
                              SizedBox(
                                width: isMobile ? double.infinity : 170,
                                child: InkWell(
                                  onTap: _seleccionarFecha,
                                  child: InputDecorator(
                                    decoration: const InputDecoration(
                                        labelText: 'Fecha de Compra',
                                        border: OutlineInputBorder()),
                                    child: Row(
                                      mainAxisAlignment:
                                          MainAxisAlignment.spaceBetween,
                                      children: [
                                        Text(
                                            '${_fechaCompra.day.toString().padLeft(2, '0')}/'
                                            '${_fechaCompra.month.toString().padLeft(2, '0')}/'
                                            '${_fechaCompra.year}'),
                                        const Icon(Icons.calendar_today,
                                            size: 18, color: Colors.grey),
                                      ],
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 16),

                          // ── Archivos ─────────────────────────
                          Wrap(
                            spacing: 14, runSpacing: 14,
                            children: [
                              _ArchivoTile(
                                label: 'Factura',
                                requerido: true,
                                archivo: _facturaArchivo,
                                hint: 'PDF o imagen — obligatorio',
                                onTap: () => _seleccionarArchivo(esFactura: true),
                                onQuitar: () => setState(() => _facturaArchivo = null),
                                maxWidth: isMobile ? double.infinity : 280,
                              ),
                              _ArchivoTile(
                                label: 'Cotización',
                                requerido: false,
                                archivo: _cotizacionArchivo,
                                hint: 'PDF o imagen — opcional',
                                onTap: () => _seleccionarArchivo(esFactura: false),
                                onQuitar: () => setState(() => _cotizacionArchivo = null),
                                maxWidth: isMobile ? double.infinity : 280,
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),

                  // ── Sección 2: Agregar EPP ─────────────────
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
                              .where((e) => e.activo).toList();

                          return Wrap(
                            spacing: 14, runSpacing: 14,
                            crossAxisAlignment: WrapCrossAlignment.start,
                            children: [
                              SizedBox(
                                width: isMobile ? double.infinity : 360,
                                // Key única fuerza recreación limpia
                                child: Autocomplete<CatalogoEpp>(
                                  key: _autocompleteKey,
                                  displayStringForOption: (e) => e.nombreEpp,
                                  optionsBuilder: (v) =>
                                      v.text.isEmpty
                                          ? activos
                                          : activos.where((e) => e.nombreEpp
                                              .toLowerCase()
                                              .contains(v.text.toLowerCase())),
                                  onSelected: (e) =>
                                      setState(() => _eppSel = e),
                                  fieldViewBuilder: (_, ctrl, focus, _onSubmit) =>
                                      TextFormField(
                                    controller: ctrl,
                                    focusNode: focus,
                                    decoration: InputDecoration(
                                      labelText: 'Buscar y seleccionar EPP *',
                                      border: const OutlineInputBorder(),
                                      prefixIcon: const Icon(Icons.search),
                                      suffixIcon: _eppSel != null
                                          ? const Icon(Icons.check_circle,
                                              color: Colors.green)
                                          : null,
                                    ),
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
                              ),
                              SizedBox(
                                width: isMobile ? double.infinity : 110,
                                child: CustomTextField(
                                  controller: _cantCtrl,
                                  label: 'Cantidad *',
                                  keyboardType: TextInputType.number,
                                  validator: (v) =>
                                      (v == null || v.isEmpty) ? '*' : null,
                                ),
                              ),
                              SizedBox(
                                width: isMobile ? double.infinity : 140,
                                child: CustomTextField(
                                  controller: _precCtrl,
                                  label: 'Precio unit. (S/.) *',
                                  keyboardType: const TextInputType.numberWithOptions(
                                      decimal: true),
                                  validator: (v) =>
                                      (v == null || v.isEmpty) ? '*' : null,
                                ),
                              ),
                              ElevatedButton.icon(
                                onPressed: _agregarAlCarrito,
                                icon: const Icon(Icons.add_shopping_cart),
                                label: const Text('Añadir'),
                                style: ElevatedButton.styleFrom(
                                  padding: const EdgeInsets.symmetric(
                                      vertical: 18, horizontal: 20),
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

                  // ── Sección 3: Lista del carrito ───────────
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
                      return Card(
                        margin: const EdgeInsets.only(bottom: 8),
                        child: ListTile(
                          leading: CircleAvatar(
                            backgroundColor: Colors.blue[50],
                            child: Text('${item.cantidad}',
                                style: TextStyle(
                                    color: Colors.blue[800],
                                    fontWeight: FontWeight.bold)),
                          ),
                          title: Text(item.nombreEppReferencia,
                              style: const TextStyle(fontWeight: FontWeight.bold)),
                          subtitle: Text(
                              'Precio: S/.${item.precioUnitario.toStringAsFixed(2)}'
                              '  ·  Subtotal: S/.${item.subtotalItem.toStringAsFixed(2)}'),
                          trailing: IconButton(
                            icon: const Icon(Icons.delete_outline,
                                color: Colors.red),
                            onPressed: () =>
                                setState(() => _carrito.removeAt(i)),
                          ),
                        ),
                      );
                    }).toList(),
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

          // ── Barra inferior con totales IGV ─────────────────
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

// ── Sección con título ────────────────────────────────────────

class _SeccionCard extends StatelessWidget {
  final IconData icon;
  final String titulo;
  final Widget child;

  const _SeccionCard({
    required this.icon, required this.titulo, required this.child});

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(children: [
              Icon(icon, color: Colors.blue[800], size: 20),
              const SizedBox(width: 8),
              Text(titulo,
                  style: const TextStyle(
                      fontWeight: FontWeight.bold, fontSize: 15)),
            ]),
            const SizedBox(height: 16),
            child,
          ],
        ),
      ),
    );
  }
}

// ── Tile de archivo ───────────────────────────────────────────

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
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
          decoration: BoxDecoration(
            color: bgColor,
            border: Border.all(color: borderColor, width: 1.5),
            borderRadius: BorderRadius.circular(8),
          ),
          child: Row(
            children: [
              Icon(
                subido ? Icons.check_circle : Icons.upload_file,
                color: subido ? Colors.green : (requerido ? Colors.red : Colors.grey),
                size: 22,
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Text(label,
                            style: TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w600,
                                color: subido ? Colors.green[700] : Colors.black87)),
                        if (requerido) ...[
                          const SizedBox(width: 4),
                          const Text('*',
                              style: TextStyle(
                                  color: Colors.red,
                                  fontWeight: FontWeight.bold)),
                        ],
                      ],
                    ),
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
              else if (!subido)
                TextButton(
                  onPressed: onTap,
                  style: TextButton.styleFrom(
                      padding: const EdgeInsets.symmetric(horizontal: 8),
                      minimumSize: Size.zero,
                      tapTargetSize: MaterialTapTargetSize.shrinkWrap),
                  child: const Text('Subir', style: TextStyle(fontSize: 12)),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

// ── Barra de totales IGV ──────────────────────────────────────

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
              color: Colors.black12, blurRadius: 8, offset: Offset(0, -4))
        ],
      ),
      child: Row(
        children: [
          // Desglose
          Expanded(
            child: Wrap(
              spacing: 20, runSpacing: 4,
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
                    bold: true, large: true),
              ],
            ),
          ),
          const SizedBox(width: 16),
          // Botón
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
                  width: 200, height: 46,
                  child: ElevatedButton(
                    onPressed: (p.isLoading || !puedeRegistrar) ? null : onRegistrar,
                    style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.blue),
                    child: Text(
                      p.isLoading ? 'Procesando…' : 'Finalizar e Ingresar',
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
                fontWeight: bold ? FontWeight.bold : FontWeight.normal)),
      ],
    );
  }
}