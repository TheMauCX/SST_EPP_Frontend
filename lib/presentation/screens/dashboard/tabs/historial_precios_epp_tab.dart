// ============================================================
// tabs/historial_precios_epp_tab.dart
// Tab: Historial de precios de un EPP — Sprint 5 (B)
// Permite seleccionar un EPP del catálogo y ver la evolución
// de su precio unitario a lo largo de las compras registradas.
// ============================================================

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:sst_epp_web/core/constants/app_colors.dart';
import 'package:sst_epp_web/data/models/catalogo_epp_model.dart';
import 'package:sst_epp_web/data/models/reporte_estadisticas_model.dart';
import 'package:sst_epp_web/presentation/providers/catalogo_provider.dart';
import 'package:sst_epp_web/presentation/providers/reporte_provider.dart';
import '../widgets/dashboard_widgets.dart';

class HistorialPreciosEppTab extends StatefulWidget {
  const HistorialPreciosEppTab({super.key});

  @override
  State<HistorialPreciosEppTab> createState() =>
      _HistorialPreciosEppTabState();
}

class _HistorialPreciosEppTabState extends State<HistorialPreciosEppTab> {
  CatalogoEpp? _eppSeleccionado;
  final _searchCtrl = TextEditingController();
  Key _autocompleteKey = UniqueKey();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      // Cargar catálogo para el selector
      final catProvider = context.read<CatalogoProvider>();
      if (catProvider.catalogoEpps.isEmpty) {
        catProvider.cargarCatalogo();
      }
    });
  }

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  void _seleccionarEpp(CatalogoEpp epp) {
    setState(() => _eppSeleccionado = epp);
    context.read<ReporteProvider>().cargarHistorialPrecios(epp.eppId!);
  }

  void _limpiarSeleccion() {
    setState(() {
      _eppSeleccionado = null;
      _autocompleteKey = UniqueKey();
      _searchCtrl.clear();
    });
  }

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // ── Header ──────────────────────────────────────────
          const DashboardSectionHeader(
            icon: Icons.trending_up_outlined,
            title: 'Historial de precios de un EPP',
            subtitle:
                'Evolución del precio unitario a lo largo de las compras registradas',
          ),
          const SizedBox(height: 16),

          // ── Selector de EPP ──────────────────────────────────
          _SelectorEpp(
            key: _autocompleteKey,
            searchCtrl: _searchCtrl,
            eppSeleccionado: _eppSeleccionado,
            onSeleccionar: _seleccionarEpp,
            onLimpiar: _limpiarSeleccion,
          ),
          const SizedBox(height: 24),

          // ── Contenido condicional ─────────────────────────────
          if (_eppSeleccionado == null)
            _EmptySelector()
          else
            Consumer<ReporteProvider>(
              builder: (_, rp, __) {
                if (rp.isLoadingHistorial) {
                  return const DashboardLoadingCard();
                }
                final data = rp.historialPrecios;
                if (data == null) {
                  return DashboardEmptyCard(
                    icon: Icons.price_change_outlined,
                    message:
                        'Sin historial de precios para "${_eppSeleccionado!.nombreEpp}"',
                  );
                }
                return _HistorialContent(data: data);
              },
            ),
        ],
      ),
    );
  }
}

// ── Selector de EPP con Autocomplete ──────────────────────────

class _SelectorEpp extends StatelessWidget {
  final TextEditingController searchCtrl;
  final CatalogoEpp? eppSeleccionado;
  final ValueChanged<CatalogoEpp> onSeleccionar;
  final VoidCallback onLimpiar;

  const _SelectorEpp({
    super.key,
    required this.searchCtrl,
    required this.eppSeleccionado,
    required this.onSeleccionar,
    required this.onLimpiar,
  });

