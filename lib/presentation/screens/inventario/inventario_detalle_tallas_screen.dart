// ============================================================
// inventario_detalle_tallas_screen.dart  —  Sprint 5 (docs v2)
//
// CAMBIO: sección "Documentos del lote" carga en tiempo real
// las URLs de factura y cotización desde:
//   GET /api/v1/compras/documentos?nroFactura={item.lote}
// y usa PdfViewerButton para visualizarlos inline.
// ============================================================

import 'package:flutter/material.dart';
import '../../../core/constants/app_colors.dart';
import '../../../data/models/inventario_agrupado_model.dart';
import '../../../data/models/compra_documentos_model.dart';
import '../../../data/services/api_service.dart';
import '../../widgets/pdf_viewer_dialog.dart';

class InventarioDetalleTallasScreen extends StatelessWidget {
  final InventarioAgrupadoModel item;

  const InventarioDetalleTallasScreen({super.key, required this.item});

  @override
  Widget build(BuildContext context) {
    final esConsumible = item.tipoUso == 'CONSUMIBLE';
    final tipoColor = esConsumible ? AppColors.secondary : AppColors.info;

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('Detalle de Stock'),
        backgroundColor: Colors.white,
        foregroundColor: Colors.black87,
        elevation: 1,
      ),
      body: CustomScrollView(
        slivers: [
          // ── Cabecera del EPP ─────────────────────────────
          SliverToBoxAdapter(
            child: _EppHeader(item: item, tipoColor: tipoColor),
          ),

          // ── KPIs ─────────────────────────────────────────
          SliverToBoxAdapter(
            child: _KpiRow(item: item),
          ),

          // ── Documentos del lote (carga async) ────────────
          if (item.lote != null && item.lote!.isNotEmpty)
            SliverToBoxAdapter(
              child: _DocumentosLote(lote: item.lote!),
            ),

          // ── Título sección tallas ─────────────────────────
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 20, 16, 8),
              child: Row(
                children: [
                  const Icon(Icons.straighten_outlined,
                      color: AppColors.primary, size: 18),
                  const SizedBox(width: 8),
                  Text(
                    item.hayMultiplesTallas
                        ? 'Stock por talla (${item.detallesPorTalla.length})'
                        : 'Stock disponible',
                    style: const TextStyle(
                        fontSize: 15, fontWeight: FontWeight.bold),
                  ),
                ],
              ),
            ),
          ),

          // ── Lista de tallas ──────────────────────────────
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 32),
            sliver: item.detallesPorTalla.isEmpty
                ? const SliverToBoxAdapter(child: _EmptyTallas())
                : SliverList(
                    delegate: SliverChildBuilderDelegate(
                      (_, i) => _TallaCard(
                        detalle: item.detallesPorTalla[i],
                        cantidadMinima: item.cantidadMinima,
                      ),
                      childCount: item.detallesPorTalla.length,
                    ),
                  ),
          ),
        ],
      ),
    );
  }
}

// ── Sección documentos del lote (async) ──────────────────────

class _DocumentosLote extends StatefulWidget {
  final String lote;

  const _DocumentosLote({required this.lote});

  @override
  State<_DocumentosLote> createState() => _DocumentosLoteState();
}

class _DocumentosLoteState extends State<_DocumentosLote> {
  final _api = ApiService();
  CompraDocumentosModel? _docs;
  bool _loading = true;
  bool _noEncontrado = false;

  @override
  void initState() {
    super.initState();
    _cargar();
  }

