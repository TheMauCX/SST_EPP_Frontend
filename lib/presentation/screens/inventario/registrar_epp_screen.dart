import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/utils/role_helper.dart';
import '../../../data/models/catalogo_epp_model.dart';
import '../../providers/inventario_provider.dart';
import '../../providers/auth_provider.dart';
import '../../widgets/custom_text_field.dart';
import '../../widgets/custom_button.dart';

class RegistrarEppScreen extends StatefulWidget {
  const RegistrarEppScreen({Key? key}) : super(key: key);

  @override
  State<RegistrarEppScreen> createState() => _RegistrarEppScreenState();
}

class _RegistrarEppScreenState extends State<RegistrarEppScreen> {
  final _formKey = GlobalKey<FormState>();

  // Controllers
  final _codigoController = TextEditingController();
  final _nombreController = TextEditingController();
  final _especificacionesController = TextEditingController();
  final _marcaController = TextEditingController();
  final _tallasController = TextEditingController();
  final _vidaUtilMesesController = TextEditingController();
  // ELIMINADO: _observacionesController

  TipoUso _tipoUso = TipoUso.DURADERO;
  String? _nivelProteccion = 'BAJO';
  String? _unidadMedida = 'UNI';

  @override
  void initState() {
    super.initState();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      final authProvider = context.read<AuthProvider>();
      final userRole = RoleHelper.obtenerRolPrimario(authProvider.user?.roles);

      if (!RoleHelper.puedeCrearEliminarCatalogo(userRole)) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Row(
              children: [
                Icon(Icons.error, color: Colors.white),
                SizedBox(width: 12),
                Expanded(
                  child: Text('No tienes permisos para crear EPPs en el catálogo.'),
                ),
              ],
            ),
            backgroundColor: AppColors.error,
            duration: Duration(seconds: 4),
          ),
        );
        Navigator.pop(context);
      }
    });
  }

  @override
  void dispose() {
    _codigoController.dispose();
    _nombreController.dispose();
    _especificacionesController.dispose();
    _marcaController.dispose();
    _tallasController.dispose();
    _vidaUtilMesesController.dispose();
    // ELIMINADO: _observacionesController.dispose();
    super.dispose();
  }

  Future<void> _handleSubmit() async {
    if (!_formKey.currentState!.validate()) return;

    final provider = context.read<InventarioProvider>();

    final catalogo = CatalogoEppModel(
      codigoIdentificacion: _codigoController.text.trim(),
      nombreEpp: _nombreController.text.trim(),
      especificacionesTecnicas: _especificacionesController.text.trim().isEmpty
          ? null
          : _especificacionesController.text.trim(),
      tipoUso: _tipoUso,
      marca: _marcaController.text.trim().isEmpty
          ? null
          : _marcaController.text.trim(),
      tallas: _tallasController.text.trim().isEmpty
          ? null
          : _tallasController.text.trim(),
      vidaUtilMeses: _vidaUtilMesesController.text.isEmpty
          ? null
          : int.tryParse(_vidaUtilMesesController.text),
      nivelProteccion: _nivelProteccion,
      unidadMedida: _unidadMedida,
      // ELIMINADO: El campo observaciones ya no se envía
    );

    final catalogoCreado = await provider.crearCatalogo(catalogo);

    if (mounted) {
      if (catalogoCreado) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Row(
              children: [
                Icon(Icons.check_circle, color: Colors.white),
                SizedBox(width: 12),
                Text('EPP agregado al catálogo exitosamente'),
              ],
            ),
            backgroundColor: AppColors.success,
          ),
        );
        Navigator.pop(context);
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Row(
              children: [
                const Icon(Icons.error, color: Colors.white),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    provider.errorMessage ?? 'Error al agregar EPP al catálogo',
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
            

              Row(
                children: [
                  Expanded(
                    child: CustomTextField(
                      controller: _codigoController,
                      label: 'Código de Identificación *',
                      validator: (value) => value == null || value.isEmpty ? 'Campo requerido' : null,
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: CustomTextField(
                      controller: _nombreController,
                      label: 'Nombre del EPP *',
                      validator: (value) => value == null || value.isEmpty ? 'Campo requerido' : null,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              CustomTextField(
                controller: _especificacionesController,
                label: 'Especificaciones Técnicas',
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
                          subtitle: const Text(
                            'Uso prolongado',
                            style: TextStyle(fontSize: 11),
                          ),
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
                          subtitle: const Text(
                            'Uso único o limitado',
                            style: TextStyle(fontSize: 11),
                          ),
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

              // Nivel de Protección
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Nivel de Protección *',
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  const SizedBox(height: 8),
                  DropdownButtonFormField<String>(
                    value: _nivelProteccion,
                    decoration: InputDecoration(
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                      prefixIcon: const Icon(Icons.security),
                      contentPadding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 16,
                      ),
                    ),
                    items: const [
                      DropdownMenuItem(
                        value: 'BAJO',
                        child: Row(
                          children: [
                            Icon(Icons.shield, color: Colors.green, size: 20),
                            SizedBox(width: 12),
                            Text('Bajo'),
                          ],
                        ),
                      ),
                      DropdownMenuItem(
                        value: 'MEDIO',
                        child: Row(
                          children: [
                            Icon(Icons.shield, color: Colors.orange, size: 20),
                            SizedBox(width: 12),
                            Text('Medio'),
                          ],
                        ),
                      ),
                      DropdownMenuItem(
                        value: 'ALTO',
                        child: Row(
                          children: [
                            Icon(Icons.shield, color: Colors.red, size: 20),
                            SizedBox(width: 12),
                            Text('Alto'),
                          ],
                        ),
                      ),
                    ],
                    onChanged: (value) {
                      setState(() {
                        _nivelProteccion = value;
                      });
                    },
                    validator: (value) {
                      if (value == null || value.isEmpty) {
                        return 'Debe seleccionar un nivel de protección';
                      }
                      return null;
                    },
                  ),
                ],
              ),

              const SizedBox(height: 16),
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: CustomTextField(
                      controller: _marcaController,
                      label: 'Marca',
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: DropdownButtonFormField<String>(
                      value: _unidadMedida,
                      decoration: InputDecoration(
                        labelText: 'Unidad de Medida',
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      items: ['UNI', 'PAR', 'CAJA', 'SET', 'KIT']
                          .map((label) => DropdownMenuItem(
                                child: Text(label),
                                value: label,
                              ))
                          .toList(),
                      onChanged: (value) => setState(() => _unidadMedida = value),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  Expanded(
                    child: CustomTextField(
                      controller: _tallasController,
                      label: 'Tallas Disponibles',
                      hint: 'S, M, L, XL',
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: CustomTextField(
                      controller: _vidaUtilMesesController,
                      label: 'Vida Útil (meses)',
                      keyboardType: TextInputType.number,
                    ),
                  ),
                ],
              ),
              
              const SizedBox(height: 16),

              // ELIMINADO: El campo de texto de observaciones ya no está aquí.
              
              const SizedBox(height: 24),
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: AppColors.info.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: AppColors.info.withOpacity(0.3)),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                   children: [
                    const Row(
                      children: [
                        Icon(Icons.info_outline, color: AppColors.info, size: 20),
                        SizedBox(width: 8),
                        Text(
                          'Información Importante',
                          style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    _buildInfoPoint('Los campos marcados con * son obligatorios.'),
                    _buildInfoPoint('El código de identificación debe ser único.'),
                  ],
                ),
              ),
              const SizedBox(height: 32),
              
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      onPressed: () => Navigator.pop(context),
                      style: OutlinedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(vertical: 16),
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
                          text: provider.isLoading ? 'Agregando...' : 'Agregar al Catálogo',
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
  
    Widget _buildInfoPoint(String text) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Icon(Icons.check_circle, color: AppColors.info, size: 16),
          const SizedBox(width: 8),
          Expanded(child: Text(text, style: const TextStyle(fontSize: 13))),
        ],
      ),
    );
  }
}