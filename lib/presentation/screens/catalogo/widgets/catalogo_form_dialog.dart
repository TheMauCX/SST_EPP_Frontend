import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:file_picker/file_picker.dart';
import '../../../../data/models/catalogo_epp_model.dart';
import '../../../providers/catalogo_provider.dart';
import '../../../widgets/custom_text_field.dart';

class CatalogoFormDialog extends StatefulWidget {
  final CatalogoEpp? eppToEdit;

  const CatalogoFormDialog({Key? key, this.eppToEdit}) : super(key: key);

  @override
  State<CatalogoFormDialog> createState() => _CatalogoFormDialogState();
}

class _CatalogoFormDialogState extends State<CatalogoFormDialog> {
  final _formKey = GlobalKey<FormState>();
  
  late TextEditingController _nombreCtrl;
  late TextEditingController _caracteristicasCtrl;
  late TextEditingController _fabricanteCtrl;
  late TextEditingController _normasCtrl;
  late TextEditingController _usoFabCtrl;
  late TextEditingController _usoOpCtrl;
  late TextEditingController _mantenimientoCtrl;
  late TextEditingController _almacenamientoCtrl;
  late TextEditingController _cambioCtrl;
  
  String _tipoUso = 'DURADERO';
  bool _activo = true;
  bool _isSaving = false; 

  PlatformFile? _imagenSeleccionada;

  @override
  void initState() {
    super.initState();
    final epp = widget.eppToEdit;
    
    _nombreCtrl = TextEditingController(text: epp?.nombreEpp ?? '');
    _caracteristicasCtrl = TextEditingController(text: epp?.caracteristicas ?? '');
    _fabricanteCtrl = TextEditingController(text: epp?.fabricante ?? '');
    _normasCtrl = TextEditingController(text: epp?.aprobacionesNormas ?? '');
    _usoFabCtrl = TextEditingController(text: epp?.tiempoUsoFabricante ?? '');
    _usoOpCtrl = TextEditingController(text: epp?.tiempoUsoOperacion ?? '');
    _mantenimientoCtrl = TextEditingController(text: epp?.condicionesMantenimiento ?? '');
    _almacenamientoCtrl = TextEditingController(text: epp?.condicionesAlmacenamiento ?? '');
    _cambioCtrl = TextEditingController(text: epp?.condicionesCambioPrematuro ?? '');
    
    _tipoUso = epp?.tipoUso ?? 'DURADERO';
    _activo = epp?.activo ?? true;
  }

  @override
  void dispose() {
    _nombreCtrl.dispose();
    _caracteristicasCtrl.dispose();
    _fabricanteCtrl.dispose();
    _normasCtrl.dispose();
    _usoFabCtrl.dispose();
    _usoOpCtrl.dispose();
    _mantenimientoCtrl.dispose();
    _almacenamientoCtrl.dispose();
    _cambioCtrl.dispose();
    super.dispose();
  }

