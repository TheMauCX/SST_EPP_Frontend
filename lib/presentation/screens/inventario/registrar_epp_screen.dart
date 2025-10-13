import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../core/constants/app_colors.dart';
import '../../../data/models/catalogo_epp_model.dart';
import '../../providers/inventario_provider.dart';
import '../../widgets/custom_text_field.dart';
import '../../widgets/custom_button.dart';

class RegistrarEppScreen extends StatefulWidget {
  const RegistrarEppScreen({Key? key}) : super(key: key);
  
  @override
  State<RegistrarEppScreen> createState() => _RegistrarEppScreenState();
}

class _RegistrarEppScreenState extends State<RegistrarEppScreen> {
  final _formKey = GlobalKey<FormState>();
  
  // Controllers para Catálogo EPP
  final _codigoController = TextEditingController();
  final _nombreController = TextEditingController();
  final _descripcionController = TextEditingController();
  final _marcaController = TextEditingController();
  final _modeloController = TextEditingController();
  final _tallaController = TextEditingController();
  final _colorController = TextEditingController();
  final _materialController = TextEditingController();
  final _normaCertificacionController = TextEditingController();
  final _vidaUtilController = TextEditingController();
  final _precioController = TextEditingController();
  
  TipoUso _tipoUso = TipoUso.DURADERO;
  
  @override
  void dispose() {
    _codigoController.dispose();
    _nombreController.dispose();
    _descripcionController.dispose();
    _marcaController.dispose();
    _modeloController.dispose();
    _tallaController.dispose();
    _colorController.dispose();
    _materialController.dispose();
    _normaCertificacionController.dispose();
    _vidaUtilController.dispose();
    _precioController.dispose();
    super.dispose();
  }
  
  Future<void> _handleSubmit() async {
    if (!_formKey.currentState!.validate()) return;
    
    final provider = context.read<InventarioProvider>();
    
    // Solo crear en catálogo EPP (sin inventario)
    final catalogo = CatalogoEppModel(
      codigoIdentificacion: _codigoController.text.trim(),
      nombreEpp: _nombreController.text.trim(),
      descripcion: _descripcionController.text.trim().isEmpty 
          ? null 
          : _descripcionController.text.trim(),
      tipoUso: _tipoUso,
      marca: _marcaController.text.trim().isEmpty 
          ? null 
          : _marcaController.text.trim(),
      modelo: _modeloController.text.trim().isEmpty 
          ? null 
          : _modeloController.text.trim(),
      talla: _tallaController.text.trim().isEmpty 
          ? null 
          : _tallaController.text.trim(),
      color: _colorController.text.trim().isEmpty 
          ? null 
          : _colorController.text.trim(),
      material: _materialController.text.trim().isEmpty 
          ? null 
          : _materialController.text.trim(),
      normaCertificacion: _normaCertificacionController.text.trim().isEmpty 
          ? null 
          : _normaCertificacionController.text.trim(),
      vidaUtilDias: _vidaUtilController.text.isEmpty 
          ? null 
          : int.tryParse(_vidaUtilController.text),
      precioUnitario: _precioController.text.isEmpty 
          ? null 
          : double.tryParse(_precioController.text),
    );
    
    final catalogoCreado = await provider.crearCatalogo(catalogo);
    
    if (mounted) {
      if (catalogoCreado) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('EPP agregado al catálogo exitosamente'),
            backgroundColor: AppColors.success,
          ),
        );
        Navigator.pop(context);
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(provider.errorMessage ?? 'Error al agregar EPP al catálogo'),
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
        title: const Text('Agregar EPP al Catálogo'),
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
              // Sección: Información del EPP
              Text(
                'Información del EPP',
                style: Theme.of(context).textTheme.titleLarge?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                'Este EPP estará disponible en el catálogo para ser agregado al inventario posteriormente.',
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  color: Colors.grey[600],
                ),
              ),
              const SizedBox(height: 16),
              
              Row(
                children: [
                  Expanded(
                    child: CustomTextField(
                      controller: _codigoController,
                      label: 'Código de Identificación *',
                      hint: 'EPP-001',
                      validator: (value) {
                        if (value == null || value.isEmpty) {
                          return 'Campo requerido';
                        }
                        return null;
                      },
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: CustomTextField(
                      controller: _nombreController,
                      label: 'Nombre del EPP *',
                      hint: 'Casco de Seguridad',
                      validator: (value) {
                        if (value == null || value.isEmpty) {
                          return 'Campo requerido';
                        }
                        return null;
                      },
                    ),
                  ),
                ],
              ),
              
              const SizedBox(height: 16),
              
              CustomTextField(
                controller: _descripcionController,
                label: 'Descripción',
                hint: 'Descripción detallada del EPP',
              ),
              
              const SizedBox(height: 16),
              
              // Tipo de uso
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Tipo de Uso *',
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      Expanded(
                        child: RadioListTile<TipoUso>(
                          title: const Text('Duradero'),
                          value: TipoUso.DURADERO,
                          groupValue: _tipoUso,
                          onChanged: (value) {
                            setState(() {
                              _tipoUso = value!;
                            });
                          },
                        ),
                      ),
                      Expanded(
                        child: RadioListTile<TipoUso>(
                          title: const Text('Consumible'),
                          value: TipoUso.CONSUMIBLE,
                          groupValue: _tipoUso,
                          onChanged: (value) {
                            setState(() {
                              _tipoUso = value!;
                            });
                          },
                        ),
                      ),
                    ],
                  ),
                ],
              ),
              
              const SizedBox(height: 16),
              
              Row(
                children: [
                  Expanded(
                    child: CustomTextField(
                      controller: _marcaController,
                      label: 'Marca',
                      hint: '3M',
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: CustomTextField(
                      controller: _modeloController,
                      label: 'Modelo',
                      hint: 'H-700',
                    ),
                  ),
                ],
              ),
              
              const SizedBox(height: 16),
              
              Row(
                children: [
                  Expanded(
                    child: CustomTextField(
                      controller: _tallaController,
                      label: 'Talla',
                      hint: 'M',
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: CustomTextField(
                      controller: _colorController,
                      label: 'Color',
                      hint: 'Amarillo',
                    ),
                  ),
                ],
              ),
              
              const SizedBox(height: 16),
              
              Row(
                children: [
                  Expanded(
                    child: CustomTextField(
                      controller: _materialController,
                      label: 'Material',
                      hint: 'Polietileno',
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: CustomTextField(
                      controller: _normaCertificacionController,
                      label: 'Norma de Certificación',
                      hint: 'ANSI Z89.1',
                    ),
                  ),
                ],
              ),
              
              const SizedBox(height: 16),
              
              Row(
                children: [
                  Expanded(
                    child: CustomTextField(
                      controller: _vidaUtilController,
                      label: 'Vida Útil (días)',
                      hint: '365',
                      keyboardType: TextInputType.number,
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: CustomTextField(
                      controller: _precioController,
                      label: 'Precio Unitario',
                      hint: '50.00',
                      keyboardType: TextInputType.number,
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
                      text: 'Agregar al Catálogo',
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
}