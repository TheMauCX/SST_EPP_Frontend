// tabs/rotacion_tab.dart
// Tab 2: Rotación de EPPs (HU-15) — BarChart de alta rotación + lista de inmovilizados.

import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:provider/provider.dart';
import 'package:sst_epp_web/core/constants/app_colors.dart';
import 'package:sst_epp_web/presentation/providers/reporte_provider.dart';
import 'package:sst_epp_web/data/models/reporte_model.dart';
import '../widgets/dashboard_widgets.dart';

// ══════════════════════════════════════════════════════════════
// TAB 2: Rotación
// ══════════════════════════════════════════════════════════════

class RotacionTab extends StatelessWidget {
  final int meses;
  final ValueChanged<int> onMesesChanged;

  const RotacionTab({
    super.key,
    required this.meses,
    required this.onMesesChanged,
  });

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          DashboardSectionHeader(
            icon: Icons.rotate_right,
            title: 'Análisis de rotación de EPPs',
            subtitle:
                'Identifica qué EPPs se usan más y cuáles están inmovilizados',
            trailing: DashboardSelectorMeses(
              valor: meses,
              opciones: const [1, 3, 6, 12],
              onChanged: onMesesChanged,
            ),
          ),
          const SizedBox(height: 12),
          Consumer<ReporteProvider>(
            builder: (_, rp, __) {
              if (rp.isLoadingRotacion) return const DashboardLoadingCard();
              if (rp.rotacion == null) {
                return const DashboardEmptyCard(
                    icon: Icons.analytics_outlined,
                    message: 'Sin datos de rotación');
              }
              return RotacionSection(data: rp.rotacion!, meses: meses);
            },
          ),
        ],
      ),
    );
  }
}

// ══════════════════════════════════════════════════════════════
// Sección de rotación: BarChart alta rotación + EPPs inmovilizados
// ══════════════════════════════════════════════════════════════

class RotacionSection extends StatefulWidget {
  final RotacionConsumoResponse data;
  final int meses;

  const RotacionSection({super.key, required this.data, required this.meses});

  @override
  State<RotacionSection> createState() => _RotacionSectionState();
}

class _RotacionSectionState extends State<RotacionSection> {
  int touchedIndex = -1;

