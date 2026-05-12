import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:file_picker/file_picker.dart'; // PAQUETE NUEVO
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

  // MÉTODO PARA SELECCIONAR ARCHIVO
  Future<void> _seleccionarArchivo() async {
    try {
      FilePickerResult? result = await FilePicker.pickFiles(
        type: FileType.custom,
        allowedExtensions: ['pdf', 'jpg', 'jpeg', 'png'],
        withData: true, // Esto es CRUCIAL para Flutter Web y para MultipartFile.fromBytes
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
    if (_itemFormKey.currentState!.validate() && _eppSeleccionado != null) {
      final cantidad = int.tryParse(_cantidadCtrl.text) ?? 0;
      final precio = double.tryParse(_precioCtrl.text) ?? 0.0;

      if (cantidad <= 0 || precio <= 0) {
        _mostrarAlerta('Cantidad y precio deben ser mayores a 0', esError: true);
        return;
      }

      if (_carrito.any((item) => item.eppId == _eppSeleccionado!.eppId)) {
        _mostrarAlerta('Este EPP ya está en el carrito', esError: true);
        return;
      }

      setState(() {
        _carrito.add(DetalleCompraRequestDTO(
          eppId: _eppSeleccionado!.eppId!,
          nombreEppReferencia: _eppSeleccionado!.nombreEpp,
          cantidad: cantidad,
          precioUnitario: precio,
        ));
      });

      _eppSeleccionado = null;
      _cantidadCtrl.clear();
      _precioCtrl.clear();
      FocusScope.of(context).unfocus();
    } else if (_eppSeleccionado == null) {
      _mostrarAlerta('Seleccione un EPP del catálogo', esError: true);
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
      _mostrarAlerta('El carrito está vacío. Agregue al menos un EPP.', esError: true);
      return;
    }

    final fechaFormateada = "${_fechaCompra.year}-${_fechaCompra.month.toString().padLeft(2, '0')}-${_fechaCompra.day.toString().padLeft(2, '0')}";

    final compra = CompraRequestDTO(
      proveedor: _proveedorCtrl.text.trim(),
      nroFactura: _nroFacturaCtrl.text.trim(),
      fechaCompra: fechaFormateada,
      items: _carrito,
    );

    final provider = Provider.of<CompraProvider>(context, listen: false);
    
    // Le pasamos el archivo si el usuario seleccionó uno
    final success = await provider.registrarCompraMasiva(
      compra,
      archivoBytes: _archivoSeleccionado?.bytes,
      archivoNombre: _archivoSeleccionado?.name,
    );

    if (success && mounted) {
      _mostrarAlerta('Compra registrada exitosamente.');
      Navigator.of(context).pop();
    } else if (mounted) {
      _mostrarAlerta(provider.errorMessage ?? 'Error al procesar compra', esError: true);
    }
  }

  double get _totalCompra => _carrito.fold(0.0, (sum, item) => sum + (item.cantidad * item.precioUnitario));

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Registrar Compra EPP')),
      body: Column(
        children: [
          // SECCIÓN 1: DATOS FACTURA
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: Form(
              key: _facturaFormKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('1. Datos de Compra', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      Expanded(flex: 2, child: CustomTextField(controller: _proveedorCtrl, label: 'Proveedor', validator: (v) => v!.isEmpty ? 'Requerido' : null)),
                      const SizedBox(width: 10),
                      Expanded(child: CustomTextField(controller: _nroFacturaCtrl, label: 'N° Factura', validator: (v) => v!.isEmpty ? 'Requerido' : null)),
                    ],
                  ),
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      // Selector de Fecha
                      Expanded(
                        child: InkWell(
                          onTap: () => _seleccionarFecha(context),
                          child: InputDecorator(
                            decoration: const InputDecoration(labelText: 'Fecha de Compra', border: OutlineInputBorder()),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Text("${_fechaCompra.day}/${_fechaCompra.month}/${_fechaCompra.year}"),
                                const Icon(Icons.calendar_today, size: 20),
                              ],
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 10),
                      // Selector de Archivo (Factura)
                      Expanded(
                        child: InkWell(
                          onTap: _seleccionarArchivo,
                          child: InputDecorator(
                            decoration: const InputDecoration(
                              labelText: 'Adjuntar Factura', 
                              border: OutlineInputBorder(),
                              // Borde especial si ya se seleccionó algo
                              focusedBorder: OutlineInputBorder(borderSide: BorderSide(color: Colors.green)),
                            ),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Expanded(
                                  child: Text(
                                    _archivoSeleccionado?.name ?? "PDF / JPG",
                                    overflow: TextOverflow.ellipsis,
                                    style: TextStyle(
                                      color: _archivoSeleccionado != null ? Colors.green : Colors.grey[700],
                                      fontWeight: _archivoSeleccionado != null ? FontWeight.bold : FontWeight.normal,
                                    ),
                                  ),
                                ),
                                Icon(
                                  _archivoSeleccionado != null ? Icons.check_circle : Icons.upload_file, 
                                  color: _archivoSeleccionado != null ? Colors.green : Colors.grey,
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
          const Divider(thickness: 2),

          // SECCIÓN 2: CARRITO
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
            child: Form(
              key: _itemFormKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('2. Agregar EPPs', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                  const SizedBox(height: 10),
                  Consumer<CatalogoProvider>(
                    builder: (context, catProvider, child) {
                      if (catProvider.isLoading) return const LinearProgressIndicator();
                      final eppsActivos = catProvider.catalogoEpps.where((e) => e.activo).toList();
                      return DropdownButtonFormField<CatalogoEpp>(
                        isExpanded: true,
                        decoration: const InputDecoration(labelText: 'Seleccionar EPP', border: OutlineInputBorder()),
                        value: _eppSeleccionado,
                        items: eppsActivos.map((epp) => DropdownMenuItem(value: epp, child: Text(epp.nombreEpp))).toList(),
                        onChanged: (val) => setState(() => _eppSeleccionado = val),
                      );
                    }
                  ),
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      Expanded(child: CustomTextField(controller: _cantidadCtrl, label: 'Cantidad', keyboardType: TextInputType.number, validator: (v) => v!.isEmpty ? '*' : null)),
                      const SizedBox(width: 10),
                      Expanded(child: CustomTextField(controller: _precioCtrl, label: 'Precio Unit.', keyboardType: const TextInputType.numberWithOptions(decimal: true), validator: (v) => v!.isEmpty ? '*' : null)),
                      const SizedBox(width: 10),
                      ElevatedButton.icon(
                        style: ElevatedButton.styleFrom(padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 16)),
                        onPressed: _agregarAlCarrito, icon: const Icon(Icons.add_shopping_cart), label: const Text('Añadir'),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
          const Divider(thickness: 2),

          // SECCIÓN 3: LISTA
          Expanded(
            child: _carrito.isEmpty
                ? const Center(child: Text('El carrito está vacío', style: TextStyle(color: Colors.grey)))
                : ListView.builder(
                    itemCount: _carrito.length,
                    itemBuilder: (context, index) {
                      final item = _carrito[index];
                      return ListTile(
                        leading: CircleAvatar(child: Text('${item.cantidad}')),
                        title: Text(item.nombreEppReferencia, style: const TextStyle(fontWeight: FontWeight.bold)),
                        subtitle: Text('Precio: S/.${item.precioUnitario.toStringAsFixed(2)} | Subtotal: S/.${(item.cantidad * item.precioUnitario).toStringAsFixed(2)}'),
                        trailing: IconButton(icon: const Icon(Icons.delete, color: Colors.red), onPressed: () => setState(() => _carrito.removeAt(index))),
                      );
                    },
                  ),
          ),

          // SECCIÓN 4: BOTÓN
          Container(
            padding: const EdgeInsets.all(16.0),
            decoration: const BoxDecoration(color: Colors.white, boxShadow: [BoxShadow(color: Colors.black12, blurRadius: 10, offset: Offset(0, -5))]),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Text('Total:', style: TextStyle(color: Colors.grey)),
                    Text('S/.${_totalCompra.toStringAsFixed(2)}', style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: Colors.blue)),
                  ],
                ),
                Consumer<CompraProvider>(
                  builder: (context, compraProvider, child) {
                    return SizedBox(
                      width: 180,
                      child: CustomButton(
                        text: compraProvider.isLoading ? 'Procesando...' : 'Finalizar Compra',
                        onPressed: compraProvider.isLoading ? null : _registrarCompra,
                      ),
                    );
                  }
                ),
              ],
            ),
          )
        ],
      ),
    );
  }
}