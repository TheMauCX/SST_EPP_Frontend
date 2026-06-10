// tabs/top_trabajadores_tab.dart
// Tab 5: Top trabajadores con mayor gasto en EPPs — Vista de Lista Proporcional.

import 'package:flutter/material.dart';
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
  
  // Colores extraídos de tu imagen
  static const Color _top1Color = Color(0xFFFFC107); // Amarillo/Oro
  static const Color _barColor = Color(0xFF1E3A8A); // Azul oscuro de las barras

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
        // Obtenemos el valor máximo para calcular la anchura de las barras
        final maxVal = ranking.isEmpty ? 1.0 : ranking.first.valorAcumulado;

        return SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // ---------------- HEADER Y CONTROLES ----------------
              Row(
                children: [
                  const Expanded(
                    child: DashboardSectionHeader(
                      icon: Icons.emoji_events_outlined,
                      title: 'Trabajadores con mayor gasto en EPPs',
                      subtitle: 'Ranking por valor total de EPPs recibidos (cantidad x precio unitario)',
                    ),
                  ),
                  const SizedBox(width: 16),
                  Row(children: [
                    Text('Mostrar top:',
                        style: TextStyle(fontSize: 13, color: Colors.grey[600])),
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

              // KPI total (Estilo de la imagen)
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                decoration: BoxDecoration(
                  color: Colors.blue.shade50,
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: Colors.blue.shade100)
                ),
                child: Row(
                  children: [
                    Icon(Icons.summarize_outlined, color: Colors.blue.shade700, size: 20),
                    const SizedBox(width: 8),
                    Text(
                      'Valor total entregado: S/. ${data.valorTotalEntregado.toStringAsFixed(2)}',
                      style: TextStyle(
                        color: Colors.blue.shade900,
                        fontWeight: FontWeight.bold,
                        fontSize: 14,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 24),

              // ---------------- LISTA DE TRABAJADORES ----------------
              Card(
                elevation: 0,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                  side: BorderSide(color: Colors.grey.shade300),
                ),
                child: ListView.separated(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  itemCount: ranking.length,
                  separatorBuilder: (context, index) => const Divider(height: 1),
                  itemBuilder: (context, index) {
                    final item = ranking[index];
                    final isTop1 = index == 0;
                    // Proporción de esta barra respecto a la mayor
                    final fraction = item.valorAcumulado / maxVal;

                    return Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          // 1. Badge de Ranking
                          Container(
                            width: 32,
                            height: 32,
                            decoration: BoxDecoration(
                              color: isTop1 ? _top1Color : Colors.grey.shade300,
                              shape: BoxShape.circle,
                            ),
                            alignment: Alignment.center,
                            child: Text(
                              '${index + 1}',
                              style: TextStyle(
                                fontSize: 14,
                                fontWeight: FontWeight.bold,
                                color: isTop1 ? Colors.white : Colors.blueGrey.shade700,
                              ),
                            ),
                          ),
                          const SizedBox(width: 16),

                          // 2. Información Central (Nombre, DNI y Barra)
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  item.nombreCompleto,
                                  style: TextStyle(
                                    fontSize: 14,
                                    fontWeight: FontWeight.w600,
                                    color: Colors.blueGrey.shade900,
                                  ),
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  'DNI: ${item.dni}  -  ${item.areaNombre}',
                                  style: TextStyle(
                                    fontSize: 11,
                                    color: Colors.grey.shade500,
                                  ),
                                ),
                                const SizedBox(height: 12),
                                // Barra visual
                                LayoutBuilder(
                                  builder: (context, constraints) {
                                    return Container(
                                      height: 4,
                                      width: constraints.maxWidth * fraction, // Ancho dinámico
                                      decoration: BoxDecoration(
                                        color: isTop1 ? _top1Color : _barColor,
                                        borderRadius: BorderRadius.circular(2),
                                      ),
                                    );
                                  }
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(width: 16),

                          // 3. Valores a la derecha
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.end,
                            children: [
                              Text(
                                'S/. ${item.valorAcumulado.toStringAsFixed(2)}',
                                style: TextStyle(
                                  fontSize: 14,
                                  fontWeight: FontWeight.bold,
                                  color: Colors.blueGrey.shade900,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                '${item.totalEntregas} entregas',
                                style: TextStyle(
                                  fontSize: 11,
                                  color: Colors.grey.shade400,
                                ),
                              ),
                              if (item.porcentaje != null) ...[
                                const SizedBox(height: 2),
                                Text(
                                  '${item.porcentaje!.toStringAsFixed(1)}% del total',
                                  style: TextStyle(
                                    fontSize: 10,
                                    color: Colors.grey.shade400,
                                  ),
                                ),
                              ],
                            ],
                          ),
                        ],
                      ),
                    );
                  },
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}