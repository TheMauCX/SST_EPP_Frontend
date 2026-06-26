import 'package:flutter/material.dart';
import '../../../../data/models/catalogo_epp_model.dart';
import '../../../../core/constants/app_colors.dart';

class EppCard extends StatelessWidget {
  final CatalogoEpp epp;
  final VoidCallback onDetalle;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  const EppCard({
    super.key,
    required this.epp,
    required this.onDetalle,
    required this.onEdit,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: epp.activo
            ? BorderSide.none
            : BorderSide(color: Colors.red.withOpacity(0.4), width: 1.5),
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Imagen
          Expanded(
            flex: 4,
            child: Stack(
              fit: StackFit.expand,
              children: [
                epp.fotoReferencia?.isNotEmpty == true
                    ? Image.network(epp.fotoReferencia!, fit: BoxFit.cover,
                        errorBuilder: (_, __, ___) => _imgPlaceholder())
                    : _imgPlaceholder(),
                Positioned(
                  top: 8, right: 8,
                  child: Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
                    decoration: BoxDecoration(
                      color: epp.activo ? Colors.green : Colors.red,
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Text(
                      epp.activo ? 'ACTIVO' : 'INACTIVO',
                      style: const TextStyle(
                          color: Colors.white,
                          fontSize: 9,
                          fontWeight: FontWeight.bold),
                    ),
                  ),
                ),
                if (epp.tieneFichaTecnica)
                  Positioned(
                    top: 8, left: 8,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 6, vertical: 3),
                      decoration: BoxDecoration(
                        color: Colors.blue.withOpacity(0.85),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: const Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(Icons.picture_as_pdf,
                              color: Colors.white, size: 10),
                          SizedBox(width: 3),
                          Text('PDF',
                              style: TextStyle(
                                  color: Colors.white,
                                  fontSize: 9,
                                  fontWeight: FontWeight.bold)),
                        ],
                      ),
                    ),
                  ),
              ],
            ),
          ),

          // Info
          Expanded(
            flex: 5,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(12, 10, 12, 8),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    epp.nombreEpp,
                    style: const TextStyle(
                        fontWeight: FontWeight.bold, fontSize: 14),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 6),
                  Wrap(
                    spacing: 4,
                    runSpacing: 4,
                    children: [
                      if (epp.fabricante.isNotEmpty)
                        _SmallBadge(epp.fabricante, Colors.blueGrey),
                      _SmallBadge(
                          epp.tipoUso,
                          epp.tipoUso == 'DURADERO'
                              ? Colors.teal
                              : Colors.orange),
                      if (epp.color != null && epp.color!.isNotEmpty)
                        _SmallBadge(epp.color!, Colors.purple),
                      if (epp.tieneTallas)
                        _SmallBadge(
                            '${epp.tallasDisponibles.length} tallas', Colors.indigo),
                      // Mostrar normas como chips pequeños
                      if (epp.tieneNormas)
                        _SmallBadge(
                            '${epp.normasAplicables.length} norma(s)', Colors.green.shade700),
                    ],
                  ),
                  const Spacer(),
                  const Divider(height: 10),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      TextButton.icon(
                        icon: const Icon(Icons.info_outline, size: 15),
                        label: const Text('Detalle',
                            style: TextStyle(fontSize: 12)),
                        onPressed: onDetalle,
                        style: TextButton.styleFrom(
                          padding: const EdgeInsets.symmetric(horizontal: 6),
                          foregroundColor: AppColors.info,
                        ),
                      ),
                      Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          InkWell(
                            onTap: onEdit,
                            borderRadius: BorderRadius.circular(6),
                            child: Padding(
                              padding: const EdgeInsets.all(6),
                              child: Icon(Icons.edit_outlined,
                                  size: 18, color: Colors.grey[600]),
                            ),
                          ),
                          const SizedBox(width: 2),
                          InkWell(
                            onTap: onDelete,
                            borderRadius: BorderRadius.circular(6),
                            child: const Padding(
                              padding: EdgeInsets.all(6),
                              child: Icon(Icons.delete_outline,
                                  size: 18, color: Colors.red),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _imgPlaceholder() => Container(
        color: Colors.blueGrey[50],
        child: const Center(
            child: Icon(Icons.security, size: 48, color: Colors.blueGrey)),
      );
}

class _SmallBadge extends StatelessWidget {
  final String text;
  final Color color;

  const _SmallBadge(this.text, this.color);

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        border: Border.all(color: color.withOpacity(0.5)),
        borderRadius: BorderRadius.circular(4),
      ),
      child: Text(text,
          style: TextStyle(
              color: color, fontSize: 10, fontWeight: FontWeight.bold)),
    );
  }
}
