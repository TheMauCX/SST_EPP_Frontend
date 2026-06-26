// ============================================================
// registrar_trabajador_dialog.dart  —  Sprint 6
// CAMBIO: acepta un TrabajadorModel opcional (trabajadorAEditar).
//   Si se pasa, los campos se autorrellenan con sus datos actuales
//   y el título cambia a "Editar Trabajador".
//   Al guardar en modo edición llama a PUT /api/v1/trabajadores/{id}.
// ============================================================

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/utils/validators.dart';
import '../../../../data/models/trabajador_model.dart';
import '../../../providers/trabajador_provider.dart';
import '../../../providers/areas_provider.dart';
import '../../../widgets/custom_text_field.dart';
import '../../../widgets/custom_button.dart';

class RegistrarTrabajadorDialog extends StatefulWidget {
  final int? areaId; // null = global, no null = desde un área específica
  final TrabajadorModel? trabajadorAEditar; // null = crear, no null = editar

  const RegistrarTrabajadorDialog({
    super.key,
    this.areaId,
    this.trabajadorAEditar,
  });

  @override
  State<RegistrarTrabajadorDialog> createState() =>
      _RegistrarTrabajadorDialogState();
}

class _RegistrarTrabajadorDialogState
    extends State<RegistrarTrabajadorDialog> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _dniCtrl;
  late final TextEditingController _nombresCtrl;
  late final TextEditingController _apellidosCtrl;
  late final TextEditingController _cargoCtrl;
  late final TextEditingController _telefonoCtrl;
  late final TextEditingController _emailCtrl;
  DateTime? _fechaIngreso;
  int? _selectedAreaId;

  bool get _esEdicion => widget.trabajadorAEditar != null;

  @override
  void initState() {
    super.initState();
    final t = widget.trabajadorAEditar;
    _selectedAreaId = widget.areaId ?? t?.areaId;

    // Si es edición, pre-rellenar con los datos existentes
    _dniCtrl = TextEditingController(text: t?.dni ?? '');
    _nombresCtrl = TextEditingController(text: t?.nombres ?? '');
    _apellidosCtrl = TextEditingController(text: t?.apellidos ?? '');
    _cargoCtrl = TextEditingController(text: t?.cargo ?? '');
    _telefonoCtrl = TextEditingController(text: t?.telefono ?? '');
    _emailCtrl = TextEditingController(text: t?.email ?? '');

    // Parsear fecha de ingreso si existe
    if (t?.fechaIngreso != null) {
      try {
        _fechaIngreso = DateTime.parse(t!.fechaIngreso!);
      } catch (_) {
        _fechaIngreso = DateTime.now();
      }
    } else {
      _fechaIngreso = _esEdicion ? null : DateTime.now();
    }
  }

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
    if (_selectedAreaId == null) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
        content: Text('Debe seleccionar un área.'),
        backgroundColor: Colors.red,
      ));
      return;
    }

    final provider = context.read<TrabajadorProvider>();
    bool ok;

    if (_esEdicion) {
      ok = await provider.actualizarTrabajador(
        id: widget.trabajadorAEditar!.trabajadorId,
        nombres: _nombresCtrl.text.trim(),
        apellidos: _apellidosCtrl.text.trim(),
        areaId: _selectedAreaId!,
        cargo: _cargoCtrl.text.trim(),
        telefono: _telefonoCtrl.text.trim(),
        email: _emailCtrl.text.trim(),
        fechaIngreso: _fechaIngreso,
      );
    } else {
      ok = await provider.crearTrabajador(
        dni: _dniCtrl.text.trim(),
        nombres: _nombresCtrl.text.trim(),
        apellidos: _apellidosCtrl.text.trim(),
        areaId: _selectedAreaId!,
        cargo: _cargoCtrl.text.trim(),
        telefono: _telefonoCtrl.text.trim(),
        email: _emailCtrl.text.trim(),
        fechaIngreso: _fechaIngreso,
      );
    }

    if (!mounted) return;

    if (ok) {
      Navigator.pop(context, true);
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
        content: Text(
          _esEdicion
              ? 'Trabajador actualizado correctamente'
              : provider.successMessage ?? 'Trabajador registrado',
        ),
        backgroundColor: AppColors.success,
        behavior: SnackBarBehavior.floating,
      ));
    } else {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
        content: Text(provider.errorMessage ?? 'Error al guardar'),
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
                Row(children: [
                  Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: (_esEdicion ? AppColors.warning : AppColors.info)
                          .withOpacity(0.1),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Icon(
                      _esEdicion ? Icons.edit : Icons.person_add,
                      color: _esEdicion ? AppColors.warning : AppColors.info,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Text(
                    _esEdicion ? 'Editar Trabajador' : 'Agregar Nuevo Trabajador',
                    style: const TextStyle(
                        fontSize: 20, fontWeight: FontWeight.bold),
                  ),
                ]),
                const SizedBox(height: 8),
                Text(
                  _esEdicion
                      ? 'Modifica los datos del trabajador.'
                      : 'Se generará automáticamente un código QR para el photocheck.',
                  style: TextStyle(fontSize: 13, color: Colors.grey[600]),
                ),
                const Divider(height: 24),

                // DNI (solo en creación) + fecha
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: _esEdicion
                          // En edición: DNI no editable, solo informativo
                          ? Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text('DNI',
                                    style: Theme.of(context)
                                        .textTheme
                                        .bodyMedium
                                        ?.copyWith(
                                            fontWeight: FontWeight.w500)),
                                const SizedBox(height: 8),
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                      horizontal: 12, vertical: 16),
                                  decoration: BoxDecoration(
                                    color: Colors.grey[100],
                                    borderRadius: BorderRadius.circular(12),
                                    border: Border.all(
                                        color: AppColors.border),
                                  ),
                                  child: Row(children: [
                                    const Icon(Icons.badge_outlined,
                                        size: 18, color: Colors.grey),
                                    const SizedBox(width: 10),
                                    Text(_dniCtrl.text,
                                        style: const TextStyle(fontSize: 15)),
                                  ]),
                                ),
                              ],
                            )
                          : CustomTextField(
                              controller: _dniCtrl,
                              label: 'DNI *',
                              hint: '8 dígitos',
                              keyboardType: TextInputType.number,
                              prefixIcon:
                                  const Icon(Icons.badge_outlined),
                              validator: Validators.dni,
                            ),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: _DatePicker(
                        label: 'Fecha de Ingreso',
                        value: _fechaIngreso,
                        onChanged: (d) =>
                            setState(() => _fechaIngreso = d),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                
                if (widget.areaId == null) ...[
                  // Selector de Área si se llamó desde Mantenimiento
                  Consumer<AreasProvider>(
                    builder: (_, areasProv, __) {
                      return DropdownButtonFormField<int>(
                        value: _selectedAreaId,
                        decoration: const InputDecoration(
                          labelText: 'Área Asignada *',
                          prefixIcon: Icon(Icons.business),
                        ),
                        items: areasProv.areas.map((a) {
                          return DropdownMenuItem<int>(
                            value: a.areaId,
                            child: Text(a.nombreArea),
                          );
                        }).toList(),
                        onChanged: (val) {
                          setState(() {
                            _selectedAreaId = val;
                          });
                        },
                        validator: (val) => val == null ? 'Seleccione un área' : null,
                      );
                    },
                  ),
                  const SizedBox(height: 16),
                ],

                // Nombres y apellidos
                Row(children: [
                  Expanded(
                    child: CustomTextField(
                      controller: _nombresCtrl,
                      label: 'Nombres *',
                      prefixIcon: const Icon(Icons.person_outline),
                      validator: (v) => Validators.required(v, 'Nombres'),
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
                ]),
                const SizedBox(height: 16),

                // Cargo
                CustomTextField(
                  controller: _cargoCtrl,
                  label: 'Cargo / Puesto',
                  prefixIcon: const Icon(Icons.work_outline),
                ),
                const SizedBox(height: 16),

                // Teléfono y email
                Row(children: [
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
                ]),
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
                        text: _esEdicion ? 'Actualizar' : 'Registrar',
                        icon: Icon(
                            _esEdicion ? Icons.save : Icons.save_alt),
                        isLoading: p.isProcessing,
                        onPressed: _submit,
                        fullWidth: false,
                        backgroundColor: _esEdicion
                            ? AppColors.warning
                            : AppColors.primary,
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

// ── Selector de fecha ─────────────────────────────────────────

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
            child: Row(children: [
              const Icon(Icons.calendar_today_outlined,
                  color: Colors.grey, size: 18),
              const SizedBox(width: 10),
              Text(
                value == null
                    ? 'Seleccionar'
                    : '${value!.day}/${value!.month}/${value!.year}',
                style: const TextStyle(fontSize: 15),
              ),
            ]),
          ),
        ),
      ],
    );
  }
}