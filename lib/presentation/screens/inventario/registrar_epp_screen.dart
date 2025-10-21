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
  final _observacionesController = TextEditingController();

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
    _observacionesController.dispose();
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
              // ... (Banner informativo de rol no cambia)

              const SizedBox(height: 24),

              Text(
                'Información del EPP',
                style: Theme.of(context).textTheme.titleLarge?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
              ),
              const SizedBox(height: 16),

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

              // ... (Tipo de Uso y Nivel de Protección no cambian)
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
                          onChanged: (value) => setState(() => _tipoUso = value!),
                        ),
                      ),
                      Expanded(
                        child: RadioListTile<TipoUso>(
                          title: const Text('Consumible'),
                          value: TipoUso.CONSUMIBLE,
                          groupValue: _tipoUso,
                          onChanged: (value) => setState(() => _tipoUso = value!),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
              const SizedBox(height: 16),
              DropdownButtonFormField<String>(
                value: _nivelProteccion,
                decoration: InputDecoration(
                    labelText: 'Nivel de Protección *',
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(12))),
                items: ['BAJO', 'MEDIO', 'ALTO']
                    .map((label) => DropdownMenuItem(
                          child: Text(label),
                          value: label,
                        ))
                    .toList(),
                onChanged: (value) => setState(() => _nivelProteccion = value),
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
              TextField(
                controller: _observacionesController,
                decoration: InputDecoration(
                  labelText: 'Observaciones',
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                maxLines: 3,
              ),

              const SizedBox(height: 32),

              // ... (Botones de Cancelar y Agregar no cambian)
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      onPressed: () => Navigator.pop(context),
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
}

