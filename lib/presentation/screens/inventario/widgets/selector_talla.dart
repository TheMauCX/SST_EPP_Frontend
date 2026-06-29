import 'package:flutter/material.dart';
import '../../../../data/models/catalogo_epp_model.dart';

class SelectorTalla extends StatelessWidget {
  final List<CatalogoTalla> tallas;
  final CatalogoTalla? tallaSeleccionada;
  final ValueChanged<CatalogoTalla?> onSeleccionar;

  const SelectorTalla({
    super.key,
    required this.tallas,
    required this.tallaSeleccionada,
    required this.onSeleccionar,
  });

  @override
  Widget build(BuildContext context) {
    final ordenadas = [...tallas]
      ..sort((a, b) => (a.ordenVisualizacion ?? 99)
          .compareTo(b.ordenVisualizacion ?? 99));

    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.indigo.withOpacity(0.04),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(
          color: tallaSeleccionada == null
              ? Colors.red.withOpacity(0.4)
              : Colors.indigo.withOpacity(0.3),
          width: 1.5,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(children: [
            const Icon(Icons.straighten_outlined,
                size: 16, color: Colors.indigo),
            const SizedBox(width: 6),
            const Text('Talla *',
                style: TextStyle(
                    fontWeight: FontWeight.w600,
                    fontSize: 13,
                    color: Colors.indigo)),
            const SizedBox(width: 6),
            if (tallaSeleccionada == null)
              const Text('(obligatorio)',
                  style: TextStyle(fontSize: 11, color: Colors.red))
            else
              Text('— ${tallaSeleccionada!.nombre} ✓',
                  style: const TextStyle(
                      fontSize: 11,
                      color: Colors.green,
                      fontWeight: FontWeight.w500)),
          ]),
          const SizedBox(height: 10),
          Wrap(
            spacing: 8, runSpacing: 8,
            children: ordenadas.map((talla) {
              final sel = tallaSeleccionada?.tallaId == talla.tallaId;
              return GestureDetector(
                onTap: () => onSeleccionar(sel ? null : talla),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 180),
                  padding: const EdgeInsets.symmetric(
                      horizontal: 14, vertical: 8),
                  decoration: BoxDecoration(
                    color: sel ? Colors.indigo : Colors.white,
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(
                      color: sel ? Colors.indigo : Colors.grey.shade300,
                      width: sel ? 2 : 1,
                    ),
                  ),
                  child: Text(
                    talla.nombre,
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 13,
                      color: sel ? Colors.white : Colors.black87,
                    ),
                  ),
                ),
              );
            }).toList(),
          ),
        ],
      ),
    );
  }
}