  Future<void> _cargar() async {
    try {
      final response = await _api.get(
        '/compras/documentos',
        queryParameters: {'nroFactura': widget.lote},
      );
      if (!mounted) return;
      setState(() {
        _docs = CompraDocumentosModel.fromJson(
            response.data as Map<String, dynamic>);
        _loading = false;
      });
    } catch (e) {
      if (!mounted) return;
      // 404 = lote no proviene de una compra registrada (creado manualmente)
      setState(() {
        _loading = false;
        _noEncontrado = true;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    // Si está cargando, mostramos un shimmer mínimo
    if (_loading) {
      return Padding(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
        child: Container(
          height: 60,
          decoration: BoxDecoration(
            color: Colors.grey[100],
            borderRadius: BorderRadius.circular(10),
          ),
          child: const Center(
            child: SizedBox(
              width: 20,
              height: 20,
              child: CircularProgressIndicator(strokeWidth: 2),
            ),
          ),
        ),
      );
    }

    // Si el lote no tiene compra asociada (creado manualmente), no mostrar sección
    if (_noEncontrado || _docs == null || !_docs!.tieneDocumentos) {
      return const SizedBox.shrink();
    }

    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // ── Encabezado ─────────────────────────────────────
          Row(children: [
            const Icon(Icons.folder_outlined,
                color: AppColors.primary, size: 18),
            const SizedBox(width: 8),
            const Text('Documentos de compra',
                style: TextStyle(
                    fontSize: 15, fontWeight: FontWeight.bold)),
            const SizedBox(width: 10),
            Container(
              padding: const EdgeInsets.symmetric(
                  horizontal: 8, vertical: 3),
              decoration: BoxDecoration(
                color: AppColors.primary.withOpacity(0.08),
                borderRadius: BorderRadius.circular(6),
              ),
              child: Text(
                widget.lote,
                style: const TextStyle(
                    fontSize: 11,
                    color: AppColors.primary,
                    fontWeight: FontWeight.w500),
              ),
            ),
          ]),

          // ── Info financiera de la compra ──────────────────
          if (_docs!.montoTotal != null) ...[
            const SizedBox(height: 10),
            _InfoFinanciera(docs: _docs!),
          ],
          const SizedBox(height: 12),

          // ── Factura ───────────────────────────────────────
          if (_docs!.tieneFactura)
            Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: PdfViewerButton(
                url: _docs!.urlFactura!,
                title: 'Factura ${widget.lote}',
                label: 'Ver factura',
              ),
            ),

          // ── Cotización ────────────────────────────────────
          if (_docs!.tieneCotizacion)
            PdfViewerButton(
              url: _docs!.urlCotizacion!,
              title: 'Cotización — ${widget.lote}',
              label: 'Ver cotización',
            ),

          const SizedBox(height: 4),
        ],
      ),
    );
  }
}

// ── Info financiera de la compra ──────────────────────────────

class _InfoFinanciera extends StatelessWidget {
  final CompraDocumentosModel docs;

  const _InfoFinanciera({required this.docs});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: Colors.grey[50],
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: Colors.grey.shade200),
      ),
      child: Wrap(
        spacing: 24,
        runSpacing: 8,
        children: [
          if (docs.proveedor != null)
            _InfoItem(Icons.store_outlined, 'Proveedor', docs.proveedor!),
          if (docs.fechaCompra != null)
            _InfoItem(Icons.calendar_today_outlined, 'Fecha',
                _fmtFecha(docs.fechaCompra!)),
          if (docs.subtotal != null)
            _InfoItem(Icons.receipt_outlined, 'Subtotal',
                'S/. ${docs.subtotal!.toStringAsFixed(2)}'),
          if (docs.igv != null)
            _InfoItem(Icons.percent_outlined, 'IGV (18%)',
                'S/. ${docs.igv!.toStringAsFixed(2)}'),
          if (docs.montoTotal != null)
            _InfoItem(Icons.attach_money, 'Total',
                'S/. ${docs.montoTotal!.toStringAsFixed(2)}',
                bold: true, color: AppColors.primary),
        ],
      ),
    );
  }

  String _fmtFecha(String iso) {
    try {
      final d = DateTime.parse(iso);
      return '${d.day.toString().padLeft(2, '0')}/'
          '${d.month.toString().padLeft(2, '0')}/${d.year}';
    } catch (_) {
      return iso.split('T').first;
    }
  }
}

