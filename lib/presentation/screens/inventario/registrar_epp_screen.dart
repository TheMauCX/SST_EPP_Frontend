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

  // Controllers para Catálogo EPP (actualizados según backend)
  final _codigoController = TextEditingController();
  final _nombreController = TextEditingController();
  final _descripcionController = TextEditingController();
  final _categoriaController = TextEditingController(); // ✅ NUEVO
  final _marcaController = TextEditingController();
  final _tallasController = TextEditingController(); // ✅ CAMBIADO (plural)
  final _normasSeguridadController = TextEditingController(); // ✅ NUEVO
  final _vidaUtilController = TextEditingController();
  final _observacionesController = TextEditingController(); // ✅ NUEVO

  TipoUso _tipoUso = TipoUso.DURADERO;
  String? _nivelProteccion = 'BAJO'; // ✅ NUEVO
  String? _unidadMedida = 'UNI'; // ✅ CAMBIADO a Dropdown

  @override
  void initState() {
    super.initState();

    // ✅ VERIFICAR PERMISOS AL INICIAR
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
                  child: Text('No tienes permisos para crear EPPs en el catálogo. Solo ADMINISTRADORES pueden realizar esta acción.'),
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
    _descripcionController.dispose();
    _categoriaController.dispose();
    _marcaController.dispose();
    _tallasController.dispose();
    _normasSeguridadController.dispose();
    _vidaUtilController.dispose();
    // El controller de unidad de medida se ha eliminado
    _observacionesController.dispose();
    super.dispose();
  }

  Future<void> _handleSubmit() async {
    if (!_formKey.currentState!.validate()) return;

    final provider = context.read<InventarioProvider>();

    // Crear modelo según estructura del backend
    final catalogo = CatalogoEppModel(
      codigoIdentificacion: _codigoController.text.trim(),
      nombreEpp: _nombreController.text.trim(),
      descripcion: _descripcionController.text.trim().isEmpty
          ? null
          : _descripcionController.text.trim(),
      categoria: _categoriaController.text.trim().isEmpty
          ? null
          : _categoriaController.text.trim(),
      tipoUso: _tipoUso,
      marca: _marcaController.text.trim().isEmpty
          ? null
          : _marcaController.text.trim(),
      tallas: _tallasController.text.trim().isEmpty
          ? null
          : _tallasController.text.trim(),
      normasSeguridad: _normasSeguridadController.text.trim().isEmpty
          ? null
          : _normasSeguridadController.text.trim(),
      vidaUtilDias: _vidaUtilController.text.isEmpty
          ? null
          : int.tryParse(_vidaUtilController.text),
      nivelProteccion: _nivelProteccion,
      unidadMedida: _unidadMedida, // ✅ ACTUALIZADO para usar la variable de estado
      observaciones: _observacionesController.text.trim().isEmpty
          ? null
          : _observacionesController.text.trim(),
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
        actions: [
          // ✅ MOSTRAR ICONO DE ADMIN
          Consumer<AuthProvider>(
            builder: (context, authProvider, _) {
              if (authProvider.user?.isAdmin ?? false) {
                return Padding(
                  padding: const EdgeInsets.only(right: 16),
                  child: Center(
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 6,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.white.withOpacity(0.2),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: const Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(Icons.admin_panel_settings, size: 16),
                          SizedBox(width: 4),
                          Text('Admin', style: TextStyle(fontSize: 12)),
                        ],
                      ),
                    ),
                  ),
                );
              }
              return const SizedBox.shrink();
            },
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // ✅ BANNER INFORMATIVO DE ROL
              Consumer<AuthProvider>(
                builder: (context, authProvider, _) {
                  return Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors: [
                          AppColors.primary.withOpacity(0.1),
                          AppColors.primary.withOpacity(0.05),
                        ],
                      ),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                        color: AppColors.primary.withOpacity(0.3),
                      ),
                    ),
                    child: Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.all(10),
                          decoration: BoxDecoration(
                            color: AppColors.primary.withOpacity(0.2),
                            shape: BoxShape.circle,
                          ),
                          child: const Icon(
                            Icons.admin_panel_settings,
                            color: AppColors.primary,
                            size: 24,
                          ),
                        ),
                        const SizedBox(width: 16),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Creando como ${authProvider.user?.displayRole ?? "Administrador"}',
                                style: const TextStyle(
                                  fontWeight: FontWeight.bold,
                                  fontSize: 15,
                                ),
                              ),
                              const SizedBox(height: 4),
                              const Text(
                                'Solo ADMINISTRADORES pueden agregar EPPs al catálogo',
                                style: TextStyle(
                                  fontSize: 12,
                                  color: Colors.black54,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  );
                },
              ),

              const SizedBox(height: 24),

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
                      hint: 'CASCO-001',
                      validator: (value) {
                        if (value == null || value.isEmpty) {
                          return 'Campo requerido';
                        }
                        if (value.length < 3) {
                          return 'Mínimo 3 caracteres';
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
                        if (value.length < 3) {
                          return 'Mínimo 3 caracteres';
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

              // ✅ NUEVO: Categoría
              CustomTextField(
                controller: _categoriaController,
                label: 'Categoría',
                hint: 'Protección de Cabeza',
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

              // ✅ NUEVO: Nivel de Protección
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
                      hint: '3M',
                    ),
                  ),
                  const SizedBox(width: 16),
                  // ✅ WIDGET ACTUALIZADO
                  Expanded(
                    child: DropdownButtonFormField<String>(
                      value: _unidadMedida,
                      decoration: InputDecoration(
                        labelText: 'Unidad de Medida',
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                        prefixIcon: const Icon(Icons.widgets_outlined),
                      ),
                      items: [
                        'UNI', 'PAR', 'CAJA', 'SET', 'KIT', 'ROLLO', 
                        'PAQUETE', 'METRO', 'LITRO'
                      ].map((String value) {
                        return DropdownMenuItem<String>(
                          value: value,
                          child: Text(value),
                        );
                      }).toList(),
                      onChanged: (value) {
                        setState(() {
                          _unidadMedida = value;
                        });
                      },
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
                      controller: _vidaUtilController,
                      label: 'Vida Útil (días)',
                      hint: '365',
                      keyboardType: TextInputType.number,
                      validator: (value) {
                        if (value != null && value.isNotEmpty) {
                          if (int.tryParse(value) == null) {
                            return 'Debe ser un número';
                          }
                          if (int.parse(value) <= 0) {
                            return 'Debe ser mayor a 0';
                          }
                        }
                        return null;
                      },
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 16),

              // ✅ NUEVO: Normas de Seguridad
              CustomTextField(
                controller: _normasSeguridadController,
                label: 'Normas de Seguridad',
                hint: 'ANSI Z89.1, EN 397',
              ),

              const SizedBox(height: 16),

              // ✅ NUEVO: Observaciones
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Observaciones',
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  const SizedBox(height: 8),
                  TextField(
                    controller: _observacionesController,
                    decoration: InputDecoration(
                      hintText: 'Notas adicionales del EPP...',
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                      contentPadding: const EdgeInsets.all(16),
                    ),
                    maxLines: 3,
                    maxLength: 500,
                  ),
                ],
              ),

              const SizedBox(height: 24),

              // ✅ INFORMACIÓN ADICIONAL
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: AppColors.info.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color: AppColors.info.withOpacity(0.3),
                  ),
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
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 14,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    _buildInfoPoint('Los campos marcados con * son obligatorios'),
                    _buildInfoPoint('El código de identificación debe ser único'),
                    _buildInfoPoint('Este EPP estará disponible para agregarse al inventario'),
                    _buildInfoPoint('Puedes editar esta información posteriormente'),
                  ],
                ),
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
                              ? 'Agregando...'
                              : 'Agregar al Catálogo',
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
          const Icon(
            Icons.check_circle,
            color: AppColors.info,
            size: 16,
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              text,
              style: const TextStyle(fontSize: 13),
            ),
          ),
        ],
      ),
    );
  }
}
