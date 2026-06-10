// tabs/valorizacion_tab.dart
// Tab 4: Valorización del inventario — PieChart + KPIs + tabla de desglose.

import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:provider/provider.dart';
import 'package:sst_epp_web/core/constants/app_colors.dart';
import 'package:sst_epp_web/presentation/providers/reporte_provider.dart';
import '../widgets/dashboard_widgets.dart';

// ══════════════════════════════════════════════════════════════
// TAB 4: Valorización del inventario (C)
// ══════════════════════════════════════════════════════════════

class ValorizacionTab extends StatefulWidget {
  const ValorizacionTab({super.key});

  @override
  State<ValorizacionTab> createState() => _ValorizacionTabState();
}

class _ValorizacionTabState extends State<ValorizacionTab> {
  int touchedPieIndex = -1;

  // Paleta de colores para el pie chart
  static const _pieColors = [
    Color(0xFF3B82F6),
    Color(0xFF10B981),
    Color(0xFFF59E0B),
    Color(0xFFEF4444),
    Color(0xFF8B5CF6),
    Color(0xFF06B6D4),
    Color(0xFFEC4899),
    Color(0xFFF97316),
  ];

  @override
  Widget build(BuildContext context) {
    return Consumer<ReporteProvider>(
      builder: (_, rp, __) {
        if (rp.isLoadingValor) {
          return const Center(child: CircularProgressIndicator());
        }
        final data = rp.valorInventario;
        if (data == null) {
          return const DashboardEmptyCard(
              icon: Icons.account_balance_wallet_outlined,
              message: 'Sin datos de valorización');
        }

        final topItems = data.detallePorEpp.take(8).toList();

        return SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const DashboardSectionHeader(
                icon: Icons.account_balance_wallet_outlined,
                title: 'Valorización del inventario central',
                subtitle:
                    'Capital inmovilizado en stock: cantidad × costo unitario',
              ),
              const SizedBox(height: 16),

              // KPIs
              Wrap(
                spacing: 32,
                runSpacing: 16,
                children: [
                  DashboardKpiHeader(
                    label: 'Valor total',
                    value:
                        'S/. ${data.valorTotalCentral.toStringAsFixed(2)}',
                    color: AppColors.primary,
                    icon: Icons.attach_money,
                  ),
                  DashboardKpiHeader(
                    label: 'Tipos de EPP',
                    value: '${data.totalEppsEnStock}',
                    color: AppColors.info,
                    icon: Icons.category_outlined,
                  ),
                  DashboardKpiHeader(
                    label: 'Unidades totales',
                    value: '${data.totalUnidadesCentral}',
                    color: AppColors.success,
                    icon: Icons.inventory_2_outlined,
                  ),
                ],
              ),
              const SizedBox(height: 24),

              // PieChart + Leyenda
              if (topItems.isNotEmpty)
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
                          'Distribución del valor por EPP',
                          style: TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 15,
                              color: Colors.blueGrey.shade800),
                        ),
                        const SizedBox(height: 24),
                        LayoutBuilder(builder: (_, c) {
                          final isWide = c.maxWidth > 520;
                          final chart = SizedBox(
                            height: 220,
                            width: isWide ? 220 : double.infinity,
                            child: PieChart(
                              PieChartData(
                                pieTouchData: PieTouchData(
                                  touchCallback: (event, response) {
                                    setState(() {
                                      touchedPieIndex = (!event
                                                  .isInterestedForInteractions ||
                                              response?.touchedSection == null)
                                          ? -1
                                          : response!
                                              .touchedSection!
                                              .touchedSectionIndex;
                                    });
                                  },
                                ),
                                sectionsSpace: 3,
                                centerSpaceRadius: 50,
                                sections: topItems.asMap().entries.map((e) {
                                  final isTouched = e.key == touchedPieIndex;
                                  final pct = e.value.porcentajeValor ?? 0;
                                  return PieChartSectionData(
                                    color: _pieColors[
                                        e.key % _pieColors.length],
                                    value: e.value.valorTotal,
                                    title: '${pct.toStringAsFixed(1)}%',
                                    radius: isTouched ? 68 : 55,
                                    titleStyle: TextStyle(
                                      fontSize: isTouched ? 13 : 11,
                                      fontWeight: FontWeight.bold,
                                      color: Colors.white,
                                    ),
                                    titlePositionPercentageOffset: 0.65,
                                  );
                                }).toList(),
                              ),
                              swapAnimationDuration:
                                  const Duration(milliseconds: 300),
                              swapAnimationCurve: Curves.easeInOut,
                            ),
                          );

                          final legend = Wrap(
                            spacing: 8,
                            runSpacing: 10,
                            children: topItems.asMap().entries.map((e) {
                              final isTouched = e.key == touchedPieIndex;
                              return InkWell(
                                onTap: () => setState(() {
                                  touchedPieIndex = isTouched ? -1 : e.key;
                                }),
                                borderRadius: BorderRadius.circular(8),
                                child: Container(
                                  padding: const EdgeInsets.symmetric(
                                      horizontal: 10, vertical: 6),
                                  decoration: BoxDecoration(
                                    color: isTouched
                                        ? _pieColors[e.key % _pieColors.length]
                                            .withOpacity(0.15)
                                        : Colors.transparent,
                                    borderRadius: BorderRadius.circular(8),
                                    border: Border.all(
                                      color: isTouched
                                          ? _pieColors[
                                              e.key % _pieColors.length]
                                          : Colors.grey.shade200,
                                    ),
                                  ),
                                  child: Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      Container(
                                        width: 12,
                                        height: 12,
                                        decoration: BoxDecoration(
                                          color: _pieColors[
                                              e.key % _pieColors.length],
                                          shape: BoxShape.circle,
                                        ),
                                      ),
                                      const SizedBox(width: 6),
                                      Text(
                                        e.value.eppNombre.length > 20
                                            ? '${e.value.eppNombre.substring(0, 20)}…'
                                            : e.value.eppNombre,
                                        style: TextStyle(
                                          fontSize: 12,
                                          fontWeight: isTouched
                                              ? FontWeight.bold
                                              : FontWeight.normal,
                                          color: Colors.blueGrey.shade700,
                                        ),
                                      ),
                                      const SizedBox(width: 4),
                                      Text(
                                        '(${(e.value.porcentajeValor ?? 0).toStringAsFixed(1)}%)',
                                        style: TextStyle(
                                            fontSize: 11,
                                            color: Colors.grey.shade500),
                                      ),
                                    ],
                                  ),
                                ),
                              );
                            }).toList(),
                          );

                          if (isWide) {
                            return Row(
                              crossAxisAlignment: CrossAxisAlignment.center,
                              children: [
                                chart,
                                const SizedBox(width: 24),
                                Expanded(child: legend),
                              ],
                            );
                          }
                          return Column(children: [
                            chart,
                            const SizedBox(height: 16),
                            legend
                          ]);
                        }),
                      ],
                    ),
                  ),
                ),
              const SizedBox(height: 16),

              // Tabla de desglose
              Card(
                elevation: 2,
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12)),
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text('Desglose por EPP',
                          style: TextStyle(fontWeight: FontWeight.bold)),
                      const SizedBox(height: 12),
                      Table(
                        columnWidths: const {
                          0: FlexColumnWidth(3),
                          1: FlexColumnWidth(1.5),
                          2: FlexColumnWidth(1.5),
                          3: FlexColumnWidth(2),
                          4: FlexColumnWidth(1),
                        },
                        children: [
                          TableRow(
                            decoration:
                                BoxDecoration(color: Colors.grey[100]),
                            children: [
                              'EPP',
                              'Unidades',
                              'Costo unit.',
                              'Valor total',
                              '%'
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
                          ...data.detallePorEpp.map((d) => TableRow(
                                children: [
                                  _tvCell(d.eppNombre),
                                  _tvCell('${d.totalUnidades}'),
                                  _tvCell(d.costoUnitario != null
                                      ? 'S/. ${d.costoUnitario!.toStringAsFixed(2)}'
                                      : '—'),
                                  _tvCell(
                                      'S/. ${d.valorTotal.toStringAsFixed(2)}',
                                      bold: true,
                                      color: AppColors.primary),
                                  _tvCell(d.porcentajeValor != null
                                      ? '${d.porcentajeValor!.toStringAsFixed(1)}%'
                                      : '—'),
                                ],
                              )),
                        ],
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

  Widget _tvCell(String text, {bool bold = false, Color? color}) {
    return Padding(
      padding: const EdgeInsets.all(8),
      child: Text(text,
          style: TextStyle(
              fontSize: 12,
              fontWeight: bold ? FontWeight.bold : FontWeight.normal,
              color: color),
          overflow: TextOverflow.ellipsis),
    );
  }
}
