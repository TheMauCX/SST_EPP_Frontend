import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../../data/models/compra_model.dart';
import '../../../providers/compra_provider.dart';

class TotalesBar extends StatelessWidget {
  final CompraRequestDTO? compra;
  final bool puedeRegistrar;
  final bool facturaSubida;
  final VoidCallback onRegistrar;

  const TotalesBar({
    super.key,
    required this.compra,
    required this.puedeRegistrar,
    required this.facturaSubida,
    required this.onRegistrar,
  });

  @override
  Widget build(BuildContext context) {
    final total = compra?.montoTotal ?? 0.0;
    final subtotal = compra?.subtotal ?? 0.0;
    final igv = compra?.igv ?? 0.0;

    return Container(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
      decoration: const BoxDecoration(
        color: Colors.white,
        boxShadow: [
          BoxShadow(
              color: Colors.black12, blurRadius: 8, offset: Offset(0, -4))
        ],
      ),
      child: Row(children: [
        Expanded(
          child: Wrap(spacing: 20, runSpacing: 4, children: [
            _Monto('Subtotal (sin IGV)', 'S/. ${subtotal.toStringAsFixed(2)}',
                color: Colors.grey[700]!),
            _Monto('IGV (18%)', 'S/. ${igv.toStringAsFixed(2)}',
                color: Colors.orange[700]!),
            _Monto('Total', 'S/. ${total.toStringAsFixed(2)}',
                color: Colors.blue[800]!, bold: true, large: true),
          ]),
        ),
        const SizedBox(width: 16),
        Consumer<CompraProvider>(
          builder: (_, p, __) => Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            mainAxisSize: MainAxisSize.min,
            children: [
              if (!puedeRegistrar && !p.isLoading)
                Padding(
                  padding: const EdgeInsets.only(bottom: 4),
                  child: Text(
                    !facturaSubida
                        ? 'Adjunta la factura primero'
                        : 'Agrega al menos un EPP',
                    style: const TextStyle(color: Colors.red, fontSize: 11),
                  ),
                ),
              SizedBox(
                width: 200, height: 46,
                child: ElevatedButton(
                  onPressed:
                      (p.isLoading || !puedeRegistrar) ? null : onRegistrar,
                  style:
                      ElevatedButton.styleFrom(backgroundColor: Colors.blue),
                  child: Text(
                    p.isLoading ? 'Procesando…' : 'Finalizar e Ingresar',
                    style: const TextStyle(color: Colors.white),
                  ),
                ),
              ),
            ],
          ),
        ),
      ]),
    );
  }
}

class _Monto extends StatelessWidget {
  final String label;
  final String value;
  final Color color;
  final bool bold;
  final bool large;

  const _Monto(this.label, this.value,
      {required this.color, this.bold = false, this.large = false});

  @override
  Widget build(BuildContext context) => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(label,
              style: TextStyle(color: Colors.grey[500], fontSize: 11)),
          Text(value,
              style: TextStyle(
                  color: color,
                  fontSize: large ? 20 : 14,
                  fontWeight: bold ? FontWeight.bold : FontWeight.normal)),
        ],
      );
}