  @override
  Widget build(BuildContext context) {
    return Consumer<CatalogoProvider>(
      builder: (_, catProvider, __) {
        final activos = catProvider.catalogoEpps
            .where((e) => e.activo && e.eppId != null)
            .toList();

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Selecciona un EPP',
              style: TextStyle(
                fontWeight: FontWeight.w600,
                fontSize: 13,
                color: Colors.grey[700],
              ),
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                Expanded(
                  child: Autocomplete<CatalogoEpp>(
                    displayStringForOption: (e) => e.nombreEpp,
                    optionsBuilder: (v) {
                      if (v.text.isEmpty) return activos;
                      return activos.where((e) => e.nombreEpp
                          .toLowerCase()
                          .contains(v.text.toLowerCase()));
                    },
                    onSelected: onSeleccionar,
                    fieldViewBuilder: (_, ctrl, focus, onSubmit) =>
                        TextFormField(
                      controller: ctrl,
                      focusNode: focus,
                      decoration: InputDecoration(
                        hintText: 'Buscar EPP por nombre…',
                        prefixIcon: const Icon(Icons.search, size: 18),
                        border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(8)),
                        contentPadding: const EdgeInsets.symmetric(
                            horizontal: 16, vertical: 12),
                        filled: true,
                        fillColor: Colors.grey[50],
                        suffixIcon: eppSeleccionado != null
                            ? const Icon(Icons.check_circle,
                                color: Colors.green, size: 18)
                            : null,
                      ),
                    ),
                  ),
                ),
                if (eppSeleccionado != null) ...[
                  const SizedBox(width: 8),
                  IconButton(
                    icon: const Icon(Icons.close),
                    tooltip: 'Limpiar selección',
                    onPressed: onLimpiar,
                    color: Colors.grey[600],
                  ),
                ],
              ],
            ),
            if (eppSeleccionado != null) ...[
              const SizedBox(height: 8),
              Container(
                padding: const EdgeInsets.symmetric(
                    horizontal: 12, vertical: 8),
                decoration: BoxDecoration(
                  color: AppColors.primary.withOpacity(0.06),
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(
                      color: AppColors.primary.withOpacity(0.25)),
                ),
                child: Row(children: [
                  const Icon(Icons.security,
                      size: 16, color: AppColors.primary),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      '${eppSeleccionado!.nombreEpp}  ·  ${eppSeleccionado!.tipoUso}',
                      style: const TextStyle(
                          fontSize: 13,
                          color: AppColors.primary,
                          fontWeight: FontWeight.w500),
                    ),
                  ),
                  if (eppSeleccionado!.fabricante.isNotEmpty)
                    Text(
                      eppSeleccionado!.fabricante,
                      style: TextStyle(
                          fontSize: 11, color: Colors.grey[500]),
                    ),
                ]),
              ),
            ],
          ],
        );
      },
    );
  }
}

// ── Estado vacío (sin EPP seleccionado) ───────────────────────

class _EmptySelector extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(vertical: 60),
      decoration: BoxDecoration(
        color: Colors.grey[50],
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.grey.shade200),
      ),
      child: Column(
        children: [
          Icon(Icons.price_change_outlined,
              size: 56, color: Colors.grey[400]),
          const SizedBox(height: 16),
          Text(
            'Selecciona un EPP para ver su historial de precios',
            style: TextStyle(fontSize: 15, color: Colors.grey[600]),
          ),
          const SizedBox(height: 8),
          Text(
            'Cada punto del gráfico representa una compra registrada',
            style: TextStyle(fontSize: 12, color: Colors.grey[500]),
          ),
        ],
      ),
    );
  }
}

// ── Contenido con historial ────────────────────────────────────

class _HistorialContent extends StatelessWidget {
  final HistorialPreciosEppDTO data;

  const _HistorialContent({required this.data});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        // KPIs estadísticos
        _KpisRow(data: data),
        const SizedBox(height: 20),

        // Gráfico de barras proporcional
        if (data.historial.isNotEmpty) ...[
          _HistorialBarChart(data: data),
          const SizedBox(height: 20),
        ],

        // Tabla de detalle
        _TablaHistorial(data: data),
      ],
    );
  }
}

// ── KPIs ──────────────────────────────────────────────────────

class _KpisRow extends StatelessWidget {
  final HistorialPreciosEppDTO data;

  const _KpisRow({required this.data});

