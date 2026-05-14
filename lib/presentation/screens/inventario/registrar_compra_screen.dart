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
  const RegistrarCompraScreen({Key? key}) : super(key: key);

  @override
  State<RegistrarCompraScreen> createState() => _RegistrarCompraScreenState();
}

class _RegistrarCompraScreenState extends State<RegistrarCompraScreen> {
  final _facturaFormKey = GlobalKey<FormState>();
  final _itemFormKey = GlobalKey<FormState>();

  // Cabecera Factura
  final _proveedorCtrl = TextEditingController();
  final _nroFacturaCtrl = TextEditingController();
  DateTime _fechaCompra = DateTime.now();

  // Archivo Seleccionado
  PlatformFile? _archivoSeleccionado;

  // Item a agregar
  CatalogoEpp? _eppSeleccionado;
  final _cantidadCtrl = TextEditingController();
  final _precioCtrl = TextEditingController();

  // Carrito local
  final List<DetalleCompraRequestDTO> _carrito = [];

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      Provider.of<CatalogoProvider>(context, listen: false).cargarCatalogo();
    });
  }

  @override
  void dispose() {
    _proveedorCtrl.dispose();
    _nroFacturaCtrl.dispose();
    _cantidadCtrl.dispose();
    _precioCtrl.dispose();
    super.dispose();
  }

  Future<void> _seleccionarFecha(BuildContext context) async {
    final DateTime? seleccionada = await showDatePicker(
      context: context,
      initialDate: _fechaCompra,
      firstDate: DateTime(2000),
      lastDate: DateTime.now(),
    );
    if (seleccionada != null && seleccionada != _fechaCompra) {
      setState(() {
        _fechaCompra = seleccionada;
      });
    }
  }

  Future<void> _seleccionarArchivo() async {
    try {
      FilePickerResult? result = await FilePicker.pickFiles(
        type: FileType.custom,
        allowedExtensions: ['pdf', 'jpg', 'jpeg', 'png'],
        withData: true,
      );

      if (result != null) {
        setState(() {
          _archivoSeleccionado = result.files.first;
        });
      }
    } catch (e) {
      _mostrarAlerta('Error al seleccionar archivo: $e', esError: true);
    }
  }

  void _agregarAlCarrito() {
    if (_itemFormKey.currentState!.validate()) {
      if (_eppSeleccionado == null) {
        _mostrarAlerta('Seleccione un EPP válido de la lista', esError: true);
        return;
      }

      final cantidad = int.tryParse(_cantidadCtrl.text) ?? 0;
      final precio = double.tryParse(_precioCtrl.text) ?? 0.0;

      if (cantidad <= 0 || precio <= 0) {
        _mostrarAlerta(
          'Cantidad y precio deben ser mayores a 0',
          esError: true,
        );
        return;
      }

      if (_carrito.any((item) => item.eppId == _eppSeleccionado!.eppId)) {
        _mostrarAlerta('Este EPP ya está en el carrito', esError: true);
        return;
      }

      setState(() {
        _carrito.add(
          DetalleCompraRequestDTO(
            eppId: _eppSeleccionado!.eppId!,
            nombreEppReferencia: _eppSeleccionado!.nombreEpp,
            cantidad: cantidad,
            precioUnitario: precio,
          ),
        );
      });

      // Limpiar campos del item
      _eppSeleccionado = null;
      _cantidadCtrl.clear();
      _precioCtrl.clear();
      FocusScope.of(context).unfocus();
    }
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

  void _registrarCompra() async {
    if (!_facturaFormKey.currentState!.validate()) {
      _mostrarAlerta('Complete los datos de la factura', esError: true);
      return;
    }

    if (_carrito.isEmpty) {
      _mostrarAlerta(
        'El carrito está vacío. Agregue al menos un EPP.',
        esError: true,
      );
      return;
    }

    final fechaFormateada =
        "${_fechaCompra.year}-${_fechaCompra.month.toString().padLeft(2, '0')}-${_fechaCompra.day.toString().padLeft(2, '0')}";

    final compra = CompraRequestDTO(
      proveedor: _proveedorCtrl.text.trim(),
      nroFactura: _nroFacturaCtrl.text.trim(),
      fechaCompra: fechaFormateada,
      items: _carrito,
    );

    final provider = Provider.of<CompraProvider>(context, listen: false);

    final success = await provider.registrarCompraMasiva(
      compra,
      archivoBytes: _archivoSeleccionado?.bytes,
      archivoNombre: _archivoSeleccionado?.name,
    );

    if (success && mounted) {
      _mostrarAlerta('Compra registrada exitosamente.');
      Navigator.of(context).pop();
    } else if (mounted) {
      _mostrarAlerta(
        provider.errorMessage ?? 'Error al procesar compra',
        esError: true,
      );
    }
  }

  double get _totalCompra => _carrito.fold(
    0.0,
    (sum, item) => sum + (item.cantidad * item.precioUnitario),
  );

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[100],
      appBar: AppBar(
        title: const Text(
          'Registrar Compra / Ingreso',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        elevation: 0,
      ),
      body: Column(
        children: [
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // ------------------------------------------------
                  // SECCIÓN 1: DATOS FACTURA (Card)
                  // ------------------------------------------------
                  Card(
                    elevation: 2,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Padding(
                      padding: const EdgeInsets.all(16.0),
                      child: Form(
                        key: _facturaFormKey,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Icon(
                                  Icons.receipt_long,
                                  color: Colors.blue[800],
                                ),
                                const SizedBox(width: 8),
                                const Text(
                                  '1. Datos de la Factura',
                                  style: TextStyle(
                                    fontWeight: FontWeight.bold,
                                    fontSize: 16,
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 16),
                            Wrap(
                              spacing: 16,
                              runSpacing: 16,
                              children: [
                                SizedBox(
                                  width: 300,
                                  child: CustomTextField(
                                    controller: _proveedorCtrl,
                                    label: 'Proveedor (Razón Social)',
                                    validator: (v) =>
                                        v!.isEmpty ? 'Requerido' : null,
                                  ),
                                ),
                                SizedBox(
                                  width: 200,
                                  child: CustomTextField(
                                    controller: _nroFacturaCtrl,
                                    label: 'N° Factura',
                                    validator: (v) =>
                                        v!.isEmpty ? 'Requerido' : null,
                                  ),
                                ),
                                // Selector de Fecha
                                SizedBox(
                                  width: 200,
                                  child: InkWell(
                                    onTap: () => _seleccionarFecha(context),
                                    child: InputDecorator(
                                      decoration: const InputDecoration(
                                        labelText: 'Fecha de Compra',
                                        border: OutlineInputBorder(),
                                      ),
                                      child: Row(
                                        mainAxisAlignment:
                                            MainAxisAlignment.spaceBetween,
                                        children: [
                                          Text(
                                            "${_fechaCompra.day.toString().padLeft(2, '0')}/${_fechaCompra.month.toString().padLeft(2, '0')}/${_fechaCompra.year}",
                                          ),
                                          const Icon(
                                            Icons.calendar_today,
                                            size: 20,
                                            color: Colors.grey,
                                          ),
                                        ],
                                      ),
                                    ),
                                  ),
                                ),
                                // Selector de Archivo
                                SizedBox(
                                  width: 250,
                                  child: InkWell(
                                    onTap: _seleccionarArchivo,
                                    child: InputDecorator(
                                      decoration: InputDecoration(
                                        labelText: 'Adjuntar Archivo',
                                        border: const OutlineInputBorder(),
                                        focusedBorder: const OutlineInputBorder(
                                          borderSide: BorderSide(
                                            color: Colors.green,
                                          ),
                                        ),
                                        enabledBorder: OutlineInputBorder(
                                          borderSide: BorderSide(
                                            color: _archivoSeleccionado != null
                                                ? Colors.green
                                                : Colors.grey,
                                          ),
                                        ),
                                      ),
                                      child: Row(
                                        mainAxisAlignment:
                                            MainAxisAlignment.spaceBetween,
                                        children: [
                                          Expanded(
                                            child: Text(
                                              _archivoSeleccionado?.name ??
                                                  "Subir PDF / JPG...",
                                              overflow: TextOverflow.ellipsis,
                                              style: TextStyle(
                                                color:
                                                    _archivoSeleccionado != null
                                                    ? Colors.green[700]
                                                    : Colors.grey[700],
                                                fontWeight:
                                                    _archivoSeleccionado != null
                                                    ? FontWeight.bold
                                                    : FontWeight.normal,
                                              ),
                                            ),
                                          ),
                                          Icon(
                                            _archivoSeleccionado != null
                                                ? Icons.check_circle
                                                : Icons.upload_file,
                                            color: _archivoSeleccionado != null
                                                ? Colors.green
                                                : Colors.grey,
                                            size: 20,
                                          ),
                                        ],
                                      ),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),

                  const SizedBox(height: 16),

                  // ------------------------------------------------
                  // SECCIÓN 2: AGREGAR ITEM AL CARRITO (Card)
                  // ------------------------------------------------
                  Card(
                    elevation: 2,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Padding(
                      padding: const EdgeInsets.all(16.0),
                      child: Form(
                        key: _itemFormKey,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Icon(Icons.add_box, color: Colors.blue[800]),
                                const SizedBox(width: 8),
                                const Text(
                                  '2. Agregar EPPs',
                                  style: TextStyle(
                                    fontWeight: FontWeight.bold,
                                    fontSize: 16,
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 16),
                            Consumer<CatalogoProvider>(
                              builder: (context, catProvider, child) {
                                if (catProvider.isLoading)
                                  return const LinearProgressIndicator();
                                final eppsActivos = catProvider.catalogoEpps
                                    .where((e) => e.activo)
                                    .toList();

                                return Wrap(
                                  spacing: 16,
                                  runSpacing: 16,
                                  crossAxisAlignment: WrapCrossAlignment
                                      .start, // Alineación superior para errores
                                  children: [
                                    // BÚSQUEDA AUTOCOMPLETADA
                                    SizedBox(
                                      width: 400,
                                      child: Autocomplete<CatalogoEpp>(
                                        displayStringForOption:
                                            (CatalogoEpp option) =>
                                                option.nombreEpp,
                                        optionsBuilder:
                                            (
                                              TextEditingValue textEditingValue,
                                            ) {
                                              if (textEditingValue.text == '') {
                                                return eppsActivos; // Muestra todos si está vacío
                                              }
                                              return eppsActivos.where((
                                                CatalogoEpp option,
                                              ) {
                                                return option.nombreEpp
                                                    .toLowerCase()
                                                    .contains(
                                                      textEditingValue.text
                                                          .toLowerCase(),
                                                    );
                                              });
                                            },
                                        onSelected: (CatalogoEpp selection) {
                                          setState(() {
                                            _eppSeleccionado = selection;
                                          });
                                        },
                                        fieldViewBuilder:
                                            (
                                              BuildContext context,
                                              TextEditingController
                                              textEditingController,
                                              FocusNode focusNode,
                                              VoidCallback onFieldSubmitted,
                                            ) {
                                              return TextFormField(
                                                controller:
                                                    textEditingController,
                                                focusNode: focusNode,
                                                decoration: InputDecoration(
                                                  labelText:
                                                      'Buscar y seleccionar EPP...',
                                                  border:
                                                      const OutlineInputBorder(),
                                                  prefixIcon: const Icon(
                                                    Icons.search,
                                                  ),
                                                  suffixIcon:
                                                      _eppSeleccionado != null
                                                      ? const Icon(
                                                          Icons.check_circle,
                                                          color: Colors.green,
                                                        )
                                                      : null,
                                                ),
                                                onChanged: (val) {
                                                  // Si el usuario borra o cambia el texto, invalidamos la selección anterior
                                                  if (_eppSeleccionado !=
                                                          null &&
                                                      val !=
                                                          _eppSeleccionado!
                                                              .nombreEpp) {
                                                    setState(
                                                      () => _eppSeleccionado =
                                                          null,
                                                    );
                                                  }
                                                },
                                                validator: (value) {
                                                  if (value == null ||
                                                      value.isEmpty)
                                                    return 'Busque un EPP';
                                                  if (_eppSeleccionado == null)
                                                    return 'Seleccione un EPP de la lista';
                                                  return null;
                                                },
                                              );
                                            },
                                      ),
                                    ),
                                    SizedBox(
                                      width: 120,
                                      child: CustomTextField(
                                        controller: _cantidadCtrl,
                                        label: 'Cantidad',
                                        keyboardType: TextInputType.number,
                                        validator: (v) =>
                                            v!.isEmpty ? '*' : null,
                                      ),
                                    ),
                                    SizedBox(
                                      width: 150,
                                      child: CustomTextField(
                                        controller: _precioCtrl,
                                        label: 'Precio Unit. (S/.)',
                                        keyboardType:
                                            const TextInputType.numberWithOptions(
                                              decimal: true,
                                            ),
                                        validator: (v) =>
                                            v!.isEmpty ? '*' : null,
                                      ),
                                    ),
                                    ElevatedButton.icon(
                                      style: ElevatedButton.styleFrom(
                                        padding: const EdgeInsets.symmetric(
                                          vertical: 20,
                                          horizontal: 24,
                                        ),
                                        backgroundColor: Colors.blueGrey[800],
                                        foregroundColor: Colors.white,
                                      ),
                                      onPressed: _agregarAlCarrito,
                                      icon: const Icon(Icons.add_shopping_cart),
                                      label: const Text('Añadir a Lista'),
                                    ),
                                  ],
                                );
                              },
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),

                  const SizedBox(height: 16),

                  // ------------------------------------------------
                  // SECCIÓN 3: LISTA DEL CARRITO
                  // ------------------------------------------------
                  const Text(
                    '  Lista de Ingreso:',
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 16,
                      color: Colors.grey,
                    ),
                  ),
                  const SizedBox(height: 8),

                  if (_carrito.isEmpty)
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(32),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: CustomPaint(
                        painter: _DashedBorderPainter(),
                        child: const Column(
                          children: [
                            Icon(
                              Icons.shopping_cart_outlined,
                              size: 48,
                              color: Colors.grey,
                            ),
                            SizedBox(height: 8),
                            Text(
                              'Aún no has agregado ningún EPP a la compra.',
                              style: TextStyle(color: Colors.grey),
                            ),
                          ],
                        ),
                      ),
                    )
                  else
                    ListView.builder(
                      shrinkWrap:
                          true, // Importante porque está dentro de un SingleChildScrollView
                      physics: const NeverScrollableScrollPhysics(),
                      itemCount: _carrito.length,
                      itemBuilder: (context, index) {
                        final item = _carrito[index];
                        return Card(
                          margin: const EdgeInsets.only(bottom: 8),
                          child: ListTile(
                            leading: CircleAvatar(
                              backgroundColor: Colors.blue[100],
                              child: Text(
                                '${item.cantidad}',
                                style: TextStyle(
                                  color: Colors.blue[800],
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                            title: Text(
                              item.nombreEppReferencia,
                              style: const TextStyle(
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            subtitle: Text(
                              'Precio: S/.${item.precioUnitario.toStringAsFixed(2)}   |   Subtotal: S/.${(item.cantidad * item.precioUnitario).toStringAsFixed(2)}',
                            ),
                            trailing: IconButton(
                              icon: const Icon(
                                Icons.delete_outline,
                                color: Colors.red,
                              ),
                              onPressed: () =>
                                  setState(() => _carrito.removeAt(index)),
                            ),
                          ),
                        );
                      },
                    ),
                ],
              ),
            ),
          ),

          // ------------------------------------------------
          // SECCIÓN 4: BOTÓN INFERIOR FIJO
          // ------------------------------------------------
          Container(
            padding: const EdgeInsets.all(16.0),
            decoration: const BoxDecoration(
              color: Colors.white,
              boxShadow: [
                BoxShadow(
                  color: Colors.black12,
                  blurRadius: 10,
                  offset: Offset(0, -5),
                ),
              ],
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Text(
                      'Total Compra:',
                      style: TextStyle(color: Colors.grey),
                    ),
                    Text(
                      'S/. ${_totalCompra.toStringAsFixed(2)}',
                      style: const TextStyle(
                        fontSize: 24,
                        fontWeight: FontWeight.bold,
                        color: Colors.blue,
                      ),
                    ),
                  ],
                ),
                Consumer<CompraProvider>(
                  builder: (context, compraProvider, child) {
                    return SizedBox(
                      width: 200,
                      height: 50,
                      child: CustomButton(
                        text: compraProvider.isLoading
                            ? 'Procesando...'
                            : 'Finalizar e Ingresar',
                        onPressed: compraProvider.isLoading
                            ? null
                            : _registrarCompra,
                      ),
                    );
                  },
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
  class _DashedBorderPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = Colors.grey.shade300
      ..strokeWidth = 1.5
      ..style = PaintingStyle.stroke;

    const dashWidth = 6.0;
    const dashSpace = 4.0;
    final radius = Radius.circular(12);
    final rrect = RRect.fromRectAndRadius(
      Rect.fromLTWH(0, 0, size.width, size.height),
      radius,
    );
    final path = Path()..addRRect(rrect);
    final dashPath = Path();
    double distance = 0;

    for (final pm in path.computeMetrics()) {
      while (distance < pm.length) {
        dashPath.addPath(pm.extractPath(distance, distance + dashWidth), Offset.zero);
        distance += dashWidth + dashSpace;
      }
    }
    canvas.drawPath(dashPath, paint);
  }

  @override
  bool shouldRepaint(_DashedBorderPainter oldDelegate) => false;
}

