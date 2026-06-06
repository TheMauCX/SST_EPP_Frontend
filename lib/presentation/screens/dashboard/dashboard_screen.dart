// ============================================================
// dashboard_screen.dart  —  Sprint 4
// HU-14: gráfico de barras de gasto mensual con filtro de área
// HU-15: tablas de EPPs mayor rotación y EPPs inmovilizados
// ============================================================

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../core/constants/app_colors.dart';
import '../../providers/reporte_provider.dart';
import '../../providers/areas_provider.dart';
import '../../../data/models/reporte_model.dart';

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  int _mesesGastos = 12;
  int _mesesRotacion = 3;
  int? _areaFiltro;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final rp = context.read<ReporteProvider>();
      final ap = context.read<AreasProvider>();
      rp.cargarGastos(meses: _mesesGastos);
      rp.cargarRotacion(meses: _mesesRotacion);
      ap.cargarAreas();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Dashboard Financiero'),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            tooltip: 'Recargar',
            onPressed: () {
              context.read<ReporteProvider>()
                ..cargarGastos(meses: _mesesGastos, areaId: _areaFiltro)
                ..cargarRotacion(meses: _mesesRotacion);
            },
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // ── Sección gastos (HU-14) ───────────────────────
            _SectionHeader(
              icon: Icons.monetization_on_outlined,
              title: 'Gasto mensual en EPPs',
              subtitle: 'Cantidad entregada × costo unitario',
              trailing: _FiltrosGastos(
                meses: _mesesGastos,
                areaId: _areaFiltro,
                onMesesChanged: (m) {
                  setState(() => _mesesGastos = m);
                  context.read<ReporteProvider>()
                      .cargarGastos(meses: m, areaId: _areaFiltro);
                },
                onAreaChanged: (id) {
                  setState(() => _areaFiltro = id);
                  context.read<ReporteProvider>()
                      .cargarGastos(meses: _mesesGastos, areaId: id);
                },
              ),
            ),
            const SizedBox(height: 12),
            Consumer<ReporteProvider>(
              builder: (_, rp, __) {
                if (rp.isLoadingGastos) {
                  return const _LoadingCard();
                }
                if (rp.errorMessage != null && rp.gastos == null) {
                  return _ErrorCard(message: rp.errorMessage!);
                }
                final data = rp.gastos;
                if (data == null || data.gastosMensuales.isEmpty) {
                  return const _EmptyCard(
                      icon: Icons.bar_chart,
                      message: 'Sin datos de gastos en el período');
                }
                return _GastosCard(data: data);
              },
            ),

            const SizedBox(height: 32),

            // ── Sección rotación (HU-15) ─────────────────────
            _SectionHeader(
              icon: Icons.rotate_right,
              title: 'Análisis de rotación de EPPs',
              subtitle: 'Identifica qué EPPs se usan más y cuáles están inmovilizados',
              trailing: _SelectorMeses(
                valor: _mesesRotacion,
                opciones: const [1, 3, 6, 12],
                onChanged: (m) {
                  setState(() => _mesesRotacion = m);
                  context.read<ReporteProvider>().cargarRotacion(meses: m);
                },
              ),
            ),
            const SizedBox(height: 12),
            Consumer<ReporteProvider>(
              builder: (_, rp, __) {
                if (rp.isLoadingRotacion) {
                  return const _LoadingCard();
                }
                final data = rp.rotacion;
                if (data == null) {
                  return const _EmptyCard(
                      icon: Icons.analytics_outlined,
                      message: 'Sin datos de rotación');
                }
                return _RotacionSection(
                  data: data,
                  meses: _mesesRotacion,
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}

// ── Gráfico de barras de gastos ───────────────────────────────

class _GastosCard extends StatelessWidget {
  final DashboardGastosResponse data;

  const _GastosCard({required this.data});

  @override
  Widget build(BuildContext context) {
    final maxGasto = data.maxGasto;

    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Totales rápidos
            Wrap(
              spacing: 24,
              runSpacing: 8,
              children: [
                _KpiChip(
                  label: 'Total acumulado',
                  value: 'S/. ${data.totalAcumulado.toStringAsFixed(2)}',
                  color: AppColors.primary,
                ),
                _KpiChip(
                  label: 'Filtro',
                  value: data.filtroArea,
                  color: Colors.blueGrey,
                ),
                _KpiChip(
                  label: 'Meses',
                  value: '${data.gastosMensuales.length}',
                  color: Colors.grey,
                ),
              ],
            ),
            const SizedBox(height: 24),
            // Gráfico de barras manual (sin dependencia externa)
            SizedBox(
              height: 200,
              child: data.gastosMensuales.isEmpty
                  ? const Center(child: Text('Sin datos'))
                  : _BarChart(
                      items: data.gastosMensuales,
                      maxValue: maxGasto,
                    ),
            ),
          ],
        ),
      ),
    );
  }
}

