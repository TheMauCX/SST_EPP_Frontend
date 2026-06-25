import 'package:flutter/material.dart';
import '../../../../data/models/inventario_agrupado_model.dart';
import '../../../../core/constants/app_colors.dart';

class AgrupadoCard extends StatelessWidget {
  final InventarioAgrupadoModel item;
  final VoidCallback onDetalle;

  const AgrupadoCard({super.key, required this.item, required this.onDetalle});

  @override
  Widget build(BuildContext context) {
    final alerta = item.tipoAlerta;
    final esConsumible = item.tipoUso == 'CONSUMIBLE';

    final Color bordColor;
    final Color stockColor;
    switch (alerta) {
      case TipoAlertaStock.total:
        bordColor = AppColors.error;
        stockColor = AppColors.error;
        break;
      case TipoAlertaStock.tallaParcial:
        bordColor = Colors.orange;
        stockColor = Colors.orange;
        break;
      case TipoAlertaStock.ninguna:
        bordColor = Colors.grey.shade200;
        stockColor = AppColors.success;
    }

    return Card(
      elevation: 1,
      margin: const EdgeInsets.only(bottom: 10),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(10),
        side: BorderSide(
            color: bordColor,
            width: alerta != TipoAlertaStock.ninguna ? 1.5 : 1),
      ),
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(item.eppNombre,
                          style: const TextStyle(
                              fontWeight: FontWeight.bold, fontSize: 15)),
                      const SizedBox(height: 4),
                      Wrap(spacing: 6, runSpacing: 4, children: [
                        InventarioTag(
                          esConsumible ? 'CONSUMIBLE' : 'DURADERO',
                          esConsumible ? AppColors.secondary : AppColors.info,
                        ),
                        if (alerta == TipoAlertaStock.total)
                          InventarioTag('STOCK CRÍTICO', AppColors.error),
                        if (alerta == TipoAlertaStock.tallaParcial)
                          InventarioTag('TALLA BAJA', Colors.orange),
                        if (item.color != null)
                          InventarioTag(item.color!, Colors.purple),
                      ]),
                    ],
                  ),
                ),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text('${item.totalCantidad}',
                        style: TextStyle(
                            fontSize: 26,
                            fontWeight: FontWeight.bold,
                            color: stockColor)),
                    Text('unidades',
                        style:
                            TextStyle(fontSize: 10, color: Colors.grey[500])),
                  ],
                ),
              ],
            ),
            const SizedBox(height: 10),
            Wrap(spacing: 16, runSpacing: 4, children: [
              if (item.proveedor != null)
                InfoItem(Icons.local_shipping_outlined, item.proveedor!),
              if (item.lote != null)
                InfoItem(Icons.layers_outlined, 'Lote: ${item.lote}'),
              if (item.costoPromedio != null)
                InfoItem(Icons.monetization_on_outlined,
                    'S/. ${item.costoPromedio!.toStringAsFixed(2)} c/u'),
              if (item.cantidadMinima != null)
                InfoItem(Icons.warning_amber_outlined,
                    'Mín catálogo: ${item.cantidadMinima}'),
            ]),
            const Divider(height: 18),
            Row(children: [
              Expanded(
                child: Wrap(
                  spacing: 6,
                  runSpacing: 6,
                  children: item.detallesPorTalla.map((d) {
                    final tallaBaja = d.stockBajoPara(item.cantidadMinima);
                    final chipColor =
                        tallaBaja ? Colors.orange : AppColors.info;
                    return Tooltip(
                      message: tallaBaja
                          ? 'Stock bajo (mín: ${item.cantidadMinima})'
                          : '',
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 8, vertical: 4),
                        decoration: BoxDecoration(
                          color: chipColor.withOpacity(0.1),
                          borderRadius: BorderRadius.circular(6),
                          border: Border.all(
                              color: chipColor.withOpacity(0.4),
                              width: tallaBaja ? 1.5 : 1),
                        ),
                        child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              if (tallaBaja) ...[
                                Icon(Icons.warning_amber,
                                    size: 11, color: chipColor),
                                const SizedBox(width: 3),
                              ],
                              Text(
                                '${d.tallaDisplay}: ${d.cantidadActual}',
                                style: TextStyle(
                                    fontSize: 11,
                                    fontWeight: FontWeight.bold,
                                    color: chipColor),
                              ),
                            ]),
                      ),
                    );
                  }).toList(),
                ),
              ),
              const SizedBox(width: 12),
              TextButton.icon(
                onPressed: onDetalle,
                icon: const Icon(Icons.open_in_new, size: 15),
                label:
                    const Text('Ver detalle', style: TextStyle(fontSize: 12)),
                style: TextButton.styleFrom(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                  foregroundColor: AppColors.primary,
                ),
              ),
            ]),
          ],
        ),
      ),
    );
  }
}

class InventarioTag extends StatelessWidget {
  final String label;
  final Color color;
  const InventarioTag(this.label, this.color, {super.key});

  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
        decoration: BoxDecoration(
            color: color.withOpacity(0.08),
            borderRadius: BorderRadius.circular(4)),
        child: Text(label,
            style: TextStyle(
                fontSize: 10, fontWeight: FontWeight.bold, color: color)),
      );
}

class InfoItem extends StatelessWidget {
  final IconData icon;
  final String text;
  const InfoItem(this.icon, this.text, {super.key});

  @override
  Widget build(BuildContext context) => Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 12, color: Colors.grey[500]),
          const SizedBox(width: 4),
          Text(text,
              style: TextStyle(fontSize: 12, color: Colors.grey[700])),
        ],
      );
}
