import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/utils/role_helper.dart';
import '../../../data/models/catalogo_epp_model.dart';
import '../../../data/models/inventario_central_model.dart';
import '../../../data/models/estado_epp_model.dart'; // ✅ NUEVO
import '../../providers/inventario_provider.dart';
import '../../providers/auth_provider.dart';
import '../../providers/estado_epp_provider.dart'; // ✅ NUEVO
import '../../widgets/custom_text_field.dart';
import '../../widgets/custom_button.dart';

class RegistrarInventarioScreen extends StatefulWidget {
  const RegistrarInventarioScreen({Key? key}) : super(key: key);

  @override
  State<RegistrarInventarioScreen> createState() =>
      _RegistrarInventarioScreenState();
}

class _RegistrarInventarioScreenState extends State<RegistrarInventarioScreen> {
  final _formKey = GlobalKey<FormState>();

  // Controllers
  final _cantidadController = TextEditingController();
  final _stockMinimoController = TextEditingController();
  final _stockMaximoController = TextEditingController();
  final _ubicacionController = TextEditingController();
  final _loteController = TextEditingController();
  final _costoUnitarioController = TextEditingController();
  final _proveedorController = TextEditingController();
  final _observacionesController = TextEditingController();

  CatalogoEppModel? _catalogoSeleccionado;
  EstadoEppModel? _estadoSeleccionado; // ✅ NUEVO
  DateTime? _fechaAdquisicion = DateTime.now();
  DateTime? _fechaVencimiento;