class _BarChart extends StatelessWidget {
  final List<GastoMensualDTO> items;
  final double maxValue;

  const _BarChart({required this.items, required this.maxValue});

  @override
  Widget build(BuildContext context) {
    if (maxValue == 0) {
      return const Center(
          child: Text('Sin gastos registrados',
              style: TextStyle(color: Colors.grey)));
    }

    return Row(
      crossAxisAlignment: CrossAxisAlignment.end,
      children: items.map((g) {
        final ratio = maxValue > 0 ? g.totalGasto / maxValue : 0.0;
        return Expanded(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 3),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                // Valor encima de la barra
                if (g.totalGasto > 0)
                  Text(
                    'S/.${_fmt(g.totalGasto)}',
                    style: const TextStyle(
                        fontSize: 9, fontWeight: FontWeight.bold),
                    textAlign: TextAlign.center,
                  ),
                const SizedBox(height: 2),
                // Barra
                AnimatedContainer(
                  duration: const Duration(milliseconds: 600),
                  height: ratio * 160,
                  decoration: BoxDecoration(
                    color: AppColors.primary.withOpacity(0.8),
                    borderRadius: const BorderRadius.vertical(
                        top: Radius.circular(4)),
                  ),
                ),
                const SizedBox(height: 4),
                // Etiqueta mes
                Text(
                  _shortMonth(g.mesNombre),
                  style: const TextStyle(
                      fontSize: 10, color: Colors.grey),
                  textAlign: TextAlign.center,
                ),
              ],
            ),
          ),
        );
      }).toList(),
    );
  }

  String _fmt(double v) {
    if (v >= 1000) return '${(v / 1000).toStringAsFixed(1)}k';
    return v.toStringAsFixed(0);
  }

  String _shortMonth(String full) {
    return full.length >= 3 ? full.substring(0, 3) : full;
  }
}

// ── Sección rotación ──────────────────────────────────────────

class _RotacionSection extends StatelessWidget {
  final RotacionConsumoResponse data;
  final int meses;

  const _RotacionSection({required this.data, required this.meses});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Mayor rotación
            Expanded(
              child: _RotacionTable(
                title: 'Mayor rotación',
                subtitle: 'Más entregas en $meses mes(es)',
                icon: Icons.trending_up,
                iconColor: AppColors.success,
                items: data.mayorRotacion
                    .take(10)
                    .map((e) => _RotItem(
                          nombre: e.nombreEpp,
                          badge: '${e.totalEntregado} entregas',
                          color: AppColors.success,
                        ))
                    .toList(),
                empty: 'Sin datos de rotación',
              ),
            ),
            const SizedBox(width: 16),
            // Inmovilizados
            Expanded(
              child: _RotacionTable(
                title: 'EPPs inmovilizados',
                subtitle: 'Sin entregas en $meses mes(es)',
                icon: Icons.inventory_2_outlined,
                iconColor: AppColors.warning,
                items: data.inmovilizados
                    .take(10)
                    .map((e) => _RotItem(
                          nombre: e.nombreEpp,
                          badge: '0 entregas',
                          color: AppColors.warning,
                        ))
                    .toList(),
                empty: '¡Todos los EPPs tuvieron movimiento!',
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        Text(
          'Período analizado desde: ${data.periodoDesde}',
          style: TextStyle(fontSize: 11, color: Colors.grey[500]),
        ),
      ],
    );
  }
}

class _RotItem {
  final String nombre;
  final String badge;
  final Color color;

  const _RotItem(
      {required this.nombre, required this.badge, required this.color});
}

class _RotacionTable extends StatelessWidget {
  final String title;
  final String subtitle;
  final IconData icon;
  final Color iconColor;
  final List<_RotItem> items;
  final String empty;

  const _RotacionTable({
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.iconColor,
    required this.items,
    required this.empty,
  });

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
            Row(
              children: [
                Icon(icon, color: iconColor, size: 20),
                const SizedBox(width: 8),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(title,
                          style: const TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 14)),
                      Text(subtitle,
                          style: TextStyle(
                              fontSize: 11, color: Colors.grey[600])),
                    ],
                  ),
                ),
              ],
            ),
            const Divider(height: 16),
            if (items.isEmpty)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 16),
                child: Center(
                  child: Text(empty,
                      style: TextStyle(
                          color: Colors.grey[500], fontSize: 13),
                      textAlign: TextAlign.center),
                ),
              )
            else
              ...items.asMap().entries.map((entry) {
                final i = entry.key;
                final item = entry.value;
                return Container(
                  padding:
                      const EdgeInsets.symmetric(vertical: 8, horizontal: 4),
                  decoration: BoxDecoration(
                    border: i < items.length - 1
                        ? Border(
                            bottom: BorderSide(
                                color: Colors.grey.shade100))
                        : null,
                  ),
                  child: Row(
                    children: [
                      Container(
                        width: 24,
                        height: 24,
                        decoration: BoxDecoration(
                          color: item.color.withOpacity(0.1),
                          borderRadius: BorderRadius.circular(4),
                        ),
                        child: Center(
                          child: Text(
                            '${i + 1}',
                            style: TextStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.bold,
                                color: item.color),
                          ),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          item.nombre,
                          style: const TextStyle(fontSize: 13),
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 7, vertical: 3),
                        decoration: BoxDecoration(
                          color: item.color.withOpacity(0.1),
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Text(
                          item.badge,
                          style: TextStyle(
                              fontSize: 10,
                              fontWeight: FontWeight.bold,
                              color: item.color),
                        ),
                      ),
                    ],
                  ),
                );
              }).toList(),
          ],
        ),
      ),
    );
  }
}

