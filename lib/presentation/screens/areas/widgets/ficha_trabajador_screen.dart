// ============================================================
// ficha_trabajador_screen.dart  —  Sprint 5 (PDF viewer)
//
// CAMBIOS:
//   • Botón "Ver PDF" abre el documento inline via PdfViewerDialog.
//   • Botón "Descargar PDF" sigue abriendo en nueva pestaña.
//   • Se usa dart:html solo para la descarga.
// ============================================================

// ignore: avoid_web_libraries_in_flutter
import 'dart:html' as html;

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../../core/constants/api_constants.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../data/models/reporte_model.dart';
import '../../../../data/models/trabajador_model.dart';
import '../../../providers/reporte_provider.dart';
import '../../../widgets/pdf_viewer_dialog.dart';

class FichaTrabajadorScreen extends StatefulWidget {
  final TrabajadorModel trabajador;

  const FichaTrabajadorScreen({super.key, required this.trabajador});

  @override
  State<FichaTrabajadorScreen> createState() =>
      _FichaTrabajadorScreenState();
}

class _FichaTrabajadorScreenState extends State<FichaTrabajadorScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context
          .read<ReporteProvider>()
          .cargarFichaTrabajador(widget.trabajador.trabajadorId);
    });
  }

  String get _pdfUrl =>
      '${ApiConstants.baseUrl}/reportes/trabajadores/'
      '${widget.trabajador.trabajadorId}/ficha/pdf';

  /// Abre el PDF en el visor integrado (iframe del browser).
  void _verPdf() {
    PdfViewerDialog.show(
      context,
      url: _pdfUrl,
      title: 'Ficha — ${widget.trabajador.nombreCompleto}',
    );
  }

  /// Descarga el PDF abriendo en nueva pestaña.
  void _descargarPdf() {
    html.window.open(_pdfUrl, '_blank');
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Ficha: ${widget.trabajador.nombreCompleto}'),
        backgroundColor: Colors.white,
        foregroundColor: Colors.black87,
        elevation: 1,
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            tooltip: 'Recargar',
            onPressed: () => context
                .read<ReporteProvider>()
                .cargarFichaTrabajador(widget.trabajador.trabajadorId),
          ),
          // Ver PDF en visor integrado
          IconButton(
            icon: const Icon(Icons.visibility_outlined),
            tooltip: 'Ver PDF',
            onPressed: _verPdf,
          ),
          // Descargar PDF (abre en nueva pestaña / descarga)
          IconButton(
            icon: const Icon(Icons.download_outlined),
            tooltip: 'Descargar PDF',
            onPressed: _descargarPdf,
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: Consumer<ReporteProvider>(
        builder: (_, rp, __) {
          if (rp.isLoadingFicha) {
            return const Center(child: CircularProgressIndicator());
          }
          if (rp.errorMessage != null && rp.fichaTrabajador == null) {
            return _ErrorState(
              message: rp.errorMessage!,
              onRetry: () => rp.cargarFichaTrabajador(
                  widget.trabajador.trabajadorId),
            );
          }
          final ficha = rp.fichaTrabajador;
          if (ficha == null) {
            return const Center(child: Text('Sin datos disponibles'));
          }
          return _FichaBody(ficha: ficha, pdfUrl: _pdfUrl);
        },
      ),
    );
  }
}

// ── Cuerpo principal ──────────────────────────────────────────

class _FichaBody extends StatelessWidget {
  final FichaTrabajadorResponse ficha;
  final String pdfUrl;

  const _FichaBody({required this.ficha, required this.pdfUrl});

  @override
  Widget build(BuildContext context) {
    return CustomScrollView(
      slivers: [
        SliverToBoxAdapter(child: _HeaderCard(ficha: ficha)),
        SliverToBoxAdapter(child: _TotalesRow(ficha: ficha)),

        // Acceso rápido al PDF dentro del cuerpo
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
            child: PdfViewerButton(
              url: pdfUrl,
              title: 'Ficha — ${ficha.nombreCompleto}',
              label: 'Ver ficha técnica en PDF',
            ),
          ),
        ),

        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
            child: Row(
              children: [
                const Icon(Icons.history,
                    color: AppColors.primary, size: 20),
                const SizedBox(width: 8),
                Text(
                  'Historial de entregas (${ficha.totalEntregas})',
                  style: const TextStyle(
                      fontSize: 16, fontWeight: FontWeight.bold),
                ),
                const Spacer(),
                Text(
                  'Total: S/. ${ficha.totalGastado.toStringAsFixed(2)}',
                  style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      color: AppColors.primary),
                ),
              ],
            ),
          ),
        ),

        if (ficha.entregas.isEmpty)
          const SliverFillRemaining(
              child: Center(child: _EmptyHistorial()))
        else
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 32),
            sliver: SliverList(
              delegate: SliverChildBuilderDelegate(
                (_, i) => _EntregaCard(entrega: ficha.entregas[i]),
                childCount: ficha.entregas.length,
              ),
            ),
          ),
      ],
    );
  }
}

