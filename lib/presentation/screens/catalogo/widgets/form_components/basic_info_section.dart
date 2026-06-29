import 'package:flutter/material.dart';
import '../../../../widgets/custom_text_field.dart';

class BasicInfoSection extends StatelessWidget {
  final TextEditingController nombreCtrl;
  final TextEditingController fabricanteCtrl;
  final TextEditingController colorCtrl;
  final TextEditingController cantMinCtrl;
  final TextEditingController cantMaxCtrl;

  const BasicInfoSection({
    super.key,
    required this.nombreCtrl,
    required this.fabricanteCtrl,
    required this.colorCtrl,
    required this.cantMinCtrl,
    required this.cantMaxCtrl,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Solo nombre es OBLIGATORIO
        CustomTextField(
          controller: nombreCtrl,
          label: 'Nombre del EPP *',
          validator: (v) =>
              (v == null || v.trim().isEmpty) ? 'El nombre es obligatorio' : null,
        ),
        const SizedBox(height: 10),
        
        // Fabricante: opcional
        CustomTextField(
          controller: fabricanteCtrl,
          label: 'Fabricante (opcional)',
        ),
        const SizedBox(height: 16),

        // ── Color ────────────────────────────────────
        CustomTextField(
          controller: colorCtrl,
          label: 'Color (opcional)',
          hint: 'Ej: Naranja fluorescente',
          prefixIcon: const Icon(Icons.palette_outlined),
        ),
        const SizedBox(height: 14),

        // ── Umbrales de stock ────────────────────────
        Row(children: [
          Icon(Icons.inventory_outlined, size: 16, color: Colors.grey[600]),
          const SizedBox(width: 6),
          const Text('Umbrales de stock',
              style: TextStyle(fontWeight: FontWeight.w600, fontSize: 13)),
          const SizedBox(width: 5),
          Text('(alertas de stock bajo)',
              style: TextStyle(fontSize: 11, color: Colors.grey[500])),
        ]),
        const SizedBox(height: 8),
        Row(
          children: [
            Expanded(
              child: TextFormField(
                controller: cantMinCtrl,
                decoration: const InputDecoration(
                  labelText: 'Cantidad mínima',
                  hintText: 'Ej: 10',
                  border: OutlineInputBorder(),
                  prefixIcon: Icon(Icons.remove_circle_outline, color: Colors.orange),
                ),
                keyboardType: TextInputType.number,
                validator: (v) {
                  if (v != null && v.isNotEmpty) {
                    if (int.tryParse(v) == null) return 'Número inválido';
                    if (int.parse(v) < 0) return 'Debe ser ≥ 0';
                  }
                  return null;
                },
              ),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: TextFormField(
                controller: cantMaxCtrl,
                decoration: const InputDecoration(
                  labelText: 'Cantidad máxima',
                  hintText: 'Ej: 100',
                  border: OutlineInputBorder(),
                  prefixIcon: Icon(Icons.add_circle_outline, color: Colors.green),
                ),
                keyboardType: TextInputType.number,
                validator: (v) {
                  if (v != null && v.isNotEmpty) {
                    if (int.tryParse(v) == null) return 'Número inválido';
                    if (int.parse(v) < 0) return 'Debe ser ≥ 0';
                  }
                  return null;
                },
              ),
            ),
          ],
        ),
      ],
    );
  }
}
