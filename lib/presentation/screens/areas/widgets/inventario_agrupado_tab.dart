import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../providers/areas_provider.dart';
import '../../../providers/inventario_provider.dart';
import '../../../../data/models/inventario_area_agrupado_model.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../widgets/pagination_bar.dart';
import '../inventario_area_detalle_tallas_screen.dart';
import 'transferir_dialog.dart';

class InventarioAgrupadoTab extends StatefulWidget {
  final int areaId;
  final AreasProvider provider;

  const InventarioAgrupadoTab({
    super.key,
    required this.areaId,
    required this.provider,
  });

  @override
  State<InventarioAgrupadoTab> createState() => _InventarioAgrupadoTabState();
}

class _InventarioAgrupadoTabState extends State<InventarioAgrupadoTab> {
  int _pagina = 0;
  int _totalPaginas = 1;
  int _totalElementos = 0;
  int _tamanio = 10;
  bool _loading = false;
  String? _error;

  List<InventarioAreaAgrupadoModel> _items = [];

  @override
  void initState() {
    super.initState();
    _cargar();
  }

  Future<void> _cargar({int? pagina, int? tamanio}) async {
    final p = pagina ?? _pagina;
    final t = tamanio ?? _tamanio;
    if (!mounted) return;
    setState(() {
      _loading = true;
      _error = null;
      _pagina = p;
      _tamanio = t;
    });

    try {
      final result = await context
          .read<AreasProvider>()
          .cargarInventarioAgrupadoPorArea(
              areaId: widget.areaId, pagina: p, tamanio: t);

      if (!mounted) return;
      setState(() {
        _items = result.contenido;
        _totalPaginas = result.totalPaginas;
        _totalElementos = result.totalElementos;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() => _error = e.toString().replaceAll('Exception: ', ''));
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  void _mostrarTransferir(BuildContext context) {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (_) => TransferirDialog(areaId: widget.areaId),
    ).then((_) {
      _cargar();
      // Recargar inventario central para actualizar cantidades disponibles
      context.read<InventarioProvider>().cargarAgrupado(tamanio: 200);
    });
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
            child: SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed: () => _mostrarTransferir(context),
                icon: const Icon(Icons.swap_horiz),
                label: const Text('Transferir Stock desde Central'),
                style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primary,
                    foregroundColor: Colors.white),
              ),
            )),

        Expanded(
          child: _loading && _items.isEmpty
              ? const Center(child: CircularProgressIndicator())
              : _error != null && _items.isEmpty
                  ? Center(child: Text(_error!))
                  : _items.isEmpty
                      ? const Center(child: Text('Sin EPPs en esta área'))
                      : ListView.builder(
                          padding: const EdgeInsets.fromLTRB(16, 8, 16, 4),
                          itemCount: _items.length,
                          itemBuilder: (_, i) => InvAgrupadoCard(
                            item: _items[i],
                            onDetalle: () => Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) => InventarioAreaDetalleTallasScreen(
                                    item: _items[i]),
                              ),
                            ),
                          ),
                        ),
        ),

        PaginationBar(
          paginaActual: _pagina,
          totalPaginas: _totalPaginas,
          totalElementos: _totalElementos,
          tamanioPagina: _tamanio,
          isLoading: _loading,
          onPaginaCambia: (p) => _cargar(pagina: p),
          onTamanioCambia: (t) => _cargar(tamanio: t, pagina: 0),
          tamanosDisponibles: const [5, 10, 20],
        ),
      ],
    );
  }
}

class InvAgrupadoCard extends StatelessWidget {
  final InventarioAreaAgrupadoModel item;
  final VoidCallback onDetalle;

  const InvAgrupadoCard({super.key, required this.item, required this.onDetalle});

  Color get _stockColor =>
      (item.necesitaReposicion == true) ? AppColors.error : AppColors.success;

  @override
  Widget build(BuildContext context) {
    final esConsumible = item.tipoUso?.toString() == 'CONSUMIBLE';

    return Card(
      elevation: 1,
      margin: const EdgeInsets.only(bottom: 10),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(10),
        side: BorderSide(
            color: item.necesitaReposicion == true
                ? Colors.orangeAccent
                : Colors.grey.shade200,
            width: item.necesitaReposicion == true ? 1.5 : 1),
      ),
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    item.eppNombre,
                    style: const TextStyle(
                        fontWeight: FontWeight.bold, fontSize: 15),
                  ),
                ),
                Text(
                  '${item.totalCantidad}',
                  style: TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                      color: _stockColor),
                ),
              ],
            ),
            const SizedBox(height: 6),
            Wrap(
              spacing: 6, runSpacing: 4,
              children: [
                _Tag(esConsumible ? 'CONSUMIBLE' : 'DURADERO',
                    esConsumible ? AppColors.secondary : AppColors.info),
                if (item.detallesPorTalla.isNotEmpty)
                  _Tag('${item.detallesPorTalla.length} talla(s)', Colors.indigo),
                if (item.necesitaReposicion == true)
                  _Tag('STOCK BAJO', AppColors.error),
              ],
            ),
            const Divider(height: 14),
            Row(
              children: [
                Expanded(
                  child: Wrap(
                    spacing: 6, runSpacing: 6,
                    children: item.detallesPorTalla.map((d) {
                      return Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 8, vertical: 4),
                        decoration: BoxDecoration(
                          color: AppColors.info.withOpacity(0.08),
                          borderRadius: BorderRadius.circular(6),
                          border: Border.all(
                              color: AppColors.info.withOpacity(0.3)),
                        ),
                        child: Text(
                          '${d.tallaNombre ?? "Sin talla"}: ${d.cantidadActual}',
                          style: const TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.bold,
                              color: AppColors.info),
                        ),
                      );
                    }).toList(),
                  ),
                ),
                const SizedBox(width: 8),
                TextButton.icon(
                  onPressed: onDetalle,
                  icon: const Icon(Icons.open_in_new, size: 14),
                  label: const Text('Detalle', style: TextStyle(fontSize: 12)),
                  style: TextButton.styleFrom(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 8, vertical: 4),
                    foregroundColor: AppColors.primary,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _Tag extends StatelessWidget {
  final String label;
  final Color color;
  const _Tag(this.label, this.color);

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
      decoration: BoxDecoration(
          color: color.withOpacity(0.08),
          borderRadius: BorderRadius.circular(4)),
      child: Text(label,
          style: TextStyle(
              fontSize: 10, fontWeight: FontWeight.bold, color: color)),
    );
  }
}
