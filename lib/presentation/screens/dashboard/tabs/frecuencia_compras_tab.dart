// tabs/frecuencia_compras_tab.dart
// Tab 6: EPPs más comprados — BarChart + tabla de frecuencias.

import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:provider/provider.dart';
import 'package:sst_epp_web/core/constants/app_colors.dart';
import 'package:sst_epp_web/presentation/providers/reporte_provider.dart';
import '../widgets/dashboard_widgets.dart';

// ══════════════════════════════════════════════════════════════
// TAB 6: Frecuencia de compras (E)
// ══════════════════════════════════════════════════════════════

class FrecuenciaComprasTab extends StatefulWidget {
  const FrecuenciaComprasTab({super.key});

  @override
  State<FrecuenciaComprasTab> createState() => _FrecuenciaComprasTabState();
}

class _FrecuenciaComprasTabState extends State<FrecuenciaComprasTab> {
  int touchedIndex = -1;

  @override
  Widget build(BuildContext context) {
    return Consumer<ReporteProvider>(
      builder: (_, rp, __) {
        if (rp.isLoadingFrecuencia) {
          return const Center(child: CircularProgressIndicator());
        }
        final data = rp.frecuenciaCompras;
        if (data == null || data.epps.isEmpty) {
          return const DashboardEmptyCard(
              icon: Icons.shopping_cart_outlined,
              message: 'Sin datos de compras');
        }

        final top = data.epps.take(10).toList();
        final maxVeces = top.isEmpty ? 1 : top.first.vecesComprado;
        final maxY = (maxVeces * 1.25).ceilToDouble();

        return SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const DashboardSectionHeader(
                icon: Icons.shopping_cart_outlined,
                title: 'EPPs más comprados',
                subtitle:
                    'Frecuencia en facturas, unidades totales y gasto histórico acumulado',
              ),
              const SizedBox(height: 16),

              // KPIs
              Wrap(
                spacing: 32,
                runSpacing: 16,
                children: [
                  DashboardKpiHeader(
                    label: 'EPPs distintos',
                    value: '${data.epps.length}',
                    color: AppColors.info,
                    icon: Icons.inventory_2_outlined,
                  ),
                  DashboardKpiHeader(
                    label: 'Más comprado',
                    value: top.isNotEmpty
                        ? top.first.eppNombre.split(' ').first
                        : '—',
                    color: AppColors.primary,
                    icon: Icons.star_outline,
                  ),
                  DashboardKpiHeader(
                    label: 'Total compras',
                    value:
                        '${data.epps.fold<int>(0, (s, e) => s + e.vecesComprado)}',
                    color: AppColors.success,
                    icon: Icons.receipt_long_outlined,
                  ),
                ],
              ),
              const SizedBox(height: 24),

              // BarChart frecuencia
              Card(
                elevation: 4,
                shadowColor: Colors.black12,
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16)),
                child: Padding(
                  padding: const EdgeInsets.all(24),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Frecuencia de compras (nº de facturas)',
                        style: TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 14,
                            color: Colors.blueGrey.shade800),
                      ),
                      const SizedBox(height: 24),
                      SizedBox(
                        height: 260,
                        child: BarChart(
                          BarChartData(
                            alignment: BarChartAlignment.spaceAround,
                            maxY: maxY,
                            minY: 0,
                            barTouchData: BarTouchData(
                              enabled: true,
                              touchTooltipData: BarTouchTooltipData(
                                getTooltipColor: (_) =>
                                    Colors.blueGrey.shade900,
                                getTooltipItem: (group, gi, rod, ri) {
                                  final item = top[group.x.toInt()];
                                  return BarTooltipItem(
                                    '${item.vecesComprado} facturas',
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
                                          : response!
                                              .spot!
                                              .touchedBarGroupIndex;
                                });
                              },
                            ),
                            titlesData: FlTitlesData(
                              show: true,
                              bottomTitles: AxisTitles(
                                sideTitles: SideTitles(
                                  showTitles: true,
                                  reservedSize: 36,
                                  getTitlesWidget: (value, meta) {
                                    final idx = value.toInt();
                                    if (idx < 0 || idx >= top.length) {
                                      return const SizedBox.shrink();
                                    }
                                    final isTouched = idx == touchedIndex;
                                    final name = top[idx].eppNombre;
                                    final short = name.length > 8
                                        ? name.substring(0, 8)
                                        : name;
                                    return SideTitleWidget(
                                      meta: meta,
                                      space: 4,
                                      child: Text(
                                        short,
                                        style: TextStyle(
                                          fontSize: 10,
                                          fontWeight: isTouched
                                              ? FontWeight.bold
                                              : FontWeight.w500,
                                          color: isTouched
                                              ? AppColors.primary
                                              : Colors.grey.shade600,
                                        ),
                                        textAlign: TextAlign.center,
                                      ),
                                    );
                                  },
                                ),
                              ),
                              leftTitles: AxisTitles(
                                sideTitles: SideTitles(
                                  showTitles: true,
                                  reservedSize: 32,
                                  interval: maxY > 0
                                      ? (maxY / 4).ceilToDouble()
                                      : 1,
                                  getTitlesWidget: (value, meta) {
                                    if (value == 0) {
                                      return const SizedBox.shrink();
                                    }
                                    return SideTitleWidget(
                                      meta: meta,
                                      space: 0,
                                      child: Text(
                                        value.toInt().toString(),
                                        style: TextStyle(
                                            fontSize: 10,
                                            color: Colors.grey.shade500),
                                      ),
                                    );
                                  },
                                ),
                              ),
                              topTitles: const AxisTitles(
                                  sideTitles: SideTitles(showTitles: false)),
                              rightTitles: const AxisTitles(
                                  sideTitles: SideTitles(showTitles: false)),
                            ),
                            gridData: FlGridData(
                              show: true,
                              drawVerticalLine: false,
                              checkToShowHorizontalLine: (value) =>
                                  maxY > 0 &&
                                  value % (maxY / 4).ceilToDouble() == 0,
                              getDrawingHorizontalLine: (_) => FlLine(
                                  color: Colors.grey.shade200,
                                  strokeWidth: 1,
                                  dashArray: [5, 5]),
                            ),
                            borderData: FlBorderData(
                              show: true,
                              border: Border(
                                bottom: BorderSide(
                                    color: Colors.grey.shade300, width: 2),
                                left: const BorderSide(
                                    color: Colors.transparent),
                                right: const BorderSide(
                                    color: Colors.transparent),
                                top: const BorderSide(
                                    color: Colors.transparent),
                              ),
                            ),
                            barGroups: top.asMap().entries.map((e) {
                              final isTouched = e.key == touchedIndex;
                              return BarChartGroupData(
                                x: e.key,
                                barRods: [
                                  BarChartRodData(
                                    toY: e.value.vecesComprado.toDouble(),
                                    color: isTouched
                                        ? Colors.amber
                                        : AppColors.info,
                                    width: 22,
                                    borderRadius: const BorderRadius.vertical(
                                        top: Radius.circular(6)),
                                    backDrawRodData:
                                        BackgroundBarChartRodData(
                                      show: true,
                                      toY: maxY,
                                      color: Colors.grey.shade100,
                                    ),
                                  ),
                                ],
                                showingTooltipIndicators:
                                    isTouched ? [0] : [],
                              );
                            }).toList(),
                          ),
                          swapAnimationDuration:
                              const Duration(milliseconds: 400),
                          swapAnimationCurve: Curves.easeInOut,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 16),

              // Tabla completa
              Card(
                elevation: 2,
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12)),
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Table(
                    columnWidths: const {
                      0: FixedColumnWidth(36),
                      1: FlexColumnWidth(3),
                      2: FlexColumnWidth(1.5),
                      3: FlexColumnWidth(1.5),
                      4: FlexColumnWidth(2),
                    },
                    children: [
                      TableRow(
                        decoration: BoxDecoration(color: Colors.grey[100]),
                        children: [
                          '#',
                          'EPP',
                          'Facturas',
                          'Unidades',
                          'Gasto total'
                        ]
                            .map((h) => Padding(
                                  padding: const EdgeInsets.all(8),
                                  child: Text(h,
                                      style: const TextStyle(
                                          fontWeight: FontWeight.bold,
                                          fontSize: 12)),
                                ))
                            .toList(),
                      ),
                      ...data.epps.asMap().entries.map((e) {
                        final i = e.key;
                        final item = e.value;
                        return TableRow(
                          decoration: BoxDecoration(
                              color: i.isEven
                                  ? Colors.transparent
                                  : Colors.grey[50]),
                          children: [
                            Padding(
                              padding: const EdgeInsets.all(8),
                              child: Text('${i + 1}',
                                  style: TextStyle(
                                      fontSize: 12,
                                      color: Colors.grey[500])),
                            ),
                            Padding(
                              padding: const EdgeInsets.all(8),
                              child: Text(item.eppNombre,
                                  style: const TextStyle(
                                      fontSize: 12,
                                      fontWeight: FontWeight.w500),
                                  overflow: TextOverflow.ellipsis),
                            ),
                            Padding(
                              padding: const EdgeInsets.all(8),
                              child: Container(
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 7, vertical: 3),
                                decoration: BoxDecoration(
                                    color: AppColors.info.withOpacity(0.1),
                                    borderRadius: BorderRadius.circular(8)),
                                child: Text('${item.vecesComprado}',
                                    style: const TextStyle(
                                        fontSize: 12,
                                        fontWeight: FontWeight.bold,
                                        color: AppColors.info)),
                              ),
                            ),
                            Padding(
                              padding: const EdgeInsets.all(8),
                              child: Text('${item.totalUnidadesCompradas}',
                                  style: const TextStyle(fontSize: 12)),
                            ),
                            Padding(
                              padding: const EdgeInsets.all(8),
                              child: Text(
                                  'S/. ${item.gastoTotalHistorico.toStringAsFixed(2)}',
                                  style: const TextStyle(
                                      fontSize: 12,
                                      fontWeight: FontWeight.bold,
                                      color: AppColors.success)),
                            ),
                          ],
                        );
                      }),
                    ],
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}
