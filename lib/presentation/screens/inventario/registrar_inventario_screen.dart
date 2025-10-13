import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../core/constants/app_colors.dart';
import '../../../data/models/catalogo_epp_model.dart';
import '../../../data/models/inventario_central_model.dart';
import '../../providers/inventario_provider.dart';
import '../../widgets/custom_text_field.dart';
import '../../widgets/custom_button.dart';

class RegistrarInventarioScreen extends StatefulWidget {
  const RegistrarInventarioScreen({Key? key}) : super(key: key);
  
  @override
  State<RegistrarInventarioScreen> createState() => _RegistrarInventarioScreenState();
}

class _RegistrarInventarioScreenState extends State<RegistrarInventarioScreen> {
  final _formKey = GlobalKey<FormState>();
  
  // Controllers
  final _cantidadController = TextEditingController();
  final _stockMinimoController = TextEditingController();
  final _stockMaximoController = TextEditingController();
  final _ubicacionController = TextEditingController();
  final _loteController = TextEditingController();
  
  CatalogoEppModel? _catalogoSeleccionado;
  DateTime? _fechaIngreso = DateTime.now();
  DateTime? _fechaVencimiento;
  
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<InventarioProvider>().cargarCatalogos();
    });
  }
  
  @override
  void dispose() {
    _cantidadController.dispose();
    _stockMinimoController.dispose();
    _stockMaximoController.dispose();
    _ubicacionController.dispose();
    _loteController.dispose();
    super.dispose();
  }
  
  Future<void> _handleSubmit() async {
    if (!_formKey.currentState!.validate()) return;
    
    if (_catalogoSeleccionado == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Debe seleccionar un EPP del catálogo'),
          backgroundColor: AppColors.error,
        ),
      );
      return;
    }
    
    if (_catalogoSeleccionado!.catalogoEppId == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('El EPP seleccionado no tiene ID válido'),
          backgroundColor: AppColors.error,
        ),
      );
      return;
    }
    
    final provider = context.read<InventarioProvider>();
    
    final inventario = InventarioCentralModel(
      catalogoEppId: _catalogoSeleccionado!.catalogoEppId!,
      cantidadDisponible: int.parse(_cantidadController.text),
      stockMinimo: int.parse(_stockMinimoController.text),
      stockMaximo: _stockMaximoController.text.isEmpty 
          ? null 
          : int.tryParse(_stockMaximoController.text),
      ubicacionAlmacen: _ubicacionController.text.trim().isEmpty 
          ? null 
          : _ubicacionController.text.trim(),
      lote: _loteController.text.trim().isEmpty 
          ? null 
          : _loteController.text.trim(),
      fechaIngreso: _fechaIngreso,
      fechaVencimiento: _fechaVencimiento,
    );
    
    final success = await provider.registrarInventario(inventario);
    
    if (mounted) {
      if (success) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Inventario registrado exitosamente'),
            backgroundColor: AppColors.success,
          ),
        );
        Navigator.pop(context);
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              provider.errorMessage ?? 'Error al registrar inventario',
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
        title: const Text('Registrar Inventario'),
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
              Text(
                'Agregar EPP al Inventario Central',
                style: Theme.of(context).textTheme.titleLarge?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 24),
              
              // Selector de EPP del catálogo
              Text(
                'EPP del Catálogo *',
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  fontWeight: FontWeight.w500,
                ),
              ),
              const SizedBox(height: 8),
              Consumer<InventarioProvider>(
                builder: (context, provider, _) {
                  if (provider.isLoading) {
                    return const Center(
                      child: CircularProgressIndicator(),
                    );
                  }
                  
                  if (provider.catalogos.isEmpty) {
                    return Card(
                      child: Padding(
                        padding: const EdgeInsets.all(16),
                        child: Column(
                          children: [
                            const Text(
                              'No hay EPPs en el catálogo.',
                              style: TextStyle(color: AppColors.error),
                            ),
                            const SizedBox(height: 8),
                            TextButton(
                              onPressed: () {
                                // TODO: Navegar a crear catálogo
                              },
                              child: const Text('Crear EPP en Catálogo'),
                            ),
                          ],
                        ),
                      ),
                    );
                  }
                  
                  return DropdownButtonFormField<CatalogoEppModel>(
                    value: _catalogoSeleccionado,
                    decoration: InputDecoration(
                      hintText: 'Seleccione un EPP',
                      prefixIcon: const Icon(Icons.inventory_2_outlined),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    items: provider.catalogos.map((catalogo) {
                      return DropdownMenuItem(
                        value: catalogo,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              catalogo.nombreEpp,
                              style: const TextStyle(
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            Text(
                              'Código: ${catalogo.codigoIdentificacion} | ${catalogo.tipoUso.name}',
                              style: TextStyle(
                                fontSize: 12,
                                color: Colors.grey[600],
                              ),
                            ),
                          ],
                        ),
                      );
                    }).toList(),
                    onChanged: (value) {
                      setState(() {
                        _catalogoSeleccionado = value;
                      });
                    },
                    validator: (value) {
                      if (value == null) {
                        return 'Debe seleccionar un EPP';
                      }
                      return null;
                    },
                  );
                },
              ),
              
              const SizedBox(height: 24),
              
              // Información del EPP seleccionado
              if (_catalogoSeleccionado != null) ...[
                Card(
                  color: AppColors.primary.withOpacity(0.05),
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Información del EPP',
                          style: Theme.of(context).textTheme.titleSmall?.copyWith(
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 12),
                        _buildInfoRow('Nombre', _catalogoSeleccionado!.nombreEpp),
                        _buildInfoRow('Código', _catalogoSeleccionado!.codigoIdentificacion),
                        _buildInfoRow('Tipo', _catalogoSeleccionado!.tipoUso.name),
                        if (_catalogoSeleccionado!.marca != null)
                          _buildInfoRow('Marca', _catalogoSeleccionado!.marca!),
                        if (_catalogoSeleccionado!.modelo != null)
                          _buildInfoRow('Modelo', _catalogoSeleccionado!.modelo!),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 24),
              ],
              
              // Cantidades
              Text(
                'Cantidades de Stock',
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 16),
              
              Row(
                children: [
                  Expanded(
                    child: CustomTextField(
                      controller: _cantidadController,
                      label: 'Cantidad Inicial *',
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
                  ),
                  const SizedBox(width: 16),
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
                ],
              ),
              
              const SizedBox(height: 16),
              
              CustomTextField(
                controller: _stockMaximoController,
                label: 'Stock Máximo',
                hint: '200',
                keyboardType: TextInputType.number,
              ),
              
              const SizedBox(height: 24),
              
              // Ubicación y Lote
              Text(
                'Ubicación y Trazabilidad',
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 16),
              
              CustomTextField(
                controller: _ubicacionController,
                label: 'Ubicación en Almacén',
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
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 16),
              
              Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Fecha de Ingreso',
                          style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                        const SizedBox(height: 8),
                        InkWell(
                          onTap: () async {
                            final date = await showDatePicker(
                              context: context,
                              initialDate: _fechaIngreso ?? DateTime.now(),
                              firstDate: DateTime(2020),
                              lastDate: DateTime(2030),
                            );
                            if (date != null) {
                              setState(() {
                                _fechaIngreso = date;
                              });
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
                                  _fechaIngreso == null
                                      ? 'Seleccionar fecha'
                                      : '${_fechaIngreso!.day}/${_fechaIngreso!.month}/${_fechaIngreso!.year}',
                                ),
                                const Icon(Icons.calendar_today),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Fecha de Vencimiento',
                          style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                        const SizedBox(height: 8),
                        InkWell(
                          onTap: () async {
                            final date = await showDatePicker(
                              context: context,
                              initialDate: DateTime.now(),
                              firstDate: DateTime.now(),
                              lastDate: DateTime(2035),
                            );
                            if (date != null) {
                              setState(() {
                                _fechaVencimiento = date;
                              });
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
                                  _fechaVencimiento == null
                                      ? 'Seleccionar fecha'
                                      : '${_fechaVencimiento!.day}/${_fechaVencimiento!.month}/${_fechaVencimiento!.year}',
                                ),
                                const Icon(Icons.calendar_today),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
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
                    child: CustomButton(
                      text: 'Registrar Inventario',
                      onPressed: _handleSubmit,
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
  
  Widget _buildInfoRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        children: [
          SizedBox(
            width: 80,
            child: Text(
              '$label:',
              style: const TextStyle(
                fontWeight: FontWeight.w600,
                fontSize: 13,
              ),
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: const TextStyle(fontSize: 13),
            ),
          ),
        ],
      ),
    );
  }
}