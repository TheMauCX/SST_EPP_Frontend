// tabs/top_trabajadores_tab.dart
// Tab 5: Top trabajadores con mayor gasto en EPPs — BarChart horizontal.

import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:provider/provider.dart';
import 'package:sst_epp_web/core/constants/app_colors.dart';
import 'package:sst_epp_web/presentation/providers/reporte_provider.dart';
import '../widgets/dashboard_widgets.dart';

// ══════════════════════════════════════════════════════════════
// TAB 5: Top trabajadores mayor gasto (D)
// ══════════════════════════════════════════════════════════════

class TopTrabajadoresTab extends StatefulWidget {
  const TopTrabajadoresTab({super.key});

  @override
  State<TopTrabajadoresTab> createState() => _TopTrabajadoresTabState();
}

class _TopTrabajadoresTabState extends State<TopTrabajadoresTab> {
  int touchedIndex = -1;

  static const _rankColors = [
    Color(0xFFF59E0B), // oro
    Color(0xFF94A3B8), // plata
    Color(0xFFB45309), // bronce
  ];

  @override
  Widget build(BuildContext context) {
    return Consumer<ReporteProvider>(
      builder: (_, rp, __) {
        if (rp.isLoadingMayorGasto) {
          return const Center(child: CircularProgressIndicator());
        }
        final data = rp.trabajadoresMayorGasto;
        if (data == null || data.ranking.isEmpty) {
          return const DashboardEmptyCard(
              icon: Icons.person_outline,
              message: 'Sin datos de trabajadores');
        }

        final ranking = data.ranking;
        final maxVal = ranking.isEmpty ? 1.0 : ranking.first.valorAcumulado;
        final maxX = (maxVal * 1.2).ceilToDouble();

        return SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  const Expanded(
                    child: DashboardSectionHeader(
                      icon: Icons.emoji_events_outlined,
                      title: 'Trabajadores con mayor gasto en EPPs',
                      subtitle: 'Ranking por valor total de EPPs recibidos',
                    ),
                  ),
                  const SizedBox(width: 16),
                  Row(children: [
                    Text('Mostrar top:',
                        style:
                            TextStyle(fontSize: 13, color: Colors.grey[600])),
                    const SizedBox(width: 6),
                    DropdownButton<int>(
                      value: rp.topMayorGasto,
                      underline: const SizedBox(),
                      style: const TextStyle(
                          fontSize: 13, color: Colors.black87),
                      items: [5, 10, 20]
                          .map((n) => DropdownMenuItem(
                              value: n, child: Text('$n')))
                          .toList(),
                      onChanged: (v) {
                        if (v != null) {
                          context
                              .read<ReporteProvider>()
                              .cargarTrabajadoresMayorGasto(top: v);
                        }
                      },
                    ),
                  ]),
                ],
              ),
              const SizedBox(height: 16),

              // KPI total
              DashboardKpiHeader(
                label: 'Valor total entregado',
                value:
                    'S/. ${data.valorTotalEntregado.toStringAsFixed(2)}',
                color: AppColors.primary,
                icon: Icons.summarize_outlined,
              ),
              const SizedBox(height: 24),

              // Horizontal BarChart
              Card(
                elevation: 4,
                shadowColor: Colors.black12,
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16)),
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(16, 20, 24, 20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Gasto acumulado por trabajador (S/.)',
                        style: TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 14,
                            color: Colors.blueGrey.shade800),
                      ),
                      const SizedBox(height: 16),
                      SizedBox(
                        height: ranking.length * 75.0,
                        child: BarChart(
                          BarChartData(
                            alignment: BarChartAlignment.spaceAround,
                            maxY: maxX,
                            minY: 0,
                            barTouchData: BarTouchData(
                              enabled: true,
                              touchTooltipData: BarTouchTooltipData(
                                getTooltipColor: (_) =>
                                    Colors.blueGrey.shade900,
                                getTooltipItem: (group, gi, rod, ri) {
                                  final item = ranking[group.x.toInt()];
                                  return BarTooltipItem(
                                    'S/. ${item.valorAcumulado.toStringAsFixed(2)}',
                                    const TextStyle(
                                        color: Colors.white,
                                        fontWeight: FontWeight.bold,
                                        fontSize: 13),
                                    children: [
                                      TextSpan(
                                        text:
                                            '\n${item.totalEntregas} entregas',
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
                              leftTitles: AxisTitles(
                                sideTitles: SideTitles(
                                  showTitles: true,
                                  reservedSize: 240,
                                  getTitlesWidget: (value, meta) {
                                    final idx = value.toInt();
                                    if (idx < 0 || idx >= ranking.length) {
                                      return const SizedBox.shrink();
                                    }
                                    final item = ranking[idx];
                                    final isTop3 = idx < 3;
                                    return SideTitleWidget(
                                      meta: meta,
                                      space: 8,
                                      child: Row(
                                        children: [
                                          Container(
                                            width: 32,
                                            height: 32,
                                            decoration: BoxDecoration(
                                              color: isTop3
                                                  ? _rankColors[idx]
                                                  : AppColors.primary
                                                      .withOpacity(0.1),
                                              shape: BoxShape.circle,
                                            ),
                                            child: Center(
                                              child: Text(
                                                '${idx + 1}',
                                                style: TextStyle(
                                                  fontSize: 14,
                                                  fontWeight: FontWeight.bold,
                                                  color: isTop3
                                                      ? Colors.white
                                                      : AppColors.primary,
                                                ),
                                              ),
                                            ),
                                          ),
                                          const SizedBox(width: 12),
                                          Expanded(
                                            child: Column(
                                              crossAxisAlignment:
                                                  CrossAxisAlignment.start,
                                              mainAxisAlignment:
                                                  MainAxisAlignment.center,
                                              children: [
                                                Text(
                                                  item.nombreCompleto,
                                                  style: TextStyle(
                                                      fontSize: 13,
                                                      fontWeight:
                                                          FontWeight.bold,
                                                      color: Colors
                                                          .blueGrey.shade800),
                                                  maxLines: 1,
                                                  overflow:
                                                      TextOverflow.ellipsis,
                                                ),
                                                const SizedBox(height: 2),
                                                Text(
                                                  'DNI: ${item.dni} - ${item.areaNombre}',
                                                  style: TextStyle(
                                                      fontSize: 10,
                                                      color: Colors
                                                          .grey.shade500),
                                                  maxLines: 1,
                                                  overflow:
                                                      TextOverflow.ellipsis,
                                                ),
                                              ],
                                            ),
                                          ),
                                        ],
                                      ),
                                    );
                                  },
                                ),
                              ),
                              rightTitles: AxisTitles(
                                sideTitles: SideTitles(
                                  showTitles: true,
                                  reservedSize: 110,
                                  getTitlesWidget: (value, meta) {
                                    final idx = value.toInt();
                                    if (idx < 0 || idx >= ranking.length) {
                                      return const SizedBox.shrink();
                                    }
                                    final item = ranking[idx];
                                    return SideTitleWidget(
                                      meta: meta,
                                      space: 8,
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.end,
                                        mainAxisAlignment:
                                            MainAxisAlignment.center,
                                        children: [
                                          Text(
                                            'S/. ${item.valorAcumulado.toStringAsFixed(2)}',
                                            style: TextStyle(
                                                fontSize: 13,
                                                fontWeight: FontWeight.bold,
                                                color: Colors
                                                    .blueGrey.shade800),
                                          ),
                                          const SizedBox(height: 2),
                                          Text(
                                            '${item.totalEntregas} entregas',
                                            style: TextStyle(
                                                fontSize: 10,
                                                color: Colors.grey.shade500),
                                          ),
                                          if (item.porcentaje != null) ...[
                                            const SizedBox(height: 2),
                                            Text(
                                              '${item.porcentaje!.toStringAsFixed(1)}% del total',
                                              style: TextStyle(
                                                  fontSize: 10,
                                                  color:
                                                      Colors.grey.shade400),
                                            ),
                                          ],
                                        ],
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
                            barGroups: ranking.asMap().entries.map((e) {
                              final isTouched = e.key == touchedIndex;
                              final barColor = e.key < 3
                                  ? _rankColors[e.key]
                                  : (isTouched
                                      ? Colors.amber
                                      : AppColors.primary.withOpacity(0.85));
                              return BarChartGroupData(
                                x: e.key,
                                barRods: [
                                  BarChartRodData(
                                    toY: e.value.valorAcumulado,
                                    color: barColor,
                                    width: 6,
                                    borderRadius: const BorderRadius.horizontal(
                                        right: Radius.circular(3)),
                                    backDrawRodData:
                                        BackgroundBarChartRodData(
                                      show: true,
                                      toY: maxX,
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
            ],
          ),
        );
      },
    );
  }
}
