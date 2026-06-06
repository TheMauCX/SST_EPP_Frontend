// ============================================================
// registrar_trabajador_dialog.dart  —  Sprint 4
// Usa TrabajadorProvider actualizado con TrabajadorModel.
// Muestra el código QR generado automáticamente al crear.
// ============================================================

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
  State<RegistrarTrabajadorDialog> createState() =>
      _RegistrarTrabajadorDialogState();
}

class _RegistrarTrabajadorDialogState
    extends State<RegistrarTrabajadorDialog> {
  final _formKey = GlobalKey<FormState>();
  final _dniCtrl = TextEditingController();
  final _nombresCtrl = TextEditingController();
  final _apellidosCtrl = TextEditingController();
  final _cargoCtrl = TextEditingController();
  final _telefonoCtrl = TextEditingController();
  final _emailCtrl = TextEditingController();
  DateTime? _fechaIngreso = DateTime.now();

  @override
  void dispose() {
    _dniCtrl.dispose();
    _nombresCtrl.dispose();
    _apellidosCtrl.dispose();
    _cargoCtrl.dispose();
    _telefonoCtrl.dispose();
    _emailCtrl.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;

    final provider = context.read<TrabajadorProvider>();
    final ok = await provider.crearTrabajador(
      dni: _dniCtrl.text.trim(),
      nombres: _nombresCtrl.text.trim(),
      apellidos: _apellidosCtrl.text.trim(),
      areaId: widget.areaId,
      cargo: _cargoCtrl.text.trim(),
      telefono: _telefonoCtrl.text.trim(),
      email: _emailCtrl.text.trim(),
      fechaIngreso: _fechaIngreso,
    );

    if (!mounted) return;

    if (ok) {
      final creado = provider.ultimoCreado;
      Navigator.pop(context, true);
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
        content: Text(
          creado != null
              ? '${creado.nombreCompleto} registrado · QR: ${creado.codigoQrPhotocheck ?? "generado"}'
              : provider.successMessage ?? 'Trabajador registrado',
        ),
        backgroundColor: AppColors.success,
        behavior: SnackBarBehavior.floating,
      ));
    } else {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
        content: Text(provider.errorMessage ?? 'Error al registrar'),
        backgroundColor: AppColors.error,
        behavior: SnackBarBehavior.floating,
      ));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      shape:
          RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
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
                // Encabezado
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: AppColors.info.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: const Icon(Icons.person_add,
                          color: AppColors.info),
                    ),
                    const SizedBox(width: 12),
                    const Text(
                      'Agregar Nuevo Trabajador',
                      style: TextStyle(
                          fontSize: 20, fontWeight: FontWeight.bold),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Text(
                  'Se generará automáticamente un código QR para el photocheck.',
                  style:
                      TextStyle(fontSize: 13, color: Colors.grey[600]),
                ),
                const Divider(height: 24),

                // DNI y fecha
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: CustomTextField(
                        controller: _dniCtrl,
                        label: 'DNI *',
                        hint: '8 dígitos',
                        keyboardType: TextInputType.number,
                        prefixIcon: const Icon(Icons.badge_outlined),
                        validator: Validators.dni,
                      ),
                    ),
                    const SizedBox(width: 16),
                    Expanded(child: _DatePicker(
                      label: 'Fecha de Ingreso',
                      value: _fechaIngreso,
                      onChanged: (d) => setState(() => _fechaIngreso = d),
                    )),
                  ],
                ),
                const SizedBox(height: 16),

                // Nombres y apellidos
                Row(
                  children: [
                    Expanded(
                      child: CustomTextField(
                        controller: _nombresCtrl,
                        label: 'Nombres *',
                        prefixIcon: const Icon(Icons.person_outline),
                        validator: (v) =>
                            Validators.required(v, 'Nombres'),
                      ),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: CustomTextField(
                        controller: _apellidosCtrl,
                        label: 'Apellidos *',
                        prefixIcon: const Icon(Icons.person_outline),
                        validator: (v) =>
                            Validators.required(v, 'Apellidos'),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),

                // Cargo
                CustomTextField(
                  controller: _cargoCtrl,
                  label: 'Cargo / Puesto',
                  prefixIcon: const Icon(Icons.work_outline),
                ),
                const SizedBox(height: 16),

                // Teléfono y email
                Row(
                  children: [
                    Expanded(
                      child: CustomTextField(
                        controller: _telefonoCtrl,
                        label: 'Teléfono',
                        keyboardType: TextInputType.phone,
                        prefixIcon: const Icon(Icons.phone_outlined),
                      ),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: CustomTextField(
                        controller: _emailCtrl,
                        label: 'Email',
                        keyboardType: TextInputType.emailAddress,
                        prefixIcon: const Icon(Icons.email_outlined),
                        validator: (v) {
                          if (v == null || v.isEmpty) return null;
                          return Validators.email(v);
                        },
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 32),

                // Botones
                Row(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    TextButton(
                      onPressed: () => Navigator.pop(context),
                      child: const Text('Cancelar'),
                    ),
                    const SizedBox(width: 12),
                    Consumer<TrabajadorProvider>(
                      builder: (_, p, __) => CustomButton(
                        text: 'Registrar',
                        icon: const Icon(Icons.save_alt),
                        isLoading: p.isProcessing,
                        onPressed: _submit,
                        fullWidth: false,
                        backgroundColor: AppColors.primary,
                      ),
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
}

// ── Widget selector de fecha reutilizable ────────────────────

class _DatePicker extends StatelessWidget {
  final String label;
  final DateTime? value;
  final ValueChanged<DateTime?> onChanged;

  const _DatePicker(
      {required this.label,
      required this.value,
      required this.onChanged});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label,
            style: Theme.of(context)
                .textTheme
                .bodyMedium
                ?.copyWith(fontWeight: FontWeight.w500)),
        const SizedBox(height: 8),
        InkWell(
          onTap: () async {
            final d = await showDatePicker(
              context: context,
              initialDate: value ?? DateTime.now(),
              firstDate: DateTime(2000),
              lastDate: DateTime.now(),
            );
            if (d != null) onChanged(d);
          },
          child: Container(
            padding: const EdgeInsets.symmetric(
                horizontal: 12, vertical: 16),
            decoration: BoxDecoration(
              border: Border.all(color: AppColors.border),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Row(
              children: [
                const Icon(Icons.calendar_today_outlined,
                    color: Colors.grey, size: 18),
                const SizedBox(width: 10),
                Text(
                  value == null
                      ? 'Seleccionar'
                      : '${value!.day}/${value!.month}/${value!.year}',
                  style: const TextStyle(fontSize: 15),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
