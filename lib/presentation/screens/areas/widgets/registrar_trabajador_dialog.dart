import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/utils/validators.dart';
import '../../../providers/trabajador_provider.dart';
import '../../../widgets/custom_text_field.dart';
import '../../../widgets/custom_button.dart';

class RegistrarTrabajadorDialog extends StatefulWidget {
  final int areaId;
  const RegistrarTrabajadorDialog({super.key, required this.areaId});

  @override
  State<RegistrarTrabajadorDialog> createState() => _RegistrarTrabajadorDialogState();
}

class _RegistrarTrabajadorDialogState extends State<RegistrarTrabajadorDialog> {
  final _formKey = GlobalKey<FormState>();
  final _dniController = TextEditingController();
  final _nombresController = TextEditingController();
  final _apellidosController = TextEditingController();
  final _cargoController = TextEditingController();
  final _telefonoController = TextEditingController();
  final _emailController = TextEditingController();
  DateTime? _fechaIngreso = DateTime.now();

  @override
  void dispose() {
    _dniController.dispose();
    _nombresController.dispose();
    _apellidosController.dispose();
    _cargoController.dispose();
    _telefonoController.dispose();
    _emailController.dispose();
    super.dispose();
  }

  Future<void> _handleSubmit() async {
    if (!_formKey.currentState!.validate()) return;

    final provider = context.read<TrabajadorProvider>();
    
    final success = await provider.crearTrabajador(
      dni: _dniController.text.trim(),
      nombres: _nombresController.text.trim(),
      apellidos: _apellidosController.text.trim(),
      areaId: widget.areaId,
      cargo: _cargoController.text.trim(),
      telefono: _telefonoController.text.trim(),
      email: _emailController.text.trim(),
      fechaIngreso: _fechaIngreso,
    );

    if (!mounted) return;

    if (success) {
      Navigator.pop(context, true); // Retorna true al cerrar si fue exitoso
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(provider.successMessage ?? 'Trabajador registrado'),
          backgroundColor: AppColors.success,
        ),
      );
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(provider.errorMessage ?? 'Error al registrar'),
          backgroundColor: AppColors.error,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Container(
        constraints: const BoxConstraints(maxWidth: 600),
        padding: const EdgeInsets.all(24),
        child: Form(
          key: _formKey,
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: AppColors.info.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: const Icon(Icons.person_add, color: AppColors.info),
                    ),
                    const SizedBox(width: 12),
                    const Text(
                      'Agregar Nuevo Trabajador',
                      style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                    ),
                  ],
                ),
                const SizedBox(height: 24),

                // DNI y Fecha Ingreso
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: CustomTextField(
                        controller: _dniController,
                        label: 'DNI *',
                        hint: '8 dígitos',
                        keyboardType: TextInputType.number,
                        prefixIcon: const Icon(Icons.badge_outlined),
                        validator: Validators.dni,
                      ),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: _buildDatePicker(context),
                    ),
                  ],
                ),
                const SizedBox(height: 16),

                // Nombres y Apellidos
                Row(
                  children: [
                    Expanded(
                      child: CustomTextField(
                        controller: _nombresController,
                        label: 'Nombres *',
                        prefixIcon: const Icon(Icons.person_outline),
                        validator: (v) => Validators.required(v, 'Nombres'),
                      ),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: CustomTextField(
                        controller: _apellidosController,
                        label: 'Apellidos *',
                        prefixIcon: const Icon(Icons.person_outline),
                        validator: (v) => Validators.required(v, 'Apellidos'),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),

                CustomTextField(
                  controller: _cargoController,
                  label: 'Cargo / Puesto',
                  prefixIcon: const Icon(Icons.work_outline),
                ),
                const SizedBox(height: 16),

                // Contacto
                Row(
                  children: [
                    Expanded(
                      child: CustomTextField(
                        controller: _telefonoController,
                        label: 'Teléfono',
                        keyboardType: TextInputType.phone,
                        prefixIcon: const Icon(Icons.phone_outlined),
                      ),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: CustomTextField(
                        controller: _emailController,
                        label: 'Email',
                        keyboardType: TextInputType.emailAddress,
                        prefixIcon: const Icon(Icons.email_outlined),
                        validator: (v) {
                          if (v == null || v.isEmpty) return null; // Opcional
                          return Validators.email(v);
                        },
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 32),

                Row(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    TextButton(
                      onPressed: () => Navigator.pop(context),
                      child: const Text('Cancelar'),
                    ),
                    const SizedBox(width: 12),
                    Consumer<TrabajadorProvider>(
                      builder: (context, provider, _) {
                        return CustomButton(
                          text: 'Registrar',
                          icon: const Icon(Icons.save_alt),
                          isLoading: provider.isProcessing,
                          onPressed: _handleSubmit,
                          fullWidth: false,
                          backgroundColor: AppColors.primary,
                        );
                      },
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildDatePicker(BuildContext context) {
    return Column(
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
              firstDate: DateTime(2000),
              lastDate: DateTime.now(),
            );
            if (date != null) {
              setState(() => _fechaIngreso = date);
            }
          },
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 16),
            decoration: BoxDecoration(
              border: Border.all(color: AppColors.border),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Row(
              children: [
                const Icon(Icons.calendar_today_outlined, color: Colors.grey),
                const SizedBox(width: 12),
                Text(
                  _fechaIngreso == null
                      ? 'Seleccionar fecha'
                      : '${_fechaIngreso!.day}/${_fechaIngreso!.month}/${_fechaIngreso!.year}',
                  style: const TextStyle(fontSize: 16),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}