  @override
  Widget build(BuildContext context) {
    final alta = widget.data.mayorRotacion.take(10).toList();
    final inmovilizados = widget.data.inmovilizados;
    final maxEntregas = alta.isEmpty ? 1 : alta.first.totalEntregado;
    final maxY = (maxEntregas * 1.25).ceilToDouble();

    return Column(
      children: [
        // BarChart de alta rotación
        if (alta.isNotEmpty)
          Card(
            elevation: 4,
            shadowColor: Colors.black12,
            shape:
                RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(children: [
                    const Icon(Icons.trending_up,
                        color: AppColors.success, size: 20),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text('Mayor rotación',
                              style: TextStyle(
                                  fontWeight: FontWeight.bold, fontSize: 15)),
                          Text('Más entregas en ${widget.meses} mes(es)',
                              style: TextStyle(
                                  fontSize: 12, color: Colors.grey.shade600)),
                        ],
                      ),
                    ),
                  ]),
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
                            getTooltipColor: (_) => Colors.blueGrey.shade900,
                            getTooltipItem: (group, gi, rod, ri) {
                              final item = alta[group.x.toInt()];
                              return BarTooltipItem(
                                '${item.totalEntregado} entregas',
                                const TextStyle(
                                    color: Colors.white,
                                    fontWeight: FontWeight.bold,
                                    fontSize: 13),
                                children: [
                                  TextSpan(
                                    text: '\n${item.nombreEpp}',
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
                          bottomTitles: AxisTitles(
                            sideTitles: SideTitles(
                              showTitles: true,
                              reservedSize: 36,
                              getTitlesWidget: (value, meta) {
                                final idx = value.toInt();
                                if (idx < 0 || idx >= alta.length) {
                                  return const SizedBox.shrink();
                                }
                                final isTouched = idx == touchedIndex;
                                final name = alta[idx].nombreEpp;
                                final short =
                                    name.length > 8 ? name.substring(0, 8) : name;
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
                                          ? AppColors.success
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
                              reservedSize: 30,
                              interval: maxY > 0 ? (maxY / 4).ceilToDouble() : 1,
                              getTitlesWidget: (value, meta) {
                                if (value == 0) return const SizedBox.shrink();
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
                            left: const BorderSide(color: Colors.transparent),
                            right: const BorderSide(color: Colors.transparent),
                            top: const BorderSide(color: Colors.transparent),
                          ),
                        ),
                        barGroups: alta.asMap().entries.map((e) {
                          final isTouched = e.key == touchedIndex;
                          return BarChartGroupData(
                            x: e.key,
                            barRods: [
                              BarChartRodData(
                                toY: e.value.totalEntregado.toDouble(),
                                color: isTouched
                                    ? Colors.amber
                                    : AppColors.success,
                                width: 22,
                                borderRadius: const BorderRadius.vertical(
                                    top: Radius.circular(6)),
                                backDrawRodData: BackgroundBarChartRodData(
                                  show: true,
                                  toY: maxY,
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
          ),
        const SizedBox(height: 16),

        // EPPs inmovilizados
        Card(
          elevation: 2,
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(children: [
                  Icon(Icons.inventory_2_outlined,
                      color: AppColors.warning, size: 20),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text('EPPs inmovilizados',
                            style: TextStyle(
                                fontWeight: FontWeight.bold, fontSize: 14)),
                        Text('Sin entregas en ${widget.meses} mes(es)',
                            style: TextStyle(
                                fontSize: 11, color: Colors.grey.shade600)),
                      ],
                    ),
                  ),
                  Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                    decoration: BoxDecoration(
                      color: AppColors.warning.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Text(
                      '${inmovilizados.length}',
                      style: TextStyle(
                          fontWeight: FontWeight.bold,
                          color: AppColors.warning,
                          fontSize: 14),
                    ),
                  ),
                ]),
                const Divider(height: 16),
                if (inmovilizados.isEmpty)
                  const Padding(
                    padding: EdgeInsets.symmetric(vertical: 16),
                    child: Center(
                      child: Text(
                          '¡Todos los EPPs tuvieron movimiento! ✅',
                          style: TextStyle(color: Colors.green, fontSize: 13),
                          textAlign: TextAlign.center),
                    ),
                  )
                else
                  ...inmovilizados
                      .take(10)
                      .toList()
                      .asMap()
                      .entries
                      .map((e) {
                    final i = e.key;
                    return Container(
                      padding: const EdgeInsets.symmetric(
                          vertical: 8, horizontal: 4),
                      decoration: BoxDecoration(
                        border: i < inmovilizados.length - 1
                            ? Border(
                                bottom: BorderSide(
                                    color: Colors.grey.shade100))
                            : null,
                      ),
                      child: Row(children: [
                        Container(
                          width: 24,
                          height: 24,
                          decoration: BoxDecoration(
                            color: AppColors.warning.withOpacity(0.1),
                            borderRadius: BorderRadius.circular(4),
                          ),
                          child: Center(
                            child: Text('${i + 1}',
                                style: TextStyle(
                                    fontSize: 11,
                                    fontWeight: FontWeight.bold,
                                    color: AppColors.warning)),
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Text(e.value.nombreEpp,
                              style: const TextStyle(fontSize: 13),
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis),
                        ),
                        Icon(Icons.warning_amber_rounded,
                            color: AppColors.warning.withOpacity(0.6),
                            size: 16),
                      ]),
                    );
                  }),
              ],
            ),
          ),
        ),
        const SizedBox(height: 8),
        Text(
          'Período analizado desde: ${widget.data.periodoDesde}',
          style: TextStyle(fontSize: 11, color: Colors.grey.shade500),
        ),
      ],
    );
  }
}
