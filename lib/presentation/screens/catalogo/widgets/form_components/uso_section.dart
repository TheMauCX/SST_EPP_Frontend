import 'package:flutter/material.dart';
import '../../../../widgets/custom_text_field.dart';

class UsoSection extends StatelessWidget {
  final String tipoUso;
  final ValueChanged<String> onTipoUsoChanged;
  
  final TextEditingController caracteristicasCtrl;
  final TextEditingController usoFabCtrl;
  final TextEditingController usoOpCtrl;
  final TextEditingController mantCtrl;
  final TextEditingController almCtrl;
  final TextEditingController cambioCtrl;
  
  final bool isMobile;

  const UsoSection({
    super.key,
    required this.tipoUso,
    required this.onTipoUsoChanged,
    required this.caracteristicasCtrl,
    required this.usoFabCtrl,
    required this.usoOpCtrl,
    required this.mantCtrl,
    required this.almCtrl,
    required this.cambioCtrl,
    required this.isMobile,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        DropdownButtonFormField<String>(
          value: tipoUso,
          decoration: const InputDecoration(
            labelText: 'Tipo de Uso',
            border: OutlineInputBorder(),
          ),
          items: const [
            DropdownMenuItem(value: 'DURADERO', child: Text('DURADERO')),
            DropdownMenuItem(value: 'CONSUMIBLE', child: Text('CONSUMIBLE')),
          ],
          onChanged: (v) {
            if (v != null) onTipoUsoChanged(v);
          },
        ),
        const SizedBox(height: 14),

        Row(children: [
          Icon(Icons.build_circle_outlined, size: 16, color: Colors.grey[600]),
          const SizedBox(width: 6),
          const Text('Características y Uso',
              style: TextStyle(fontWeight: FontWeight.w600, fontSize: 13)),
        ]),
        const SizedBox(height: 8),

        ..._camposTecnicos(),
      ],
    );
  }

  List<Widget> _camposTecnicos() {
    final campos = [
      (caracteristicasCtrl, 'Características', false),
      (usoFabCtrl, 'Vida útil (fabricante)', false),
      (usoOpCtrl, 'Vida útil (operación)', false),
      (mantCtrl, 'Condiciones de mantenimiento', false),
      (almCtrl, 'Condiciones de almacenamiento', false),
      (cambioCtrl, 'Condiciones cambio prematuro', false),
    ];

    if (isMobile) {
      return campos
          .map((c) => Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: CustomTextField(
                  controller: c.$1,
                  label: c.$2,
                ),
              ))
          .toList();
    }

    final widgets = <Widget>[];
    for (var i = 0; i < campos.length; i += 2) {
      final right = i + 1 < campos.length ? campos[i + 1] : null;
      widgets.add(Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: CustomTextField(
              controller: campos[i].$1,
              label: campos[i].$2,
            ),
          ),
          if (right != null) ...[
            const SizedBox(width: 12),
            Expanded(
              child: CustomTextField(
                controller: right.$1,
                label: right.$2,
              ),
            ),
          ],
        ],
      ));
      widgets.add(const SizedBox(height: 10));
    }
    return widgets;
  }
}
