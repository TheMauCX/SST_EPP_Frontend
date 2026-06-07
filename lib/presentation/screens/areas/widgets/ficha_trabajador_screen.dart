// ============================================================
// ficha_trabajador_screen.dart  —  Sprint 4
// HU-6: historial de entregas del trabajador + botón descarga PDF
// Acceso desde: _TrabajadoresTab en area_detalle_screen.dart
// ============================================================

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../data/models/reporte_model.dart';
import '../../../../data/models/trabajador_model.dart';
import '../../../providers/reporte_provider.dart';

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

  Future<void> _descargarPdf() async {
    final url =
        'http://localhost:8081/api/v1/reportes/trabajadores/${widget.trabajador.trabajadorId}/ficha/pdf';
    // En web: abrir en pestaña nueva
    if (kIsWeb) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
        content: Text('Descargando PDF: $url'),
        backgroundColor: AppColors.info,
        behavior: SnackBarBehavior.floating,
      ));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Ficha: ${widget.trabajador.nombreCompleto}'),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: () => context
                .read<ReporteProvider>()
                .cargarFichaTrabajador(widget.trabajador.trabajadorId),
          ),
          IconButton(
            icon: const Icon(Icons.picture_as_pdf),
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
            return const Center(
                child: Text('Sin datos disponibles'));
          }
          return _FichaBody(ficha: ficha);
        },
      ),
    );
  }
}

// ── Cuerpo de la ficha ────────────────────────────────────────

class _FichaBody extends StatelessWidget {
  final FichaTrabajadorResponse ficha;

  const _FichaBody({required this.ficha});

  @override
  Widget build(BuildContext context) {
    return CustomScrollView(
      slivers: [
        // Header con datos del trabajador
        SliverToBoxAdapter(child: _HeaderCard(ficha: ficha)),

        // Título sección historial
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
            child: Row(
              children: [
                const Icon(Icons.history, color: AppColors.primary, size: 20),
                const SizedBox(width: 8),
                Text(
                  'Historial de entregas (${ficha.historial.length})',
                  style: const TextStyle(
                      fontSize: 16, fontWeight: FontWeight.bold),
                ),
                const Spacer(),
                Text(
                  'Total gastado: S/. ${ficha.totalGastado.toStringAsFixed(2)}',
                  style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      color: AppColors.primary),
                ),
              ],
            ),
          ),
        ),

        // Lista de entregas
        if (ficha.historial.isEmpty)
          const SliverFillRemaining(
            child: Center(
              child: _EmptyHistorial(),
            ),
          )
        else
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 32),
            sliver: SliverList(
              delegate: SliverChildBuilderDelegate(
                (_, i) => _EntregaCard(item: ficha.historial[i]),
                childCount: ficha.historial.length,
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

// ── Tarjeta de una entrega ────────────────────────────────────

class _EntregaCard extends StatelessWidget {
  final DetalleEntregaFichaDTO item;

  const _EntregaCard({required this.item});

  Color get _tipoColor {
    switch (item.tipoEntrega) {
      case 'PRIMERA_ENTREGA':
        return AppColors.info;
      case 'REPOSICION':
        return AppColors.warning;
      case 'EMERGENCIA':
        return AppColors.error;
      default:
        return AppColors.disabled;
    }
  }

  String get _tipoLabel {
    switch (item.tipoEntrega) {
      case 'PRIMERA_ENTREGA':
        return 'Primera Entrega';
      case 'REPOSICION':
        return 'Reposición';
      case 'EMERGENCIA':
        return 'Emergencia';
      default:
        return item.tipoEntrega;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 10),
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Cabecera: EPP + tipo
            Row(
              children: [
                Expanded(
                  child: Text(
                    item.eppNombre,
                    style: const TextStyle(
                        fontWeight: FontWeight.bold, fontSize: 15),
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(
                      horizontal: 8, vertical: 3),
                  decoration: BoxDecoration(
                    color: _tipoColor.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Text(
                    _tipoLabel,
                    style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.bold,
                        color: _tipoColor),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 6),
            // Detalles
            Wrap(
              spacing: 16,
              runSpacing: 4,
              children: [
                _Detail(Icons.calendar_today_outlined,
                    item.fechaEntrega.split('T').first),
                _Detail(Icons.inventory_2_outlined,
                    'Cantidad: ${item.cantidad}'),
                if (item.tallaNombre != null)
                  _Detail(Icons.straighten_outlined,
                      'Talla: ${item.tallaNombre}'),
                if (item.costoUnitario != null)
                  _Detail(Icons.monetization_on_outlined,
                      'S/. ${item.costoUnitario!.toStringAsFixed(2)} c/u'),
                if (item.subtotal != null)
                  _Detail(Icons.receipt_outlined,
                      'Subtotal: S/. ${item.subtotal!.toStringAsFixed(2)}'),
              ],
            ),
            if (item.motivo.isNotEmpty) ...[
              const SizedBox(height: 4),
              Text(
                'Motivo: ${item.motivo}',
                style:
                    TextStyle(fontSize: 12, color: Colors.grey[600]),
              ),
            ],
            if (item.jefeAreaNombre != null) ...[
              const SizedBox(height: 2),
              Text(
                'Autorizado por: ${item.jefeAreaNombre}',
                style:
                    TextStyle(fontSize: 11, color: Colors.grey[500]),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _Detail extends StatelessWidget {
  final IconData icon;
  final String text;

  const _Detail(this.icon, this.text);

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 13, color: Colors.grey[500]),
        const SizedBox(width: 4),
        Text(text,
            style: TextStyle(fontSize: 12, color: Colors.grey[700])),
      ],
    );
  }
}

// ── Estados auxiliares ────────────────────────────────────────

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
