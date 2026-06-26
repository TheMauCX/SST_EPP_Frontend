import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../../../../core/constants/app_colors.dart';

class FilterSheet extends StatefulWidget {
  final String? proveedorInicial;
  final DateTimeRange? fechaInicial;
  final RangeValues costosInicial;
  final bool isCostosActivoInicial;
  final bool soloConAlertasInicial;
  final double costoRangoMin;
  final double costoRangoMax;
  final Function(String?, DateTimeRange?, RangeValues, bool, bool) onAplicar;

  const FilterSheet({
    super.key,
    this.proveedorInicial,
    this.fechaInicial,
    required this.costosInicial,
    required this.isCostosActivoInicial,
    required this.soloConAlertasInicial,
    this.costoRangoMin = 0,
    this.costoRangoMax = 5000,
    required this.onAplicar,
  });

  @override
  State<FilterSheet> createState() => _FilterSheetState();
}

class _FilterSheetState extends State<FilterSheet> {
  late TextEditingController _provCtrl;
  DateTimeRange? _rangoFechas;
  late RangeValues _rangoCostos;
  late bool _activarCostos;
  late bool _soloAlertas;

  @override
  void initState() {
    super.initState();
    _provCtrl = TextEditingController(text: widget.proveedorInicial);
    _rangoFechas = widget.fechaInicial;
    _rangoCostos = widget.costosInicial;
    _activarCostos = widget.isCostosActivoInicial;
    _soloAlertas = widget.soloConAlertasInicial;
  }

  @override
  void dispose() {
    _provCtrl.dispose();
    super.dispose();
  }