class _InfoItem extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;
  final bool bold;
  final Color? color;

  const _InfoItem(this.icon, this.label, this.value,
      {this.bold = false, this.color});

  @override
  Widget build(BuildContext context) {
    final c = color ?? Colors.blueGrey.shade700;
    return Row(mainAxisSize: MainAxisSize.min, children: [
      Icon(icon, size: 13, color: Colors.grey[500]),
      const SizedBox(width: 5),
      Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(label,
            style: TextStyle(fontSize: 9, color: Colors.grey[500])),
        Text(value,
            style: TextStyle(
                fontSize: 12,
                fontWeight: bold ? FontWeight.bold : FontWeight.w500,
                color: c)),
      ]),
    ]);
  }
}

// ── Cabecera ──────────────────────────────────────────────────

class _EppHeader extends StatelessWidget {
  final InventarioAgrupadoModel item;
  final Color tipoColor;

  const _EppHeader({required this.item, required this.tipoColor});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.all(16),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [AppColors.primary, AppColors.primaryLight],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(14),
        boxShadow: [
          BoxShadow(
            color: AppColors.primary.withOpacity(0.3),
            blurRadius: 12,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Text(
                  item.eppNombre,
                  style: const TextStyle(
                      color: Colors.white,
                      fontSize: 20,
                      fontWeight: FontWeight.bold),
                ),
              ),
              const SizedBox(width: 10),
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.2),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  item.tipoUso ?? 'DURADERO',
                  style: const TextStyle(
                      color: Colors.white,
                      fontSize: 11,
                      fontWeight: FontWeight.bold),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Wrap(
            spacing: 20,
            runSpacing: 6,
            children: [
              if (item.lote != null)
                _InfoChip(Icons.layers_outlined, 'Lote', item.lote!),
              if (item.proveedor != null)
                _InfoChip(Icons.local_shipping_outlined, 'Proveedor',
                    item.proveedor!),
              if (item.fechaAdquisicion != null)
                _InfoChip(Icons.calendar_today_outlined, 'Adquisición',
                    _fmtFecha(item.fechaAdquisicion!)),
              if (item.fechaVencimiento != null)
                _InfoChip(Icons.event_outlined, 'Vencimiento',
                    _fmtFecha(item.fechaVencimiento!)),
              if (item.color != null)
                _InfoChip(Icons.palette_outlined, 'Color', item.color!),
            ],
          ),
        ],
      ),
    );
  }

  String _fmtFecha(String iso) {
    final d = iso.split('T').first;
    final parts = d.split('-');
    if (parts.length == 3) return '${parts[2]}/${parts[1]}/${parts[0]}';
    return d;
  }
}

class _InfoChip extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;

  const _InfoChip(this.icon, this.label, this.value);

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 13, color: Colors.white70),
        const SizedBox(width: 4),
        Text('$label: $value',
            style: TextStyle(
                color: Colors.white.withOpacity(0.9), fontSize: 12)),
      ],
    );
  }
}

// ── KPIs ──────────────────────────────────────────────────────

class _KpiRow extends StatelessWidget {
  final InventarioAgrupadoModel item;

  const _KpiRow({required this.item});

