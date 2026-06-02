import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../providers/areas_provider.dart';
import '../../../widgets/custom_text_field.dart';
import '../../../widgets/custom_button.dart';
/*
class RegistrarAreaDialog extends StatefulWidget {
  const RegistrarAreaDialog({super.key});

  @override
  State<RegistrarAreaDialog> createState() => _RegistrarAreaDialogState();
}

class _RegistrarAreaDialogState extends State<RegistrarAreaDialog> {
  final _formKey = GlobalKey<FormState>();
  final _nombreController = TextEditingController();
  final _codigoController = TextEditingController();
  final _ubicacionController = TextEditingController();
  final _descripcionController = TextEditingController();

  @override
  void dispose() {
    _nombreController.dispose();
    _codigoController.dispose();
    _ubicacionController.dispose();
    _descripcionController.dispose();
    super.dispose();
  }

  Future<void> _handleSubmit() async {
    if (!_formKey.currentState!.validate()) return;

    final provider = context.read<AreasProvider>();
    
    final success = await provider.crearArea(
      nombre: _nombreController.text.trim(),
      codigo: _codigoController.text.trim(),
      ubicacion: _ubicacionController.text.trim(),
      descripcion: _descripcionController.text.trim(),
    );

    if (!mounted) return;

    if (success) {
      Navigator.pop(context); // Cerrar diálogo
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Row(
            children: [
              const Icon(Icons.check_circle, color: Colors.white),
              const SizedBox(width: 12),
              Expanded(child: Text(provider.successMessage ?? 'Área creada')),
            ],
          ),
          backgroundColor: AppColors.success,
          behavior: SnackBarBehavior.floating,
        ),
      );
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Row(
            children: [
              const Icon(Icons.error_outline, color: Colors.white),
              const SizedBox(width: 12),
              Expanded(child: Text(provider.errorMessage ?? 'Error al crear área')),
            ],
          ),
          backgroundColor: AppColors.error,
          behavior: SnackBarBehavior.floating,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Container(
        constraints: const BoxConstraints(maxWidth: 500),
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
                        color: AppColors.primary.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: const Icon(Icons.business, color: AppColors.primary),
                    ),
                    const SizedBox(width: 12),
                    const Text(
                      'Registrar Nueva Área',
                      style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                    ),
                  ],
                ),
                const SizedBox(height: 24),
                
                CustomTextField(
                  controller: _nombreController,
                  label: 'Nombre del Área *',
                  hint: 'Ej. Mantenimiento Mecánico',
                  prefixIcon: const Icon(Icons.label_outline),
                  validator: (value) {
                    if (value == null || value.trim().isEmpty) return 'El nombre es obligatorio';
                    if (value.length > 100) return 'Máximo 100 caracteres';
                    return null;
                  },
                ),
                const SizedBox(height: 16),
                
                CustomTextField(
                  controller: _codigoController,
                  label: 'Código Interno *',
                  hint: 'Ej. MANT-M-001',
                  prefixIcon: const Icon(Icons.qr_code),
                  validator: (value) {
                    if (value == null || value.trim().isEmpty) return 'El código es obligatorio';
                    if (value.length > 20) return 'Máximo 20 caracteres';
                    return null;
                  },
                ),
                const SizedBox(height: 16),

                CustomTextField(
                  controller: _ubicacionController,
                  label: 'Ubicación Física *',
                  hint: 'Ej. Nave Industrial 2',
                  prefixIcon: const Icon(Icons.location_on_outlined),
                  validator: (value) {
                    if (value == null || value.trim().isEmpty) return 'La ubicación es obligatoria';
                    if (value.length > 200) return 'Máximo 200 caracteres';
                    return null;
                  },
                ),
                const SizedBox(height: 16),

                TextFormField(
                  controller: _descripcionController,
                  decoration: const InputDecoration(
                    labelText: 'Descripción (Opcional)',
                    hintText: 'Breve descripción de las actividades del área',
                    border: OutlineInputBorder(),
                    prefixIcon: Icon(Icons.description_outlined),
                  ),
                  maxLines: 3,
                  validator: (value) {
                    if (value != null && value.length > 500) return 'Máximo 500 caracteres';
                    return null;
                  },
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
                    Consumer<AreasProvider>(
                      builder: (context, provider, _) {
                        return CustomButton(
                          text: 'Registrar Área',
                          icon: const Icon(Icons.save),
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
}
*/