// ── Header del trabajador ─────────────────────────────────────

class _HeaderCard extends StatelessWidget {
  final FichaTrabajadorResponse ficha;
  const _HeaderCard({required this.ficha});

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
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          CircleAvatar(
            radius: 30,
            backgroundColor: Colors.white.withOpacity(0.2),
            child: Text(
              _iniciales(ficha.nombreCompleto),
              style: const TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                  fontSize: 20),
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(ficha.nombreCompleto,
                    style: const TextStyle(
                        color: Colors.white,
                        fontSize: 18,
                        fontWeight: FontWeight.bold)),
                const SizedBox(height: 4),
                Text('DNI: ${ficha.dni}',
                    style: TextStyle(
                        color: Colors.white.withOpacity(0.9),
                        fontSize: 13)),
                Text('Área: ${ficha.areaNombre}',
                    style: TextStyle(
                        color: Colors.white.withOpacity(0.9),
                        fontSize: 13)),
                if (ficha.cargo != null)
                  Text('Cargo: ${ficha.cargo}',
                      style: TextStyle(
                          color: Colors.white.withOpacity(0.85),
                          fontSize: 12)),
              ],
            ),
          ),
        ],
      ),
    );
  }

  String _iniciales(String nombre) {
    final parts = nombre.trim().split(' ');
    if (parts.length >= 2) {
      return '${parts[0][0]}${parts[1][0]}'.toUpperCase();
    }
    return nombre.isNotEmpty ? nombre[0].toUpperCase() : '?';
  }
}

// ── Totales ───────────────────────────────────────────────────

class _TotalesRow extends StatelessWidget {
  final FichaTrabajadorResponse ficha;
  const _TotalesRow({required this.ficha});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Row(
        children: [
          Expanded(child: _KpiChip(
              icon: Icons.local_shipping_outlined,
              label: 'Entregas',
              value: '${ficha.totalEntregas}',
              color: AppColors.info)),
          const SizedBox(width: 12),
          Expanded(child: _KpiChip(
              icon: Icons.inventory_2_outlined,
              label: 'Ítems entregados',
              value: '${ficha.totalItemsEntregados}',
              color: AppColors.success)),
          const SizedBox(width: 12),
          Expanded(child: _KpiChip(
              icon: Icons.monetization_on_outlined,
              label: 'Gasto total',
              value: 'S/. ${ficha.totalGastado.toStringAsFixed(2)}',
              color: AppColors.primary)),
        ],
      ),
    );
  }
}

class _KpiChip extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;
  final Color color;
  const _KpiChip({required this.icon, required this.label,
      required this.value, required this.color});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: color.withOpacity(0.08),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: color.withOpacity(0.25)),
      ),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Icon(icon, color: color, size: 18),
        const SizedBox(height: 6),
        Text(value,
            style: TextStyle(
                fontSize: 15, fontWeight: FontWeight.bold, color: color)),
        Text(label,
            style: TextStyle(fontSize: 10, color: Colors.grey[600])),
      ]),
    );
  }
}

// ── Tarjeta de entrega ────────────────────────────────────────

class _EntregaCard extends StatefulWidget {
  final EntregaFichaItem entrega;
  const _EntregaCard({required this.entrega});

  @override
  State<_EntregaCard> createState() => _EntregaCardState();
}

class _EntregaCardState extends State<_EntregaCard> {
  bool _expandida = false;

  Color get _tipoColor {
    switch (widget.entrega.tipoEntrega) {
      case 'PRIMERA_ENTREGA': return AppColors.info;
      case 'REPOSICION': return AppColors.warning;
      case 'EMERGENCIA': return AppColors.error;
      default: return AppColors.disabled;
    }
  }

