import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../core/constants/app_colors.dart';
import '../../../data/models/inventario_central_model.dart';
import '../../providers/inventario_provider.dart';
import '../../widgets/custom_text_field.dart';
import '../../widgets/custom_button.dart';
import '../../../data/models/estado_epp_model.dart'; // ✅ NUEVO
import '../../providers/estado_epp_provider.dart'; // ✅ NUEVO

class ActualizarInventarioScreen extends StatefulWidget {
  final InventarioCentralModel inventario;

  const ActualizarInventarioScreen({Key? key, required this.inventario})
    : super(key: key);

  @override
  State<ActualizarInventarioScreen> createState() =>
      _ActualizarInventarioScreenState();
}

class _ActualizarInventarioScreenState
    extends State<ActualizarInventarioScreen> {
  final _formKey = GlobalKey<FormState>();

  // Controllers
  late TextEditingController _cantidadController;
  late TextEditingController _stockMinimoController;
  late TextEditingController _stockMaximoController;
  late TextEditingController _ubicacionController;
  late TextEditingController _loteController;
  late TextEditingController _ajusteCantidadController;
  late TextEditingController _costoUnitarioController;
  late TextEditingController _proveedorController;
  late TextEditingController _observacionesController;

  DateTime? _fechaAdquisicion;
  DateTime? _fechaVencimiento;

  // Para el ajuste de cantidad
  bool _modoAjuste = false;
  TipoAjuste _tipoAjuste = TipoAjuste.incrementar;
  EstadoEppModel? _estadoSeleccionado; // ✅ NUEVO

  @override
  void initState() {
    super.initState();

    // Inicializar con los valores actuales
    _cantidadController = TextEditingController(
      text: widget.inventario.cantidadActual.toString(),
    );
    _stockMinimoController = TextEditingController(
      text: widget.inventario.cantidadMinima.toString(),
    );
    _stockMaximoController = TextEditingController(
      text: widget.inventario.cantidadMaxima?.toString() ?? '',
    );
    _ubicacionController = TextEditingController(
      text: widget.inventario.ubicacionBodega ?? '',
    );
    _loteController = TextEditingController(text: widget.inventario.lote ?? '');
    _ajusteCantidadController = TextEditingController();
    _costoUnitarioController = TextEditingController(
      text: widget.inventario.costoUnitario?.toString() ?? '',
    );
    _proveedorController = TextEditingController(
      text: widget.inventario.proveedor ?? '',
    );
    _observacionesController = TextEditingController(
      text: widget.inventario.observaciones ?? '',
    );

    _fechaAdquisicion = widget.inventario.fechaAdquisicion;
    _fechaVencimiento = widget.inventario.fechaVencimiento;

    // ✅ NUEVO: Cargar estados y establecer el estado actual
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      await context.read<EstadoEppProvider>().cargarEstados();

      if (widget.inventario.estadoId != null) {
        final estadoProvider = context.read<EstadoEppProvider>();
        _estadoSeleccionado = estadoProvider.obtenerPorId(
          widget.inventario.estadoId!,
        );
        setState(() {});
      }
    });
  }

  @override
  void dispose() {
    _cantidadController.dispose();
    _stockMinimoController.dispose();
    _stockMaximoController.dispose();
    _ubicacionController.dispose();
    _loteController.dispose();
    _ajusteCantidadController.dispose();
    _costoUnitarioController.dispose();
    _proveedorController.dispose();
    _observacionesController.dispose();
    super.dispose();
  }

  void _aplicarAjuste() {
    if (_ajusteCantidadController.text.isEmpty) return;

    final ajuste = int.tryParse(_ajusteCantidadController.text) ?? 0;
    if (ajuste == 0) return;

    final cantidadActual = int.tryParse(_cantidadController.text) ?? 0;
    int nuevaCantidad;

    if (_tipoAjuste == TipoAjuste.incrementar) {
      nuevaCantidad = cantidadActual + ajuste;
    } else {
      nuevaCantidad = cantidadActual - ajuste;
      if (nuevaCantidad < 0) nuevaCantidad = 0;
    }

    setState(() {
      _cantidadController.text = nuevaCantidad.toString();
      _ajusteCantidadController.clear();
      _modoAjuste = false;
    });
  }

  Future<void> _handleSubmit() async {
    if (!_formKey.currentState!.validate()) return;

    // Validar que la cantidad no sea negativa
    final cantidad = int.tryParse(_cantidadController.text) ?? 0;
    if (cantidad < 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('La cantidad no puede ser negativa'),
          backgroundColor: AppColors.error,
        ),
      );
      return;
    }

    final provider = context.read<InventarioProvider>();

    final inventarioActualizado = InventarioCentralModel(
      inventarioCentralId: widget.inventario.inventarioCentralId,
      eppId: widget.inventario.eppId,
      estadoId:
          _estadoSeleccionado?.estadoId ??
          widget.inventario.estadoId, // ✅ NUEVO
      eppNombre: widget.inventario.eppNombre,
      eppCodigoIdentificacion: widget.inventario.eppCodigoIdentificacion,
      cantidadActual: int.parse(_cantidadController.text),
      cantidadMinima: int.parse(_stockMinimoController.text),
      cantidadMaxima: _stockMaximoController.text.isEmpty
          ? null
          : int.tryParse(_stockMaximoController.text),
      ubicacionBodega: _ubicacionController.text.trim().isEmpty
          ? null
          : _ubicacionController.text.trim(),
      lote: _loteController.text.trim().isEmpty
          ? null
          : _loteController.text.trim(),
      fechaAdquisicion: _fechaAdquisicion,
      fechaVencimiento: _fechaVencimiento,
      costoUnitario: _costoUnitarioController.text.isEmpty
          ? null
          : double.tryParse(_costoUnitarioController.text),
      proveedor: _proveedorController.text.trim().isEmpty
          ? null
          : _proveedorController.text.trim(),
      observaciones: _observacionesController.text.trim().isEmpty
          ? null
          : _observacionesController.text.trim(),
    );

    final success = await provider.actualizarInventario(
      widget.inventario.inventarioCentralId!,
      inventarioActualizado,
    );

    if (mounted) {
      if (success) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Row(
              children: [
                Icon(Icons.check_circle, color: Colors.white),
                SizedBox(width: 12),
                Text('Inventario actualizado exitosamente'),
              ],
            ),
            backgroundColor: AppColors.success,
          ),
        );
        Navigator.pop(context, true);
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Row(
              children: [
                const Icon(Icons.error, color: Colors.white),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    provider.errorMessage ?? 'Error al actualizar inventario',
                  ),
                ),
              ],
            ),
            backgroundColor: AppColors.error,
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Actualizar Inventario'),
        backgroundColor: AppColors.primary,
        foregroundColor: Colors.white,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Información del EPP
              Card(
                color: AppColors.info.withOpacity(0.1),
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Icon(
                            Icons.inventory_2,
                            color: AppColors.info,
                            size: 32,
                          ),
                          const SizedBox(width: 16),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  widget.inventario.eppNombre ?? 'EPP',
                                  style: const TextStyle(
                                    fontSize: 20,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  'Código: ${widget.inventario.eppCodigoIdentificacion ?? 'N/A'}',
                                  style: TextStyle(color: Colors.grey[700]),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      const Divider(),
                      const SizedBox(height: 12),
                      Row(
                        children: [
                          Expanded(
                            child: _buildInfoCard(
                              'Stock Actual',
                              widget.inventario.cantidadActual.toString(),
                              Icons.inventory,
                              _getStockColor(),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: _buildInfoCard(
                              'Estado',
                              widget.inventario.estadoStock,
                              Icons.info_outline,
                              _getStockColor(),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),

              const SizedBox(height: 24),

              // ✅ NUEVO: Selector de Estado
              Text(
                'Estado del EPP',
                style: Theme.of(
                  context,
                ).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 16),

              Consumer<EstadoEppProvider>(
                builder: (context, estadoProvider, _) {
                  if (estadoProvider.isLoading) {
                    return const Center(
                      child: Padding(
                        padding: EdgeInsets.all(16),
                        child: CircularProgressIndicator(),
                      ),
                    );
                  }

                  // Filtrar solo estados usables
                  final estadosUsables = estadoProvider.estadosUsables;

                  if (estadosUsables.isEmpty) {
                    return Card(
                      color: AppColors.warning.withOpacity(0.1),
                      child: const Padding(
                        padding: EdgeInsets.all(16),
                        child: Text(
                          'No hay estados disponibles.',
                          style: TextStyle(color: AppColors.warning),
                        ),
                      ),
                    );
                  }

                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Mostrar estado actual
                      if (widget.inventario.estadoNombre != null)
                        Container(
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: widget.inventario.estadoColor.withOpacity(
                              0.1,
                            ),
                            borderRadius: BorderRadius.circular(8),
                            border: Border.all(
                              color: widget.inventario.estadoColor.withOpacity(
                                0.3,
                              ),
                            ),
                          ),
                          child: Row(
                            children: [
                              Icon(
                                Icons.info_outline,
                                color: widget.inventario.estadoColor,
                                size: 20,
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      'Estado actual: ${widget.inventario.estadoNombre}',
                                      style: TextStyle(
                                        fontWeight: FontWeight.w600,
                                        color: widget.inventario.estadoColor,
                                      ),
                                    ),
                                    if (widget.inventario.estadoDescripcion !=
                                        null)
                                      Text(
                                        widget.inventario.estadoDescripcion!,
                                        style: TextStyle(
                                          fontSize: 12,
                                          color: Colors.grey[700],
                                        ),
                                      ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),

                      const SizedBox(height: 12),

                      // Selector de nuevo estado
                      DropdownButtonFormField<EstadoEppModel>(
                        value: _estadoSeleccionado,
                        decoration: InputDecoration(
                          labelText: 'Cambiar estado (opcional)',
                          hintText: 'Seleccione un nuevo estado',
                          prefixIcon: const Icon(Icons.label_outline),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                        items: estadosUsables.map((estado) {
                          return DropdownMenuItem(
                            value: estado,
                            child: Row(
                              children: [
                                Container(
                                  width: 16,
                                  height: 16,
                                  decoration: BoxDecoration(
                                    color: estado.color,
                                    shape: BoxShape.circle,
                                  ),
                                ),
                                const SizedBox(width: 12),
                                // SIMPLEMENTE QUITAMOS EL EXPANDED
                                Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Text(
                                      estado.nombre,
                                      style: const TextStyle(
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                    Text(
                                      estado.descripcion,
                                      style: TextStyle(
                                        fontSize: 11,
                                        color: Colors.grey[600],
                                      ),
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          );
                        }).toList(),
                        onChanged: (value) {
                          setState(() {
                            _estadoSeleccionado = value;
                          });
                        },
                      ),
                    ],
                  );
                },
              ),

              const SizedBox(height: 24),

              // Modo de edición: Ajuste rápido o Edición directa
              Row(
                children: [
                  Text(
                    'Modo de Actualización',
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const Spacer(),
                  Switch(
                    value: _modoAjuste,
                    onChanged: (value) {
                      setState(() {
                        _modoAjuste = value;
                        _ajusteCantidadController.clear();
                      });
                    },
                    activeColor: AppColors.primary,
                  ),
                  Text(
                    _modoAjuste ? 'Ajuste Rápido' : 'Edición Directa',
                    style: TextStyle(
                      color: _modoAjuste ? AppColors.primary : Colors.grey,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 16),

              // Sección de cantidad
              if (_modoAjuste) ...[
                Card(
                  elevation: 2,
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Ajuste de Cantidad',
                          style: Theme.of(context).textTheme.titleSmall
                              ?.copyWith(fontWeight: FontWeight.bold),
                        ),
                        const SizedBox(height: 16),
                        Row(
                          children: [
                            Expanded(
                              child: RadioListTile<TipoAjuste>(
                                title: const Text('Incrementar (+)'),
                                value: TipoAjuste.incrementar,
                                groupValue: _tipoAjuste,
                                onChanged: (value) {
                                  setState(() {
                                    _tipoAjuste = value!;
                                  });
                                },
                                activeColor: AppColors.success,
                              ),
                            ),
                            Expanded(
                              child: RadioListTile<TipoAjuste>(
                                title: const Text('Decrementar (-)'),
                                value: TipoAjuste.decrementar,
                                groupValue: _tipoAjuste,
                                onChanged: (value) {
                                  setState(() {
                                    _tipoAjuste = value!;
                                  });
                                },
                                activeColor: AppColors.error,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 16),
                        Row(
                          children: [
                            Expanded(
                              child: CustomTextField(
                                controller: _ajusteCantidadController,
                                label: 'Cantidad a ajustar',
                                hint: '10',
                                keyboardType: TextInputType.number,
                              ),
                            ),
                            const SizedBox(width: 16),
                            ElevatedButton.icon(
                              onPressed: _aplicarAjuste,
                              icon: Icon(
                                _tipoAjuste == TipoAjuste.incrementar
                                    ? Icons.add
                                    : Icons.remove,
                              ),
                              label: const Text('Aplicar'),
                              style: ElevatedButton.styleFrom(
                                backgroundColor:
                                    _tipoAjuste == TipoAjuste.incrementar
                                    ? AppColors.success
                                    : AppColors.error,
                                foregroundColor: Colors.white,
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 24,
                                  vertical: 16,
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 12),
                        Container(
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: AppColors.info.withOpacity(0.1),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Row(
                            children: [
                              const Icon(
                                Icons.info_outline,
                                color: AppColors.info,
                                size: 20,
                              ),
                              const SizedBox(width: 8),
                              Expanded(
                                child: Text(
                                  'Nueva cantidad: ${_cantidadController.text}',
                                  style: const TextStyle(
                                    fontWeight: FontWeight.w600,
                                    color: AppColors.info,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ] else ...[
                CustomTextField(
                  controller: _cantidadController,
                  label: 'Cantidad Disponible *',
                  hint: '100',
                  keyboardType: TextInputType.number,
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return 'Campo requerido';
                    }
                    if (int.tryParse(value) == null) {
                      return 'Debe ser un número';
                    }
                    return null;
                  },
                ),
              ],

              const SizedBox(height: 24),

              // Configuración de stock
              Text(
                'Configuración de Stock',
                style: Theme.of(
                  context,
                ).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 16),

              Row(
                children: [
                  Expanded(
                    child: CustomTextField(
                      controller: _stockMinimoController,
                      label: 'Stock Mínimo *',
                      hint: '20',
                      keyboardType: TextInputType.number,
                      validator: (value) {
                        if (value == null || value.isEmpty) {
                          return 'Campo requerido';
                        }
                        if (int.tryParse(value) == null) {
                          return 'Debe ser un número';
                        }
                        return null;
                      },
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: CustomTextField(
                      controller: _stockMaximoController,
                      label: 'Stock Máximo',
                      hint: '200',
                      keyboardType: TextInputType.number,
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 24),

              // Información Financiera
              Text(
                'Información Financiera',
                style: Theme.of(
                  context,
                ).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 16),

              Row(
                children: [
                  Expanded(
                    child: CustomTextField(
                      controller: _costoUnitarioController,
                      label: 'Costo Unitario',
                      hint: '45.50',
                      keyboardType: TextInputType.number,
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: CustomTextField(
                      controller: _proveedorController,
                      label: 'Proveedor',
                      hint: 'Proveedor EPP SAC',
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 24),

              // Ubicación y Trazabilidad
              Text(
                'Ubicación y Trazabilidad',
                style: Theme.of(
                  context,
                ).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 16),

              CustomTextField(
                controller: _ubicacionController,
                label: 'Ubicación en Bodega',
                hint: 'Estante A-3',
              ),

              const SizedBox(height: 16),

              CustomTextField(
                controller: _loteController,
                label: 'Lote',
                hint: 'LOTE-2025-001',
              ),

              const SizedBox(height: 24),

              // Fechas
              Text(
                'Fechas',
                style: Theme.of(
                  context,
                ).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 16),

              Row(
                children: [
                  Expanded(
                    child: _buildDatePicker(
                      'Fecha de Adquisición',
                      _fechaAdquisicion,
                      (date) {
                        setState(() {
                          _fechaAdquisicion = date;
                        });
                      },
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: _buildDatePicker(
                      'Fecha de Vencimiento',
                      _fechaVencimiento,
                      (date) {
                        setState(() {
                          _fechaVencimiento = date;
                        });
                      },
                      firstDate: DateTime.now(),
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 24),

              // Observaciones
              Text(
                'Observaciones',
                style: Theme.of(
                  context,
                ).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 16),

              TextField(
                controller: _observacionesController,
                decoration: InputDecoration(
                  labelText: 'Observaciones',
                  hintText: 'Notas adicionales...',
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                maxLines: 3, // ✅ Ahora funciona correctamente
              ),

              const SizedBox(height: 32),

              // Botones
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      onPressed: () => Navigator.pop(context),
                      style: OutlinedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(vertical: 16),
                        side: const BorderSide(color: AppColors.border),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      child: const Text('Cancelar'),
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    flex: 2,
                    child: Consumer<InventarioProvider>(
                      builder: (context, provider, _) {
                        return CustomButton(
                          text: provider.isLoading
                              ? 'Actualizando...'
                              : 'Guardar Cambios',
                          onPressed: provider.isLoading ? null : _handleSubmit,
                        );
                      },
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildInfoCard(
    String label,
    String value,
    IconData icon,
    Color color,
  ) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Column(
        children: [
          Icon(icon, color: color, size: 24),
          const SizedBox(height: 8),
          Text(
            value,
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: color,
            ),
          ),
          Text(
            label,
            style: TextStyle(fontSize: 12, color: Colors.grey[700]),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  Widget _buildDatePicker(
    String label,
    DateTime? fecha,
    Function(DateTime?) onChanged, {
    DateTime? firstDate,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: const TextStyle(fontWeight: FontWeight.w500)),
        const SizedBox(height: 8),
        InkWell(
          onTap: () async {
            final date = await showDatePicker(
              context: context,
              initialDate: fecha ?? DateTime.now(),
              firstDate: firstDate ?? DateTime(2020),
              lastDate: DateTime(2035),
            );
            if (date != null) {
              onChanged(date);
            }
          },
          child: Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              border: Border.all(color: AppColors.border),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  fecha == null
                      ? 'Seleccionar fecha'
                      : '${fecha.day}/${fecha.month}/${fecha.year}',
                ),
                const Icon(Icons.calendar_today, size: 20),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Color _getStockColor() {
    if (widget.inventario.bajoBajoStock) return AppColors.error;
    if (widget.inventario.medioBajoStock) return AppColors.warning;
    return AppColors.success;
  }
}

enum TipoAjuste { incrementar, decrementar }
