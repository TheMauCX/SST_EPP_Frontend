import 'package:flutter/material.dart';
import '../../../../data/models/compra_model.dart';

class CarritoItem extends StatelessWidget {
  final DetalleCompraRequestDTO item;
  final VoidCallback onEliminar;

  const CarritoItem({super.key, required this.item, required this.onEliminar});

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        child: Row(children: [
          Container(
            width: 44, height: 44,
            decoration: BoxDecoration(
              color: Colors.blue[50],
              borderRadius: BorderRadius.circular(8),
            ),
            child: Center(
              child: Text('${item.cantidad}',
                  style: TextStyle(
                      color: Colors.blue[800],
                      fontWeight: FontWeight.bold,
                      fontSize: 16)),
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(item.nombreEppReferencia,
                    style: const TextStyle(
                        fontWeight: FontWeight.bold, fontSize: 14)),
                const SizedBox(height: 4),
                Wrap(spacing: 10, runSpacing: 4, children: [
                  if (item.tallaNombre != null)
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 8, vertical: 2),
                      decoration: BoxDecoration(
                        color: Colors.indigo.withOpacity(0.08),
                        borderRadius: BorderRadius.circular(6),
                        border: Border.all(
                            color: Colors.indigo.withOpacity(0.35)),
                      ),
                      child: Text('Talla ${item.tallaNombre}',
                          style: const TextStyle(
                              fontSize: 11,
                              color: Colors.indigo,
                              fontWeight: FontWeight.bold)),
                    ),
                  Text(
                      'S/. ${item.precioUnitario.toStringAsFixed(2)} c/u',
                      style: TextStyle(
                          color: Colors.grey[600], fontSize: 12)),
                  Text(
                      'Subtotal: S/. ${item.subtotalItem.toStringAsFixed(2)}',
                      style: const TextStyle(
                          fontWeight: FontWeight.w600, fontSize: 12)),
                ]),
              ],
            ),
          ),
          IconButton(
            icon: const Icon(Icons.delete_outline, color: Colors.red),
            onPressed: onEliminar,
            tooltip: 'Quitar',
          ),
        ]),
      ),
    );
  }
}