  @override
  Widget build(BuildContext context) {
    final entrega = widget.entrega;
    return Card(
      margin: const EdgeInsets.only(bottom: 10),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(10),
        side: BorderSide(color: _tipoColor.withOpacity(0.25), width: 1),
      ),
      child: Column(
        children: [
          InkWell(
            onTap: () => setState(() => _expandida = !_expandida),
            borderRadius:
                const BorderRadius.vertical(top: Radius.circular(10)),
            child: Padding(
              padding: const EdgeInsets.all(14),
              child: Row(
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 8, vertical: 4),
                    decoration: BoxDecoration(
                      color: _tipoColor.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text(entrega.tipoLabel,
                        style: TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.bold,
                            color: _tipoColor)),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(entrega.fechaFormateada,
                            style: const TextStyle(
                                fontWeight: FontWeight.w600, fontSize: 14)),
                        if (entrega.entregadoPor != null)
                          Text('Por: ${entrega.entregadoPor}',
                              style: TextStyle(
                                  fontSize: 12, color: Colors.grey[600])),
                      ],
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 8, vertical: 3),
                    decoration: BoxDecoration(
                      color: Colors.grey[100],
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text(
                      '${entrega.items.length} ítem${entrega.items.length != 1 ? "s" : ""}',
                      style:
                          TextStyle(fontSize: 11, color: Colors.grey[600]),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Icon(
                    _expandida
                        ? Icons.keyboard_arrow_up
                        : Icons.keyboard_arrow_down,
                    color: Colors.grey[500],
                  ),
                ],
              ),
            ),
          ),
          if (entrega.observaciones != null &&
              entrega.observaciones!.isNotEmpty)
            Padding(
              padding: const EdgeInsets.fromLTRB(14, 0, 14, 10),
              child: Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(
                    horizontal: 10, vertical: 6),
                decoration: BoxDecoration(
                  color: Colors.grey[50],
                  borderRadius: BorderRadius.circular(6),
                  border: Border.all(color: Colors.grey.shade200),
                ),
                child: Text('Obs: ${entrega.observaciones}',
                    style: TextStyle(
                        fontSize: 12, color: Colors.grey[600])),
              ),
            ),
          AnimatedSize(
            duration: const Duration(milliseconds: 200),
            curve: Curves.easeInOut,
            child: _expandida
                ? Padding(
                    padding: const EdgeInsets.fromLTRB(14, 0, 14, 14),
                    child: Column(
                      children: [
                        const Divider(height: 1),
                        const SizedBox(height: 10),
                        ...entrega.items.map((i) => _ItemFila(item: i)),
                      ],
                    ),
                  )
                : const SizedBox.shrink(),
          ),
        ],
      ),
    );
  }
}

class _ItemFila extends StatelessWidget {
  final ItemFichaDTO item;
  const _ItemFila({required this.item});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 34, height: 34,
            decoration: BoxDecoration(
              color: AppColors.primary.withOpacity(0.08),
              borderRadius: BorderRadius.circular(8),
            ),
            child: const Icon(Icons.security, size: 18, color: AppColors.primary),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(item.nombreEpp,
                    style: const TextStyle(
                        fontWeight: FontWeight.w600, fontSize: 13)),
                const SizedBox(height: 3),
                Wrap(
                  spacing: 8, runSpacing: 4,
                  children: [
                    if (item.talla != null)
                      _Chip('Talla ${item.talla}', Colors.indigo),
                    _Chip('Cant: ${item.cantidad}', Colors.blueGrey),
                    _Chip(item.motivo, Colors.grey),
                  ],
                ),
              ],
            ),
          ),
          if (item.costoUnitario != null)
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(
                  'S/. ${item.subtotalItem?.toStringAsFixed(2) ?? "—"}',
                  style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 13,
                      color: AppColors.primary),
                ),
                Text('S/. ${item.costoUnitario!.toStringAsFixed(2)} c/u',
                    style: TextStyle(fontSize: 10, color: Colors.grey[500])),
              ],
            ),
        ],
      ),
    );
  }
}

class _Chip extends StatelessWidget {
  final String label;
  final Color color;
  const _Chip(this.label, this.color);

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
      decoration: BoxDecoration(
        color: color.withOpacity(0.08),
        borderRadius: BorderRadius.circular(5),
        border: Border.all(color: color.withOpacity(0.3)),
      ),
      child: Text(label,
          style: TextStyle(
              fontSize: 10, fontWeight: FontWeight.w600, color: color)),
    );
  }
}

class _EmptyHistorial extends StatelessWidget {
  const _EmptyHistorial();
  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Icon(Icons.history_toggle_off, size: 64, color: Colors.grey[400]),
        const SizedBox(height: 16),
        Text('Este trabajador no tiene entregas registradas',
            style: TextStyle(fontSize: 15, color: Colors.grey[600])),
      ],
    );
  }
}

class _ErrorState extends StatelessWidget {
  final String message;
  final VoidCallback onRetry;
  const _ErrorState({required this.message, required this.onRetry});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.error_outline, size: 64, color: Colors.grey[400]),
          const SizedBox(height: 16),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 32),
            child: Text(message,
                style: TextStyle(color: Colors.grey[600], fontSize: 14),
                textAlign: TextAlign.center),
          ),
          const SizedBox(height: 24),
          ElevatedButton.icon(
            onPressed: onRetry,
            icon: const Icon(Icons.refresh),
            label: const Text('Reintentar'),
          ),
        ],
      ),
    );
  }
}