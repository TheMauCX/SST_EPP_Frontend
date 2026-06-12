// tabs/precios_epp_tab.dart
// Tab 3: Precios actuales de EPPs — Vista de Lista Proporcional + tabla.

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:sst_epp_web/core/constants/app_colors.dart';
import 'package:sst_epp_web/presentation/providers/reporte_provider.dart';
import 'package:sst_epp_web/data/models/reporte_estadisticas_model.dart';
import '../widgets/dashboard_widgets.dart';

// ══════════════════════════════════════════════════════════════
// TAB 3: Precios actuales (A)
// ══════════════════════════════════════════════════════════════

class PreciosEppTab extends StatelessWidget {
  const PreciosEppTab({super.key});

  @override
  Widget build(BuildContext context) {
    return Consumer<ReporteProvider>(
      builder: (_, rp, __) {
        if (rp.isLoadingPrecios) {
          return const Center(child: CircularProgressIndicator());
        }
        if (rp.preciosEpp.isEmpty) {
          return const DashboardEmptyCard(
              icon: Icons.price_change_outlined,
              message: 'Sin datos de precios');
        }
        return SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const DashboardSectionHeader(
                icon: Icons.price_change_outlined,
                title: 'Precio unitario actual por EPP',
                subtitle:
                    'Costo del lote más reciente de cada EPP — ordenado de mayor a menor',
              ),
              const SizedBox(height: 16),
              // Gráfico proporcional refactorizado
              PreciosBarChart(items: rp.preciosEpp),
              const SizedBox(height: 24),
              // Tabla de lista completa
              PreciosTabla(items: rp.preciosEpp),
            ],
          ),
        );
      },
    );
  }
}

// ══════════════════════════════════════════════════════════════
// Gráfico de Barras Proporcionales (Reemplazo de fl_chart)
// ══════════════════════════════════════════════════════════════

class PreciosBarChart extends StatelessWidget {
  final List<PrecioEppDTO> items;

  const PreciosBarChart({super.key, required this.items});

  @override
  Widget build(BuildContext context) {
    // Tomamos el top 10
    final top = items.take(10).toList();
    
    // Encontramos el valor máximo para calcular proporciones
    final maxVal = top.isEmpty
        ? 1.0
        : top.fold<double>(
            0,
            (m, e) => (e.costoUnitario ?? 0) > m ? (e.costoUnitario ?? 0) : m);

    // Color extraído de la imagen para las barras
    const Color barColor = Color(0xFF476A8A); 

    return Card(
      elevation: 0,
      color: Colors.grey.shade50, // Fondo ligeramente gris para enmarcar el gráfico
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: BorderSide(color: Colors.grey.shade200),
      ),
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Top 10 EPPs más costosos',
              style: TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: 14,
                color: Colors.blueGrey.shade800,
              ),
            ),
            const SizedBox(height: 24),
            
            ListView.separated(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: top.length,
              separatorBuilder: (context, index) => const SizedBox(height: 12),
              itemBuilder: (context, index) {
                final item = top[index];
                final costo = item.costoUnitario ?? 0.0;
                final fraction = maxVal == 0 ? 0.0 : costo / maxVal;

                return Row(
                  children: [
                    // 1. Nombre del EPP (Ancho fijo para alinear las barras)
                    SizedBox(
                      width: 170, 
                      child: Text(
                        item.eppNombre,
                        style: TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w500,
                          color: Colors.blueGrey.shade700,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    const SizedBox(width: 16),
                    
                    // 2. Barra Proporcional
                    Expanded(
                      child: LayoutBuilder(
                        builder: (context, constraints) {
                          return Align(
                            alignment: Alignment.centerLeft,
                            child: Container(
                              height: 18, // Grosor de la barra
                              width: constraints.maxWidth * fraction, // Ancho calculado dinámicamente
                              decoration: BoxDecoration(
                                color: barColor,
                                borderRadius: BorderRadius.circular(3),
                              ),
                            ),
                          );
                        },
                      ),
                    ),
                    const SizedBox(width: 16),
                    
                    // 3. Monto a la derecha
                    SizedBox(
                      width: 80, // Ancho fijo para alinear los montos a la derecha
                      child: Text(
                        'S/. ${costo.toStringAsFixed(2)}',
                        textAlign: TextAlign.right,
                        style: TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                          color: Colors.blueGrey.shade900,
                        ),
                      ),
                    ),
                  ],
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}

// ══════════════════════════════════════════════════════════════
// Tabla completa de precios
// ══════════════════════════════════════════════════════════════

class PreciosTabla extends StatelessWidget {
  final List<PrecioEppDTO> items;

  const PreciosTabla({super.key, required this.items});

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 0,
      color: Colors.white,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: BorderSide(color: Colors.grey.shade200),
      ),
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Lista completa (${items.length} EPPs)',
              style: TextStyle(
                fontWeight: FontWeight.bold, 
                fontSize: 14,
                color: Colors.blueGrey.shade800,
              ),
            ),
            const SizedBox(height: 16),
            Table(
              columnWidths: const {
                0: FlexColumnWidth(3),
                1: FlexColumnWidth(2),
                2: FlexColumnWidth(2),
                3: FlexColumnWidth(2),
              },
              children: [
                TableRow(
                  decoration: BoxDecoration(color: Colors.grey.shade50),
                  children: ['EPP', 'Costo unit.', 'Proveedor', 'Adquisición']
                      .map((h) => Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
                            child: Text(h,
                                style: TextStyle(
                                    fontWeight: FontWeight.w600,
                                    color: Colors.blueGrey.shade700,
                                    fontSize: 12)),
                          ))
                      .toList(),
                ),
                ...items.map((item) => TableRow(
                      decoration: BoxDecoration(
                        border: Border(bottom: BorderSide(color: Colors.grey.shade100)),
                      ),
                      children: [
                        _cell(item.eppNombre),
                        _cell(
                            'S/. ${(item.costoUnitario ?? 0).toStringAsFixed(2)}',
                            bold: true,
                            color: const Color(0xFF1E3A8A)), // Color de énfasis (similar al original)
                        _cell(item.proveedor ?? '—'),
                        _cell(item.fechaAdquisicion ?? '—'),
                      ],
                    )),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _cell(String text, {bool bold = false, Color? color}) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 14),
      child: Text(
        text,
        style: TextStyle(
          fontSize: 13,
          fontWeight: bold ? FontWeight.bold : FontWeight.normal,
          color: color ?? Colors.blueGrey.shade800,
        ),
        overflow: TextOverflow.ellipsis,
      ),
    );
  }
}