  Future<void> _seleccionarImagen() async {
    try {
      FilePickerResult? result = await FilePicker.pickFiles(
        type: FileType.image,
        withData: true, 
      );

      if (result != null) {
        setState(() {
          _imagenSeleccionada = result.files.first;
        });
      }
    } catch (e) {
      _mostrarAlerta('Error al cargar imagen: $e', esError: true);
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

  void _submit() async {
    if (_formKey.currentState!.validate()) {
      setState(() => _isSaving = true);

      final eppData = CatalogoEpp(
        eppId: widget.eppToEdit?.eppId,
        nombreEpp: _nombreCtrl.text.trim(),
        caracteristicas: _caracteristicasCtrl.text.trim(),
        fabricante: _fabricanteCtrl.text.trim(),
        aprobacionesNormas: _normasCtrl.text.trim(),
        tiempoUsoFabricante: _usoFabCtrl.text.trim(),
        tiempoUsoOperacion: _usoOpCtrl.text.trim(),
        condicionesMantenimiento: _mantenimientoCtrl.text.trim(),
        condicionesAlmacenamiento: _almacenamientoCtrl.text.trim(),
        condicionesCambioPrematuro: _cambioCtrl.text.trim(),
        tipoUso: _tipoUso,
        activo: _activo,
        fotoReferencia: widget.eppToEdit?.fotoReferencia,
      );

      final provider = Provider.of<CatalogoProvider>(context, listen: false);
      bool success = false;
      String accion = widget.eppToEdit == null ? 'creado' : 'actualizado';

      if (widget.eppToEdit == null) {
        success = await provider.crearEpp(
          eppData,
          imageBytes: _imagenSeleccionada?.bytes,
          imageName: _imagenSeleccionada?.name,
        );
      } else {
        success = await provider.actualizarEpp(
          eppData.eppId!, 
          eppData,
          imageBytes: _imagenSeleccionada?.bytes,
          imageName: _imagenSeleccionada?.name,
        );
      }

      setState(() => _isSaving = false);

      if (success) {
        _mostrarAlerta('El EPP fue $accion exitosamente.');
        if (mounted) Navigator.of(context).pop();
      } else {
        _mostrarAlerta(provider.errorMessage ?? 'Ocurrió un error', esError: true);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final isEditing = widget.eppToEdit != null;

    return AlertDialog(
      title: Text(isEditing ? 'Editar Ficha EPP' : 'Nuevo EPP'),
      content: SizedBox(
        width: double.maxFinite,
        child: Form(
          key: _formKey,
          child: ListView(
            shrinkWrap: true,
            children: [
              // Selector de Imagen Visual con Borde Punteado
              Center(
                child: GestureDetector(
                  onTap: _seleccionarImagen,
                  child: CustomPaint(
                    painter: _DashedBorderPainter(),
                    child: Container(
                      height: 120,
                      width: 120,
                      decoration: BoxDecoration(
                        color: Colors.grey[50],
                        borderRadius: BorderRadius.circular(12),
                        // Eliminamos el Border.all erróneo de aquí
                      ),
                      child: _imagenSeleccionada != null
                          ? ClipRRect(
                              borderRadius: BorderRadius.circular(12),
                              child: Image.memory(_imagenSeleccionada!.bytes!, fit: BoxFit.cover),
                            )
                          : (widget.eppToEdit?.fotoReferencia != null && widget.eppToEdit!.fotoReferencia!.isNotEmpty
                              ? ClipRRect(
                                  borderRadius: BorderRadius.circular(12),
                                  child: Image.network(widget.eppToEdit!.fotoReferencia!, fit: BoxFit.cover),
                                )
                              : const Column(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    Icon(Icons.add_a_photo, color: Colors.grey, size: 32),
                                    SizedBox(height: 8),
                                    Text('Añadir Foto', style: TextStyle(color: Colors.grey, fontSize: 12)),
                                  ],
                                )),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 20),

              // Resto del formulario
              CustomTextField(controller: _nombreCtrl, label: 'Nombre del EPP', validator: (v) => v!.isEmpty ? 'Requerido' : null),
              const SizedBox(height: 10),
              DropdownButtonFormField<String>(
                value: _tipoUso,
                decoration: const InputDecoration(labelText: 'Tipo de Uso'),
                items: const [
                  DropdownMenuItem(value: 'DURADERO', child: Text('DURADERO')),
                  DropdownMenuItem(value: 'CONSUMIBLE', child: Text('CONSUMIBLE')),
                ],
                onChanged: (val) => setState(() => _tipoUso = val!),
              ),
              const SizedBox(height: 10),
              CustomTextField(controller: _fabricanteCtrl, label: 'Fabricante', validator: (v) => v!.isEmpty ? 'Requerido' : null),
              const SizedBox(height: 10),
              CustomTextField(controller: _caracteristicasCtrl, label: 'Características', validator: (v) => v!.isEmpty ? 'Requerido' : null),
              const SizedBox(height: 10),
              CustomTextField(controller: _normasCtrl, label: 'Normas (Opcional)'),
              const SizedBox(height: 10),
              CustomTextField(controller: _usoFabCtrl, label: 'Tiempo Vida (Fabricante)', validator: (v) => v!.isEmpty ? 'Requerido' : null),
              const SizedBox(height: 10),
              CustomTextField(controller: _usoOpCtrl, label: 'Tiempo Vida (Operación)', validator: (v) => v!.isEmpty ? 'Requerido' : null),
              const SizedBox(height: 10),
              CustomTextField(controller: _mantenimientoCtrl, label: 'Condiciones de Mantenimiento', validator: (v) => v!.isEmpty ? 'Requerido' : null),
              const SizedBox(height: 10),
              CustomTextField(controller: _almacenamientoCtrl, label: 'Condiciones de Almacenamiento', validator: (v) => v!.isEmpty ? 'Requerido' : null),
              const SizedBox(height: 10),
              CustomTextField(controller: _cambioCtrl, label: 'Condiciones Cambio Prematuro', validator: (v) => v!.isEmpty ? 'Requerido' : null),
              if (isEditing) ...[
                const SizedBox(height: 10),
                SwitchListTile(
                  title: const Text('EPP Activo'),
                  value: _activo,
                  onChanged: (val) => setState(() => _activo = val),
                ),
              ]
            ],
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: _isSaving ? null : () => Navigator.of(context).pop(), 
          child: const Text('Cancelar')
        ),
        ElevatedButton(
          onPressed: _isSaving ? null : _submit, 
          child: Text(_isSaving ? 'Guardando...' : (isEditing ? 'Actualizar' : 'Guardar')),
        ),
      ],
    );
  }
}

// ------------------------------------------------------------------------
// CLASE AUXILIAR PARA EL BORDE PUNTEADO
// ------------------------------------------------------------------------
class _DashedBorderPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = Colors.grey.shade400
      ..strokeWidth = 1.5
      ..style = PaintingStyle.stroke;

    const dashWidth = 6.0;
    const dashSpace = 4.0;
    const radius = Radius.circular(12);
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
      distance = 0; 
    }
    
    canvas.drawPath(dashPath, paint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}