// tabs/gastos_tab.dart
// Tab 1: Gastos mensuales (HU-14) — LineChart con fl_chart.

import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:provider/provider.dart';
import 'package:sst_epp_web/core/constants/app_colors.dart';
import 'package:sst_epp_web/presentation/providers/reporte_provider.dart';
import 'package:sst_epp_web/data/models/reporte_model.dart';
import '../widgets/dashboard_widgets.dart';

// ══════════════════════════════════════════════════════════════
// TAB 1: Gastos mensuales
// ══════════════════════════════════════════════════════════════

class GastosTab extends StatelessWidget {
  final int meses;
  final int? areaId;
  final ValueChanged<int> onMesesChanged;
  final ValueChanged<int?> onAreaChanged;

  const GastosTab({
    super.key,
    required this.meses,
    required this.areaId,
    required this.onMesesChanged,
    required this.onAreaChanged,
  });

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          DashboardSectionHeader(
            icon: Icons.monetization_on_outlined,
            title: 'Gasto mensual en EPPs',
            subtitle: 'Cantidad entregada × costo unitario por mes',
            trailing: DashboardFiltrosGastos(
              meses: meses,
              areaId: areaId,
              onMesesChanged: onMesesChanged,
              onAreaChanged: onAreaChanged,
            ),
          ),
          const SizedBox(height: 16),
          Consumer<ReporteProvider>(
            builder: (_, rp, __) {
              if (rp.isLoadingGastos) return const DashboardLoadingCard();
              if (rp.gastos == null || rp.gastos!.gastosMensuales.isEmpty) {
                return const DashboardEmptyCard(
                    icon: Icons.bar_chart, message: 'Sin datos de gastos');
              }
              return GastosCardFlChart(
                data: rp.gastos!,
                mesesFiltro: meses,
              );
            },
          ),
        ],
      ),
    );
  }
}

// ══════════════════════════════════════════════════════════════
// TARJETA DE GASTOS — LineChart (curva + degradado)
// ══════════════════════════════════════════════════════════════

class GastosCardFlChart extends StatefulWidget {
  final DashboardGastosResponse data;
  final int mesesFiltro;

  const GastosCardFlChart({
    super.key,
    required this.data,
    required this.mesesFiltro,
  });

  @override
  State<GastosCardFlChart> createState() => _GastosCardFlChartState();
}

class _GastosCardFlChartState extends State<GastosCardFlChart> {
  int touchedSpotIndex = -1;