  Future<void> _seleccionarFechas() async {
    final picked = await showDateRangePicker(
      context: context,
      firstDate: DateTime(2020),
      lastDate: DateTime.now(),
      initialDateRange: _rangoFechas,
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: ColorScheme.light(
              primary: AppColors.primary,
              onPrimary: Colors.white,
              onSurface: Colors.black87,
            ),
          ),
          child: child!,
        );
      },
    );
    if (picked != null) {
      setState(() => _rangoFechas = picked);
    }
  }

  @override
  Widget build(BuildContext context) {
    final viewInsets =
        EdgeInsets.only(bottom: MediaQuery.of(context).viewInsets.bottom);

    return Container(
      padding: const EdgeInsets.all(24).add(viewInsets),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text('Filtros Avanzados',
                  style:
                      TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
              IconButton(
                  icon: const Icon(Icons.close),
                  onPressed: () => Navigator.pop(context)),
            ],
          ),
          const Divider(),
          const SizedBox(height: 16),

          // 0. Filtro rápido: Solo con alertas
          Container(
            decoration: BoxDecoration(
              color: _soloAlertas ? Colors.orange[50] : Colors.grey[50],
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                color: _soloAlertas ? Colors.orange[300]! : Colors.grey[300]!,
              ),
            ),
            child: SwitchListTile(
              title: const Text(
                'Solo con alertas de stock',
                style: TextStyle(fontWeight: FontWeight.w600, fontSize: 14),
              ),
              subtitle: Text(
                'Muestra solo EPPs con talla baja o stock crítico',
                style: TextStyle(fontSize: 12, color: Colors.grey[600]),
              ),
              secondary: Icon(
                Icons.warning_amber_rounded,
                color: _soloAlertas ? Colors.orange : Colors.grey,
              ),
              value: _soloAlertas,
              activeColor: Colors.orange,
              onChanged: (val) => setState(() => _soloAlertas = val),
              contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
            ),
          ),
          const SizedBox(height: 24),

          // 1. Filtro por Proveedor
          const Text('Proveedor',
              style: TextStyle(fontWeight: FontWeight.w600)),
          const SizedBox(height: 8),
          TextField(
            controller: _provCtrl,
            decoration: InputDecoration(
              hintText: 'Ej. 3M, MSA...',
              prefixIcon: const Icon(Icons.business),
              border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12)),
              contentPadding: const EdgeInsets.symmetric(vertical: 12),
            ),
          ),
          const SizedBox(height: 24),

          // 2. Filtro por Fecha
          const Text('Fecha de Adquisición',
              style: TextStyle(fontWeight: FontWeight.w600)),
          const SizedBox(height: 8),
          InkWell(
            onTap: _seleccionarFechas,
            borderRadius: BorderRadius.circular(12),
            child: Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                border: Border.all(color: Colors.grey[400]!),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Row(
                children: [
                  const Icon(Icons.calendar_today, color: Colors.grey),
                  const SizedBox(width: 12),
                  Text(
                    _rangoFechas == null
                        ? 'Seleccionar rango de fechas'
                        : '${DateFormat('dd/MM/yyyy').format(_rangoFechas!.start)} - ${DateFormat('dd/MM/yyyy').format(_rangoFechas!.end)}',
                    style: TextStyle(
                      color: _rangoFechas == null
                          ? Colors.grey[600]
                          : Colors.black87,
                      fontWeight: _rangoFechas == null
                          ? FontWeight.normal
                          : FontWeight.w500,
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 24),

          // 3. Filtro por Rango de Costos
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text('Rango de Costos (S/)',
                  style: TextStyle(fontWeight: FontWeight.w600)),
              Switch(
                value: _activarCostos,
                activeColor: AppColors.primary,
                onChanged: (val) => setState(() => _activarCostos = val),
              ),
            ],
          ),
          if (_activarCostos) ...[
            const SizedBox(height: 4),
            RangeSlider(
              values: _rangoCostos,
              min: widget.costoRangoMin,
              max: widget.costoRangoMax,
              divisions: widget.costoRangoMax > widget.costoRangoMin
                  ? ((widget.costoRangoMax - widget.costoRangoMin)
                          .clamp(1, 200)
                          .toInt())
                  : 1,
              activeColor: AppColors.primary,
              inactiveColor: Colors.grey[300],
              labels: RangeLabels(
                'S/ ${_rangoCostos.start.toStringAsFixed(0)}',
                'S/ ${_rangoCostos.end.toStringAsFixed(0)}',
              ),
              onChanged: (values) => setState(() => _rangoCostos = values),
            ),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'S/ ${_rangoCostos.start.toStringAsFixed(0)}',
                  style: const TextStyle(color: Colors.grey, fontSize: 12),
                ),
                Text(
                  'Rango: S/ ${widget.costoRangoMin.toStringAsFixed(0)} – S/ ${widget.costoRangoMax.toStringAsFixed(0)}',
                  style: TextStyle(color: Colors.grey[400], fontSize: 11),
                ),
                Text(
                  'S/ ${_rangoCostos.end.toStringAsFixed(0)}',
                  style: const TextStyle(color: Colors.grey, fontSize: 12),
                ),
              ],
            ),
          ],

          const SizedBox(height: 32),

          // Botones de Acción
          Row(
            children: [
              Expanded(
                child: OutlinedButton(
                  onPressed: () {
                    setState(() {
                      _provCtrl.clear();
                      _rangoFechas = null;
                      // Al limpiar, se restaura el rango completo (dinámico)
                      _rangoCostos = RangeValues(
                          widget.costoRangoMin, widget.costoRangoMax);
                      _activarCostos = false;
                      _soloAlertas = false;
                    });
                  },
                  style: OutlinedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12)),
                  ),
                  child: const Text('Limpiar'),
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: ElevatedButton(
                  onPressed: () {
                    widget.onAplicar(
                        _provCtrl.text, _rangoFechas, _rangoCostos, _activarCostos, _soloAlertas);
                    Navigator.pop(context);
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primary,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12)),
                  ),
                  child: const Text('Aplicar Filtros'),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
        ],
      ),
    );
  }
}
