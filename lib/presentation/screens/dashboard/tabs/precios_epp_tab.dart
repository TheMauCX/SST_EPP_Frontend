// tabs/precios_epp_tab.dart
// Tab 3: Precios actuales de EPPs — BarChart horizontal + tabla.

import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';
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
              PreciosBarChart(items: rp.preciosEpp),
              const SizedBox(height: 24),
              PreciosTabla(items: rp.preciosEpp),
            ],
          ),
        );
      },
    );
  }
}

// ══════════════════════════════════════════════════════════════
// Gráfico de barras horizontal de precios
// ══════════════════════════════════════════════════════════════

class PreciosBarChart extends StatefulWidget {
  final List<PrecioEppDTO> items;

  const PreciosBarChart({super.key, required this.items});

  @override
  State<PreciosBarChart> createState() => _PreciosBarChartState();
}

class _PreciosBarChartState extends State<PreciosBarChart> {
  int touchedIndex = -1;

  @override
  Widget build(BuildContext context) {
    final top = widget.items.take(10).toList();
    final maxVal = top.isEmpty
        ? 1.0
        : top.fold<double>(
            0,
            (m, e) =>
                (e.costoUnitario ?? 0) > m ? (e.costoUnitario ?? 0) : m);
    final maxX = (maxVal * 1.15).ceilToDouble();

    return Card(
      elevation: 4,
      shadowColor: Colors.black12,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 20, 24, 20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Top 10 EPPs más costosos (S/.)',
              style: TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 14,
                  color: Colors.blueGrey.shade800),
            ),
            const SizedBox(height: 16),
            SizedBox(
              height: top.length * 48.0,
              child: BarChart(
                BarChartData(
                  alignment: BarChartAlignment.spaceAround,
                  maxY: maxX,
                  minY: 0,
                  barTouchData: BarTouchData(
                    enabled: true,
                    touchTooltipData: BarTouchTooltipData(
                      getTooltipColor: (_) => Colors.blueGrey.shade900,
                      getTooltipItem: (group, groupIndex, rod, rodIndex) {
                        final item = top[group.x.toInt()];
                        return BarTooltipItem(
                          'S/. ${(item.costoUnitario ?? 0).toStringAsFixed(2)}',
                          const TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.bold,
                              fontSize: 13),
                          children: [
                            TextSpan(
                              text: '\n${item.eppNombre}',
                              style: const TextStyle(
                                  color: Colors.amber,
                                  fontSize: 11,
                                  fontWeight: FontWeight.normal),
                            ),
                          ],
                        );
                      },
                    ),
                    touchCallback: (event, response) {
                      setState(() {
                        touchedIndex =
                            (!event.isInterestedForInteractions ||
                                    response?.spot == null)
                                ? -1
                                : response!.spot!.touchedBarGroupIndex;
                      });
                    },
                  ),
                  titlesData: FlTitlesData(
                    show: true,
                    leftTitles: AxisTitles(
                      sideTitles: SideTitles(
                        showTitles: true,
                        reservedSize: 180,
                        getTitlesWidget: (value, meta) {
                          final idx = value.toInt();
                          if (idx < 0 || idx >= top.length) {
                            return const SizedBox.shrink();
                          }
                          final isTouched = idx == touchedIndex;
                          return SideTitleWidget(
                            meta: meta,
                            space: 8,
                            child: Align(
                              alignment: Alignment.centerLeft,
                              child: Text(
                                top[idx].eppNombre,
                                style: TextStyle(
                                  fontSize: 12,
                                  fontWeight: isTouched
                                      ? FontWeight.bold
                                      : FontWeight.w500,
                                  color: isTouched
                                      ? AppColors.primary
                                      : Colors.grey.shade700,
                                ),
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                          );
                        },
                      ),
                    ),
                    rightTitles: AxisTitles(
                      sideTitles: SideTitles(
                        showTitles: true,
                        reservedSize: 80,
                        getTitlesWidget: (value, meta) {
                          final idx = value.toInt();
                          if (idx < 0 || idx >= top.length) {
                            return const SizedBox.shrink();
                          }
                          return SideTitleWidget(
                            meta: meta,
                            space: 8,
                            child: Align(
                              alignment: Alignment.centerRight,
                              child: Text(
                                'S/. ${(top[idx].costoUnitario ?? 0).toStringAsFixed(2)}',
                                style: TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.bold,
                                  color: Colors.blueGrey.shade800,
                                ),
                              ),
                            ),
                          );
                        },
                      ),
                    ),
                    bottomTitles: const AxisTitles(
                        sideTitles: SideTitles(showTitles: false)),
                    topTitles: const AxisTitles(
                        sideTitles: SideTitles(showTitles: false)),
                  ),
                  gridData: const FlGridData(show: false),
                  borderData: FlBorderData(show: false),
                  barGroups: top.asMap().entries.map((e) {
                    final isTouched = e.key == touchedIndex;
                    return BarChartGroupData(
                      x: e.key,
                      barRods: [
                        BarChartRodData(
                          toY: e.value.costoUnitario ?? 0,
                          color: isTouched
                              ? Colors.amber
                              : AppColors.primary.withOpacity(0.85),
                          width: 24,
                          borderRadius: const BorderRadius.horizontal(
                              right: Radius.circular(4)),
                          backDrawRodData: BackgroundBarChartRodData(
                            show: true,
                            toY: maxX,
                            color: Colors.grey.shade100,
                          ),
                        ),
                      ],
                      showingTooltipIndicators: isTouched ? [0] : [],
                    );
                  }).toList(),
                ),
                swapAnimationDuration: const Duration(milliseconds: 400),
                swapAnimationCurve: Curves.easeInOut,
              ),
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
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Lista completa (${items.length} EPPs)',
                style: TextStyle(
                    fontWeight: FontWeight.bold, color: Colors.grey[700])),
            const SizedBox(height: 12),
            Table(
              columnWidths: const {
                0: FlexColumnWidth(3),
                1: FlexColumnWidth(2),
                2: FlexColumnWidth(2),
                3: FlexColumnWidth(2),
              },
              children: [
                TableRow(
                  decoration: BoxDecoration(color: Colors.grey[100]),
                  children: ['EPP', 'Costo unit.', 'Proveedor', 'Adquisición']
                      .map((h) => Padding(
                            padding: const EdgeInsets.all(8),
                            child: Text(h,
                                style: const TextStyle(
                                    fontWeight: FontWeight.bold,
                                    fontSize: 12)),
                          ))
                      .toList(),
                ),
                ...items.map((item) => TableRow(
                      children: [
                        _cell(item.eppNombre),
                        _cell(
                            'S/. ${(item.costoUnitario ?? 0).toStringAsFixed(2)}',
                            bold: true,
                            color: AppColors.primary),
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
      padding: const EdgeInsets.all(8),
      child: Text(
        text,
        style: TextStyle(
          fontSize: 12,
          fontWeight: bold ? FontWeight.bold : FontWeight.normal,
          color: color,
        ),
        overflow: TextOverflow.ellipsis,
      ),
    );
  }
}