  @override
  Widget build(BuildContext context) {
    final kpis = <_KpiItem>[
      _KpiItem('Precio actual',
          data.precioActual != null
              ? 'S/. ${data.precioActual!.toStringAsFixed(2)}'
              : '—',
          AppColors.primary, Icons.attach_money),
      if (data.precioMinimo != null)
        _KpiItem('Precio mínimo',
            'S/. ${data.precioMinimo!.toStringAsFixed(2)}',
            AppColors.success, Icons.arrow_downward),
      if (data.precioMaximo != null)
        _KpiItem('Precio máximo',
            'S/. ${data.precioMaximo!.toStringAsFixed(2)}',
            AppColors.error, Icons.arrow_upward),
      if (data.precioPromedio != null)
        _KpiItem('Precio promedio',
            'S/. ${data.precioPromedio!.toStringAsFixed(2)}',
            AppColors.info, Icons.bar_chart),
      _KpiItem('Compras registradas',
          '${data.historial.length}',
          Colors.blueGrey, Icons.receipt_long_outlined),
    ];

    return Wrap(
      spacing: 16,
      runSpacing: 12,
      children: kpis
          .map((k) => SizedBox(
                width: 180,
                child: Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: k.color.withOpacity(0.08),
                    borderRadius: BorderRadius.circular(10),
                    border:
                        Border.all(color: k.color.withOpacity(0.25)),
                  ),
                  child: Row(children: [
                    Icon(k.icon, color: k.color, size: 20),
                    const SizedBox(width: 10),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(k.label,
                            style: TextStyle(
                                fontSize: 10, color: Colors.grey[600])),
                        Text(k.value,
                            style: TextStyle(
                                fontSize: 15,
                                fontWeight: FontWeight.bold,
                                color: k.color)),
                      ],
                    ),
                  ]),
                ),
              ))
          .toList(),
    );
  }
}

class _KpiItem {
  final String label;
  final String value;
  final Color color;
  final IconData icon;
  _KpiItem(this.label, this.value, this.color, this.icon);
}

// ── Gráfico de barras proporcional (sin fl_chart) ─────────────

class _HistorialBarChart extends StatelessWidget {
  final HistorialPreciosEppDTO data;

  const _HistorialBarChart({required this.data});

  @override
  Widget build(BuildContext context) {
    final historial = data.historial;
    final precios = historial
        .map((h) => h.costoUnitario?.toDouble() ?? 0.0)
        .toList();
    final maxVal = precios.isEmpty
        ? 1.0
        : precios.reduce((a, b) => a > b ? a : b);
    final precioActual = data.precioActual?.toDouble();

    const barColor = Color(0xFF476A8A);
    const barActualColor = AppColors.primary;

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
            Row(children: [
              Text(
                'Evolución del precio unitario — ${data.eppNombre}',
                style: TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 14,
                    color: Colors.blueGrey.shade800),
              ),
              const Spacer(),
              // Leyenda
              Row(children: [
                Container(
                    width: 12,
                    height: 12,
                    color: barActualColor),
                const SizedBox(width: 4),
                Text('Precio actual',
                    style: TextStyle(
                        fontSize: 11,
                        color: Colors.grey.shade600)),
                const SizedBox(width: 12),
                Container(
                    width: 12,
                    height: 12,
                    color: barColor),
                const SizedBox(width: 4),
                Text('Historial',
                    style: TextStyle(
                        fontSize: 11,
                        color: Colors.grey.shade600)),
              ]),
            ]),
            const SizedBox(height: 24),
            ListView.separated(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: historial.length,
              separatorBuilder: (_, __) => const SizedBox(height: 12),
              itemBuilder: (_, i) {
                final punto = historial[i];
                final costo = punto.costoUnitario?.toDouble() ?? 0.0;
                final fraction =
                    maxVal == 0 ? 0.0 : costo / maxVal;
                final esActual =
                    precioActual != null && costo == precioActual;
                final label = punto.lote ??
                    (punto.fechaAdquisicion != null
                        ? _fmtFecha(punto.fechaAdquisicion.toString())
                        : 'Compra ${i + 1}');

                return Row(children: [
                  SizedBox(
                    width: 150,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          label,
                          style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w500,
                              color: Colors.blueGrey.shade700),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                        if (punto.proveedor != null)
                          Text(
                            punto.proveedor!,
                            style: TextStyle(
                                fontSize: 10,
                                color: Colors.grey.shade500),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: LayoutBuilder(
                      builder: (_, constraints) => Align(
                        alignment: Alignment.centerLeft,
                        child: Container(
                          height: 18,
                          width: constraints.maxWidth * fraction,
                          decoration: BoxDecoration(
                            color: esActual ? barActualColor : barColor,
                            borderRadius: BorderRadius.circular(3),
                          ),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 16),
                  SizedBox(
                    width: 90,
                    child: Text(
                      'S/. ${costo.toStringAsFixed(2)}',
                      textAlign: TextAlign.right,
                      style: TextStyle(
                          fontSize: 13,
                          fontWeight: esActual
                              ? FontWeight.bold
                              : FontWeight.w600,
                          color: esActual
                              ? barActualColor
                              : Colors.blueGrey.shade900),
                    ),
                  ),
                  if (esActual) ...[
                    const SizedBox(width: 6),
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 6, vertical: 2),
                      decoration: BoxDecoration(
                        color: barActualColor.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(4),
                        border: Border.all(
                            color:
                                barActualColor.withOpacity(0.4)),
                      ),
                      child: const Text('actual',
                          style: TextStyle(
                              fontSize: 9,
                              fontWeight: FontWeight.bold,
                              color: barActualColor)),
                    ),
                  ],
                ]);
              },
            ),
          ],
        ),
      ),
    );
  }

  String _fmtFecha(String iso) {
    try {
      final d = DateTime.parse(iso);
      return '${d.day.toString().padLeft(2, '0')}/${d.month.toString().padLeft(2, '0')}/${d.year}';
    } catch (_) {
      return iso.split('T').first;
    }
  }
}