  @override
  void initState() {
    super.initState();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      final authProvider = context.read<AuthProvider>();
      final userRole = RoleHelper.obtenerRolPrimario(authProvider.user?.roles);

      if (!RoleHelper.puedeAgregarInventario(userRole)) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('No tienes permisos para agregar al inventario'),
            backgroundColor: AppColors.error,
          ),
        );
        Navigator.pop(context);
        return;
      }

      context.read<InventarioProvider>().cargarCatalogos();
      context.read<EstadoEppProvider>().cargarEstados(); // ✅ NUEVO
    });
  }

  @override
  void dispose() {
    _cantidadController.dispose();
    _stockMinimoController.dispose();
    _stockMaximoController.dispose();
    _ubicacionController.dispose();
    _loteController.dispose();
    _costoUnitarioController.dispose();
    _proveedorController.dispose();
    _observacionesController.dispose();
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

    // ✅ NUEVO: Validar estado
    if (_estadoSeleccionado == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Debe seleccionar un estado para el EPP'),
          backgroundColor: AppColors.error,
        ),
      );
      return;
    }

    if (_catalogoSeleccionado!.catalogoEppId == null ||
        _catalogoSeleccionado!.catalogoEppId! <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'El EPP seleccionado no tiene ID válido (ID: ${_catalogoSeleccionado!.catalogoEppId})',
          ),
          backgroundColor: AppColors.error,
        ),
      );
      return;
    }

    final provider = context.read<InventarioProvider>();

    final inventario = InventarioCentralModel(
      eppId: _catalogoSeleccionado!.catalogoEppId!,
      estadoId: _estadoSeleccionado!.estadoId, // ✅ NUEVO
      eppNombre: _catalogoSeleccionado!.nombreEpp,
      eppCodigoIdentificacion: _catalogoSeleccionado!.codigoIdentificacion,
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

    final success = await provider.registrarInventario(inventario);

    if (mounted) {
      if (success) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Row(
              children: [
                Icon(Icons.check_circle, color: Colors.white),
                SizedBox(width: 12),
                Text('Inventario registrado exitosamente'),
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
                    provider.errorMessage ?? 'Error al registrar inventario',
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
              Consumer<AuthProvider>(
                builder: (context, authProvider, _) {
                  return Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: AppColors.info.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(
                        color: AppColors.info.withOpacity(0.3),
                      ),
                    ),
                    child: Row(
                      children: [
                        const Icon(
                          Icons.info_outline,
                          color: AppColors.info,
                          size: 20,
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Text(
                            'Registrando como: ${authProvider.user?.displayRole ?? "Usuario"}',
                            style: const TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ),
                      ],
                    ),
                  );
                },
              ),

              const SizedBox(height: 24),

              Text(
                'Agregar EPP al Inventario Central',
                style: Theme.of(
                  context,
                ).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 24),

              // Selector de EPP
              Text(
                'EPP del Catálogo *',
                style: Theme.of(
                  context,
                ).textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.w500),
              ),
              const SizedBox(height: 8),
              Consumer<InventarioProvider>(
                builder: (context, provider, _) {
                  if (provider.isLoading) {
                    return const Center(child: CircularProgressIndicator());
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
                            Consumer<AuthProvider>(
                              builder: (context, authProvider, _) {
                                final userRole = RoleHelper.obtenerRolPrimario(
                                  authProvider.user?.roles,
                                );

                                if (!RoleHelper.puedeCrearEliminarCatalogo(
                                  userRole,
                                )) {
                                  return const Text(
                                    'Contacta al administrador para crear EPPs en el catálogo.',
                                    style: TextStyle(fontSize: 12),
                                    textAlign: TextAlign.center,
                                  );
                                }

                                return TextButton(
                                  onPressed: () {
                                    Navigator.pushNamed(
                                      context,
                                      '/registrar-epp',
                                    );
                                  },
                                  child: const Text('Crear EPP en Catálogo'),
                                );
                              },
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

              // ✅ NUEVO: Selector de Estado
              Text(
                'Estado del EPP *',
                style: Theme.of(
                  context,
                ).textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.w500),
              ),
              const SizedBox(height: 8),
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

                  // Filtrar solo estados usables (NUEVO y USADO)
                  final estadosUsables = estadoProvider.estadosUsables;

                  if (estadosUsables.isEmpty) {
                    return Card(
                      color: AppColors.warning.withOpacity(0.1),
                      child: const Padding(
                        padding: EdgeInsets.all(16),
                        child: Text(
                          'No hay estados disponibles. Contacta al administrador.',
                          style: TextStyle(color: AppColors.warning),
                        ),
                      ),
                    );
                  }

                  return DropdownButtonFormField<EstadoEppModel>(
                    value: _estadoSeleccionado,
                    decoration: InputDecoration(
                      hintText: 'Seleccione el estado',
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
                    validator: (value) {
                      if (value == null) {
                        return 'Debe seleccionar un estado';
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
                          style: Theme.of(context).textTheme.titleSmall
                              ?.copyWith(fontWeight: FontWeight.bold),
                        ),
                        const SizedBox(height: 12),
                        _buildInfoRow(
                          'Nombre',
                          _catalogoSeleccionado!.nombreEpp,
                        ),
                        _buildInfoRow(
                          'Código',
                          _catalogoSeleccionado!.codigoIdentificacion,
                        ),
                        _buildInfoRow(
                          'Tipo',
                          _catalogoSeleccionado!.tipoUso.name,
                        ),
                        if (_catalogoSeleccionado!.marca != null)
                          _buildInfoRow('Marca', _catalogoSeleccionado!.marca!),
                        if (_catalogoSeleccionado!.categoria != null)
                          _buildInfoRow(
                            'Categoría',
                            _catalogoSeleccionado!.categoria!,
                          ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 24),
              ],

              // Cantidades
              Text(
                'Cantidades de Stock',
                style: Theme.of(
                  context,
                ).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold),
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

              // Ubicación y Lote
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
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Fecha de Adquisición',
                          style: Theme.of(context).textTheme.bodyMedium
                              ?.copyWith(fontWeight: FontWeight.w500),
                        ),
                        const SizedBox(height: 8),
                        InkWell(
                          onTap: () async {
                            final date = await showDatePicker(
                              context: context,
                              initialDate: _fechaAdquisicion ?? DateTime.now(),
                              firstDate: DateTime(2020),
                              lastDate: DateTime(2030),
                            );
                            if (date != null) {
                              setState(() {
                                _fechaAdquisicion = date;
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
                                  _fechaAdquisicion == null
                                      ? 'Seleccionar fecha'
                                      : '${_fechaAdquisicion!.day}/${_fechaAdquisicion!.month}/${_fechaAdquisicion!.year}',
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
                          style: Theme.of(context).textTheme.bodyMedium
                              ?.copyWith(fontWeight: FontWeight.w500),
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
                  hintText: 'Notas adicionales sobre el inventario...',
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                maxLines: 3,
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
                              ? 'Registrando...'
                              : 'Registrar Inventario',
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

  Widget _buildInfoRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        children: [
          SizedBox(
            width: 80,
            child: Text(
              '$label:',
              style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 13),
            ),
          ),
          Expanded(child: Text(value, style: const TextStyle(fontSize: 13))),
        ],
      ),
    );
  }
}
