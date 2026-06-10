// tabs/frecuencia_compras_tab.dart
// Tab 6: EPPs más comprados — Vista Proporcional Horizontal + tabla de frecuencias.

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:sst_epp_web/core/constants/app_colors.dart';
import 'package:sst_epp_web/presentation/providers/reporte_provider.dart';
import '../widgets/dashboard_widgets.dart';

// ══════════════════════════════════════════════════════════════
// TAB 6: Frecuencia de compras (E)
// ══════════════════════════════════════════════════════════════

class FrecuenciaComprasTab extends StatelessWidget {
  const FrecuenciaComprasTab({super.key});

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

              // Gráfico proporcional refactorizado (Top 10)
              FrecuenciaBarChart(items: top),
              
              const SizedBox(height: 24),

              // Tabla completa
              FrecuenciaTabla(items: data.epps),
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

class FrecuenciaBarChart extends StatelessWidget {
  final List<dynamic> items; // Usa el tipo específico de tu modelo en lugar de dynamic si es posible

  const FrecuenciaBarChart({super.key, required this.items});

  @override
  Widget build(BuildContext context) {
    // Encontramos el valor máximo (nº de facturas/compras) para calcular proporciones
    final maxVal = items.isEmpty
        ? 1
        : items.fold<int>(
            0,
            (m, e) => e.vecesComprado > m ? e.vecesComprado : m);

    // Mismo color extraído de la imagen de precios para mantener la coherencia
    const Color barColor = Color(0xFF476A8A);

    return Card(
      elevation: 0,
      color: Colors.grey.shade50,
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
              'Top 10 EPPs con mayor frecuencia de compras',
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
              itemCount: items.length,
              separatorBuilder: (context, index) => const SizedBox(height: 12),
              itemBuilder: (context, index) {
                final item = items[index];
                final veces = item.vecesComprado;
                final fraction = maxVal == 0 ? 0.0 : veces / maxVal;

                return Row(
                  children: [
                    // 1. Nombre del EPP (Ancho fijo)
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
                              height: 18,
                              width: constraints.maxWidth * fraction,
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
                    
                    // 3. Valor (Cantidad de facturas) a la derecha
                    SizedBox(
                      width: 80,
                      child: Text(
                        '$veces facturas',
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
// Tabla completa de frecuencia de compras
// ══════════════════════════════════════════════════════════════

class FrecuenciaTabla extends StatelessWidget {
  final List<dynamic> items;

  const FrecuenciaTabla({super.key, required this.items});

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
                0: FixedColumnWidth(40),
                1: FlexColumnWidth(3),
                2: FlexColumnWidth(1.5),
                3: FlexColumnWidth(1.5),
                4: FlexColumnWidth(2),
              },
              children: [
                TableRow(
                  decoration: BoxDecoration(color: Colors.grey.shade50),
                  children: ['#', 'EPP', 'Facturas', 'Unidades', 'Gasto total']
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
                ...items.asMap().entries.map((e) {
                  final i = e.key;
                  final item = e.value;
                  return TableRow(
                    decoration: BoxDecoration(
                      border: Border(bottom: BorderSide(color: Colors.grey.shade100)),
                    ),
                    children: [
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 14),
                        child: Text('${i + 1}',
                            style: TextStyle(fontSize: 13, color: Colors.grey.shade500)),
                      ),
                      _cell(item.eppNombre),
                      // Badge para las facturas
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                        child: Align(
                          alignment: Alignment.centerLeft,
                          child: Container(
                            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                            decoration: BoxDecoration(
                                color: AppColors.info.withOpacity(0.1),
                                borderRadius: BorderRadius.circular(6)),
                            child: Text('${item.vecesComprado}',
                                style: const TextStyle(
                                    fontSize: 13,
                                    fontWeight: FontWeight.bold,
                                    color: AppColors.info)),
                          ),
                        ),
                      ),
                      _cell('${item.totalUnidadesCompradas}'),
                      _cell(
                        'S/. ${item.gastoTotalHistorico.toStringAsFixed(2)}',
                        bold: true,
                        color: AppColors.success,
                      ),
                    ],
                  );
                }),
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