  @override
  Widget build(BuildContext context) {
    final allMeses = widget.data.gastosMensuales;
    final meses = widget.mesesFiltro < allMeses.length
        ? allMeses.sublist(allMeses.length - widget.mesesFiltro)
        : allMeses;

    final double maxGasto = meses.isEmpty
        ? 0
        : meses.map((g) => g.totalGasto).reduce((a, b) => a > b ? a : b);
    final double maxY = maxGasto == 0 ? 100 : (maxGasto * 1.25).ceilToDouble();
    const double minY = 0;

    final double totalAcumuladoFiltro =
        meses.fold(0.0, (sum, g) => sum + g.totalGasto);

    final spots = meses.asMap().entries.map((e) {
      return FlSpot(e.key.toDouble(), e.value.totalGasto);
    }).toList();

    return Card(
      elevation: 4,
      shadowColor: Colors.black12,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // ── KPIs superiores ──────────────────────────────
            Wrap(
              spacing: 32,
              runSpacing: 16,
              children: [
                DashboardKpiHeader(
                  label: 'Total acumulado',
                  value: 'S/. ${totalAcumuladoFiltro.toStringAsFixed(2)}',
                  color: AppColors.primary,
                  icon: Icons.account_balance_wallet,
                ),
                DashboardKpiHeader(
                  label: 'Filtro actual',
                  value: widget.data.filtroArea,
                  color: Colors.blueGrey,
                  icon: Icons.filter_alt,
                ),
                DashboardKpiHeader(
                  label: 'Periodo',
                  value: '${meses.length} Meses',
                  color: Colors.grey.shade700,
                  icon: Icons.calendar_month,
                ),
              ],
            ),
            const SizedBox(height: 40),

            // ── LineChart ────────────────────────────────────
            SizedBox(
              height: 280,
              child: LineChart(
                LineChartData(
                  minX: 0,
                  maxX: (meses.length - 1).toDouble(),
                  minY: minY,
                  maxY: maxY,

                  // Touch / tooltip
                  lineTouchData: LineTouchData(
                    enabled: true,
                    touchCallback: (event, response) {
                      setState(() {
                        if (!event.isInterestedForInteractions ||
                            response == null ||
                            response.lineBarSpots == null) {
                          touchedSpotIndex = -1;
                          return;
                        }
                        touchedSpotIndex =
                            response.lineBarSpots!.first.spotIndex;
                      });
                    },
                    touchTooltipData: LineTouchTooltipData(
                      getTooltipColor: (_) => Colors.blueGrey.shade900,
                      getTooltipItems: (spots) {
                        return spots.map((spot) {
                          final idx = spot.spotIndex;
                          final mes = meses[idx].mesNombre;
                          return LineTooltipItem(
                            'S/. ${spot.y.toStringAsFixed(2)}\n',
                            const TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.bold,
                              fontSize: 14,
                            ),
                            children: [
                              TextSpan(
                                text: mes,
                                style: const TextStyle(
                                  color: Colors.amber,
                                  fontSize: 12,
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                            ],
                          );
                        }).toList();
                      },
                    ),
                    handleBuiltInTouches: true,
                    getTouchedSpotIndicator: (data, indices) {
                      return indices.map((i) {
                        return TouchedSpotIndicatorData(
                          FlLine(
                            color: AppColors.primary.withOpacity(0.4),
                            strokeWidth: 2,
                            dashArray: [5, 4],
                          ),
                          FlDotData(
                            getDotPainter: (spot, pct, bar, idx) =>
                                FlDotCirclePainter(
                              radius: 7,
                              color: Colors.white,
                              strokeWidth: 3,
                              strokeColor: AppColors.primary,
                            ),
                          ),
                        );
                      }).toList();
                    },
                  ),

                  // Ejes
                  titlesData: FlTitlesData(
                    show: true,
                    bottomTitles: AxisTitles(
                      sideTitles: SideTitles(
                        showTitles: true,
                        reservedSize: 32,
                        interval: 1,
                        getTitlesWidget: (value, meta) {
                          final idx = value.toInt();
                          if (idx < 0 || idx >= meses.length) {
                            return const SizedBox.shrink();
                          }
                          final isTouched = idx == touchedSpotIndex;
                          return SideTitleWidget(
                            meta: meta,
                            space: 8,
                            child: Text(
                              _shortMonth(meses[idx].mesNombre),
                              style: TextStyle(
                                fontSize: 11,
                                fontWeight: isTouched
                                    ? FontWeight.bold
                                    : FontWeight.w500,
                                color: isTouched
                                    ? AppColors.primary
                                    : Colors.grey.shade600,
                              ),
                            ),
                          );
                        },
                      ),
                    ),
                    leftTitles: AxisTitles(
                      sideTitles: SideTitles(
                        showTitles: true,
                        reservedSize: 55,
                        interval: maxY > 0 ? (maxY / 4).ceilToDouble() : 1000,
                        getTitlesWidget: (value, meta) {
                          if (value == 0) return const SizedBox.shrink();
                          return SideTitleWidget(
                            meta: meta,
                            space: 0,
                            child: Text(
                              _formatMonto(value),
                              style: TextStyle(
                                fontSize: 11,
                                color: Colors.grey.shade500,
                              ),
                              textAlign: TextAlign.right,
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

                  // Cuadrícula
                  gridData: FlGridData(
                    show: true,
                    drawVerticalLine: false,
                    checkToShowHorizontalLine: (value) =>
                        maxY > 0 && value % (maxY / 4).ceilToDouble() == 0,
                    getDrawingHorizontalLine: (_) => FlLine(
                      color: Colors.grey.shade200,
                      strokeWidth: 1,
                      dashArray: [6, 4],
                    ),
                  ),

                  // Borde
                  borderData: FlBorderData(
                    show: true,
                    border: Border(
                      bottom: BorderSide(color: Colors.grey.shade300, width: 2),
                      left: const BorderSide(color: Colors.transparent),
                      right: const BorderSide(color: Colors.transparent),
                      top: const BorderSide(color: Colors.transparent),
                    ),
                  ),

                  // La línea con degradado
                  lineBarsData: [
                    LineChartBarData(
                      spots: spots,
                      isCurved: true,
                      curveSmoothness: 0.35,
                      color: AppColors.primary,
                      barWidth: 3,
                      isStrokeCapRound: true,
                      dotData: FlDotData(
                        show: true,
                        getDotPainter: (spot, pct, bar, idx) {
                          final isTouched = idx == touchedSpotIndex;
                          return FlDotCirclePainter(
                            radius: isTouched ? 0 : 4,
                            color: Colors.white,
                            strokeWidth: isTouched ? 0 : 2.5,
                            strokeColor: AppColors.primary,
                          );
                        },
                      ),
                      belowBarData: BarAreaData(
                        show: true,
                        gradient: LinearGradient(
                          begin: Alignment.topCenter,
                          end: Alignment.bottomCenter,
                          colors: [
                            AppColors.primary.withOpacity(0.28),
                            AppColors.primary.withOpacity(0.0),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
                duration: const Duration(milliseconds: 400),
                curve: Curves.easeInOut,
              ),
            ),
          ],
        ),
      ),
    );
  }

  String _formatMonto(double value) {
    if (value >= 1000000) return '${(value / 1000000).toStringAsFixed(1)}M';
    if (value >= 1000) return '${(value / 1000).toStringAsFixed(0)}k';
    return value.toStringAsFixed(0);
  }

  String _shortMonth(String full) {
    if (full.length >= 3) {
      final s = full.substring(0, 3);
      return s[0].toUpperCase() + s.substring(1).toLowerCase();
    }
    return full;
  }
}