  @override
  Widget build(BuildContext context) {
    final stockColor = item.necesitaReposicion
        ? AppColors.error
        : AppColors.success;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Row(
        children: [
          Expanded(
            child: _KpiCard(
              icon: Icons.inventory_2_outlined,
              label: 'Total unidades',
              value: '${item.totalCantidad}',
              color: stockColor,
            ),
          ),
          const SizedBox(width: 12),
          if (item.cantidadMinima != null)
            Expanded(
              child: _KpiCard(
                icon: Icons.warning_amber_outlined,
                label: 'Mínimo catálogo',
                value: '${item.cantidadMinima}',
                color: AppColors.warning,
              ),
            ),
          if (item.costoPromedio != null) ...[
            const SizedBox(width: 12),
            Expanded(
              child: _KpiCard(
                icon: Icons.monetization_on_outlined,
                label: 'Costo unit.',
                value: 'S/. ${item.costoPromedio!.toStringAsFixed(2)}',
                color: AppColors.info,
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _KpiCard extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;
  final Color color;

  const _KpiCard({
    required this.icon,
    required this.label,
    required this.value,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: color.withOpacity(0.08),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: color.withOpacity(0.3)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: color, size: 18),
          const SizedBox(height: 6),
          Text(value,
              style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: color)),
          Text(label,
              style: TextStyle(fontSize: 10, color: Colors.grey[600])),
        ],
      ),
    );
  }
}

// ── Tarjeta de talla ──────────────────────────────────────────

class _TallaCard extends StatelessWidget {
  final DetalleTallaDTO detalle;
  final int? cantidadMinima;

  const _TallaCard({required this.detalle, this.cantidadMinima});

  Color get _stockColor {
    if (cantidadMinima != null &&
        detalle.cantidadActual <= cantidadMinima!) {
      return AppColors.error;
    }
    return AppColors.success;
  }

  String get _stockLabel {
    if (cantidadMinima != null &&
        detalle.cantidadActual <= cantidadMinima!) {
      return 'STOCK BAJO';
    }
    return 'ADECUADO';
  }

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 10),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: BorderSide(color: _stockColor.withOpacity(0.3), width: 1.2),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        child: Row(
          children: [
            Container(
              width: 48, height: 48,
              decoration: BoxDecoration(
                color: AppColors.info.withOpacity(0.1),
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: AppColors.info.withOpacity(0.3)),
              ),
              child: Center(
                child: Text(
                  detalle.tallaDisplay,
                  style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 13,
                      color: AppColors.info),
                  textAlign: TextAlign.center,
                ),
              ),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Talla ${detalle.tallaDisplay}',
                      style: const TextStyle(
                          fontWeight: FontWeight.bold, fontSize: 15)),
                  const SizedBox(height: 4),
                  Row(
                    children: [
                      if (detalle.estadoNombre != null) ...[
                        Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 7, vertical: 2),
                          decoration: BoxDecoration(
                            color: Colors.blueGrey.withOpacity(0.1),
                            borderRadius: BorderRadius.circular(6),
                          ),
                          child: Text(detalle.estadoNombre!,
                              style: const TextStyle(
                                  fontSize: 10,
                                  fontWeight: FontWeight.bold,
                                  color: Colors.blueGrey)),
                        ),
                        const SizedBox(width: 8),
                      ],
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 7, vertical: 2),
                        decoration: BoxDecoration(
                          color: _stockColor.withOpacity(0.1),
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: Text(_stockLabel,
                            style: TextStyle(
                                fontSize: 10,
                                fontWeight: FontWeight.bold,
                                color: _stockColor)),
                      ),
                    ],
                  ),
                  if (detalle.costoUnitario != null) ...[
                    const SizedBox(height: 4),
                    Text(
                      'S/. ${detalle.costoUnitario!.toStringAsFixed(2)} por unidad',
                      style: TextStyle(
                          fontSize: 12, color: Colors.grey[600]),
                    ),
                  ],
                ],
              ),
            ),
            Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text('${detalle.cantidadActual}',
                    style: TextStyle(
                        fontSize: 28,
                        fontWeight: FontWeight.bold,
                        color: _stockColor)),
                Text('unidades',
                    style: TextStyle(fontSize: 10, color: Colors.grey[500])),
                if (cantidadMinima != null)
                  Text('mín: $cantidadMinima',
                      style: TextStyle(
                          fontSize: 10, color: Colors.grey[400])),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _EmptyTallas extends StatelessWidget {
  const _EmptyTallas();

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(32),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.inventory_2_outlined, size: 48, color: Colors.grey[400]),
          const SizedBox(height: 12),
          Text('Sin detalles de talla disponibles',
              style: TextStyle(color: Colors.grey[600], fontSize: 14)),
        ],
      ),
    );
  }
}