// ── Tabla de detalle ──────────────────────────────────────────

class _TablaHistorial extends StatelessWidget {
  final HistorialPreciosEppDTO data;

  const _TablaHistorial({required this.data});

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
              'Detalle por compra (${data.historial.length} registros)',
              style: TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 14,
                  color: Colors.blueGrey.shade800),
            ),
            const SizedBox(height: 16),
            if (data.historial.isEmpty)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 24),
                child: Center(
                  child: Text(
                    'Sin registros de compra para este EPP',
                    style: TextStyle(color: Colors.grey[500]),
                  ),
                ),
              )
            else
              Table(
                columnWidths: const {
                  0: FlexColumnWidth(2.5),
                  1: FlexColumnWidth(1.5),
                  2: FlexColumnWidth(1.5),
                  3: FlexColumnWidth(2),
                },
                children: [
                  TableRow(
                    decoration: BoxDecoration(
                        color: Colors.grey.shade50),
                    children: ['Lote', 'Costo unit.', 'Adquisición', 'Proveedor']
                        .map((h) => Padding(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 12, vertical: 12),
                              child: Text(h,
                                  style: TextStyle(
                                      fontWeight: FontWeight.w600,
                                      color: Colors.blueGrey.shade700,
                                      fontSize: 12)),
                            ))
                        .toList(),
                  ),
                  ...data.historial.asMap().entries.map((entry) {
                    final i = entry.key;
                    final p = entry.value;
                    final esActual = data.precioActual != null &&
                        p.costoUnitario == data.precioActual;
                    return TableRow(
                      decoration: BoxDecoration(
                        color: esActual
                            ? AppColors.primary.withOpacity(0.04)
                            : null,
                        border: Border(
                            bottom: BorderSide(
                                color: Colors.grey.shade100)),
                      ),
                      children: [
                        _cell(
                            p.lote ?? 'Compra ${i + 1}',
                            bold: esActual,
                            color: esActual
                                ? AppColors.primary
                                : null),
                        _cell(
                            p.costoUnitario != null
                                ? 'S/. ${p.costoUnitario!.toStringAsFixed(2)}'
                                : '—',
                            bold: true,
                            color: esActual
                                ? AppColors.primary
                                : const Color(0xFF1E3A8A)),
                        _cell(_fmtFecha(
                            p.fechaAdquisicion?.toString() ?? '')),
                        _cell(p.proveedor ?? '—'),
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
            color: color ?? Colors.blueGrey.shade800),
        overflow: TextOverflow.ellipsis,
      ),
    );
  }

  String _fmtFecha(String iso) {
    if (iso.isEmpty) return '—';
    try {
      final d = DateTime.parse(iso);
      return '${d.day.toString().padLeft(2, '0')}/${d.month.toString().padLeft(2, '0')}/${d.year}';
    } catch (_) {
      return iso.split('T').first;
    }
  }
}