// ── Widgets de apoyo ──────────────────────────────────────────

class _SectionHeader extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final Widget? trailing;

  const _SectionHeader(
      {required this.icon,
      required this.title,
      required this.subtitle,
      this.trailing});

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, color: AppColors.primary, size: 22),
        const SizedBox(width: 10),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(title,
                  style: const TextStyle(
                      fontSize: 18, fontWeight: FontWeight.bold)),
              Text(subtitle,
                  style:
                      TextStyle(fontSize: 12, color: Colors.grey[600])),
            ],
          ),
        ),
        if (trailing != null) trailing!,
      ],
    );
  }
}

class _KpiChip extends StatelessWidget {
  final String label;
  final String value;
  final Color color;

  const _KpiChip(
      {required this.label,
      required this.value,
      required this.color});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label,
            style: TextStyle(fontSize: 11, color: Colors.grey[500])),
        Text(value,
            style: TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.bold,
                color: color)),
      ],
    );
  }
}

class _SelectorMeses extends StatelessWidget {
  final int valor;
  final List<int> opciones;
  final ValueChanged<int> onChanged;

  const _SelectorMeses(
      {required this.valor,
      required this.opciones,
      required this.onChanged});

  @override
  Widget build(BuildContext context) {
    return DropdownButton<int>(
      value: valor,
      underline: const SizedBox(),
      style: const TextStyle(fontSize: 13, color: Colors.black87),
      items: opciones
          .map((m) => DropdownMenuItem(
              value: m, child: Text('$m mes${m > 1 ? 'es' : ''}')))
          .toList(),
      onChanged: (v) => v != null ? onChanged(v) : null,
    );
  }
}

class _FiltrosGastos extends StatelessWidget {
  final int meses;
  final int? areaId;
  final ValueChanged<int> onMesesChanged;
  final ValueChanged<int?> onAreaChanged;

  const _FiltrosGastos(
      {required this.meses,
      required this.areaId,
      required this.onMesesChanged,
      required this.onAreaChanged});

  @override
  Widget build(BuildContext context) {
    return Consumer<AreasProvider>(
      builder: (_, ap, __) => Wrap(
        spacing: 8,
        crossAxisAlignment: WrapCrossAlignment.center,
        children: [
          _SelectorMeses(
            valor: meses,
            opciones: const [3, 6, 12, 24],
            onChanged: onMesesChanged,
          ),
          DropdownButton<int?>(
            value: areaId,
            underline: const SizedBox(),
            style: const TextStyle(fontSize: 13, color: Colors.black87),
            hint: const Text('Todas las áreas',
                style: TextStyle(fontSize: 13)),
            items: [
              const DropdownMenuItem<int?>(
                  value: null, child: Text('Todas las áreas')),
              ...ap.areas.map((a) => DropdownMenuItem<int?>(
                    value: a.areaId,
                    child: Text(a.nombreArea,
                        overflow: TextOverflow.ellipsis),
                  )),
            ],
            onChanged: onAreaChanged,
          ),
        ],
      ),
    );
  }
}

class _LoadingCard extends StatelessWidget {
  const _LoadingCard();

  @override
  Widget build(BuildContext context) {
    return const Card(
      child: Padding(
        padding: EdgeInsets.all(40),
        child: Center(child: CircularProgressIndicator()),
      ),
    );
  }
}

class _EmptyCard extends StatelessWidget {
  final IconData icon;
  final String message;

  const _EmptyCard({required this.icon, required this.message});

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(40),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, size: 48, color: Colors.grey[400]),
            const SizedBox(height: 12),
            Text(message,
                style: TextStyle(color: Colors.grey[600], fontSize: 14)),
          ],
        ),
      ),
    );
  }
}

class _ErrorCard extends StatelessWidget {
  final String message;

  const _ErrorCard({required this.message});

  @override
  Widget build(BuildContext context) {
    return Card(
      color: AppColors.error.withOpacity(0.05),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Row(
          children: [
            const Icon(Icons.error_outline, color: AppColors.error),
            const SizedBox(width: 12),
            Expanded(
              child: Text(message,
                  style: const TextStyle(color: AppColors.error)),
            ),
          ],
        ),
      ),
    );
  }
}
