// widgets/dashboard_widgets.dart
// Widgets auxiliares genéricos compartidos entre todos los tabs del dashboard.

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:sst_epp_web/core/constants/app_colors.dart';
import 'package:sst_epp_web/presentation/providers/areas_provider.dart';

// ── Section Header ─────────────────────────────────────────────

class DashboardSectionHeader extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final Widget? trailing;

  const DashboardSectionHeader({
    super.key,
    required this.icon,
    required this.title,
    required this.subtitle,
    this.trailing,
  });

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
                  style: TextStyle(fontSize: 12, color: Colors.grey[600])),
            ],
          ),
        ),
        if (trailing != null) trailing!,
      ],
    );
  }
}

// ── KPI Header con ícono circular ─────────────────────────────

class DashboardKpiHeader extends StatelessWidget {
  final String label;
  final String value;
  final Color color;
  final IconData icon;

  const DashboardKpiHeader({
    super.key,
    required this.label,
    required this.value,
    required this.color,
    required this.icon,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          padding: const EdgeInsets.all(10),
          decoration: BoxDecoration(
            color: color.withOpacity(0.1),
            shape: BoxShape.circle,
          ),
          child: Icon(icon, color: color, size: 24),
        ),
        const SizedBox(width: 12),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              label,
              style: TextStyle(fontSize: 12, color: Colors.grey.shade600),
            ),
            Text(
              value,
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w800,
                color: Colors.blueGrey.shade900,
              ),
            ),
          ],
        ),
      ],
    );
  }
}

// ── KPI Card ──────────────────────────────────────────────────

class DashboardKpiCard extends StatelessWidget {
  final String label;
  final String value;
  final Color color;
  final IconData icon;

  const DashboardKpiCard({
    super.key,
    required this.label,
    required this.value,
    required this.color,
    required this.icon,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: color.withOpacity(0.08),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: color.withOpacity(0.25)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: color, size: 18),
          const SizedBox(height: 6),
          Text(value,
              style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: color)),
          Text(label,
              style: TextStyle(fontSize: 10, color: Colors.grey[600])),
        ],
      ),
    );
  }
}

// ── KPI Small ─────────────────────────────────────────────────

class DashboardKpiSmall extends StatelessWidget {
  final String label;
  final String value;
  final Color color;

  const DashboardKpiSmall({
    super.key,
    required this.label,
    required this.value,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: TextStyle(fontSize: 11, color: Colors.grey[500])),
        Text(value,
            style: TextStyle(
                fontSize: 15, fontWeight: FontWeight.bold, color: color)),
      ],
    );
  }
}

// ── Selector de meses ─────────────────────────────────────────

class DashboardSelectorMeses extends StatelessWidget {
  final int valor;
  final List<int> opciones;
  final ValueChanged<int> onChanged;

  const DashboardSelectorMeses({
    super.key,
    required this.valor,
    required this.opciones,
    required this.onChanged,
  });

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

// ── Filtros de Gastos ─────────────────────────────────────────

class DashboardFiltrosGastos extends StatelessWidget {
  final int meses;
  final int? areaId;
  final ValueChanged<int> onMesesChanged;
  final ValueChanged<int?> onAreaChanged;

  const DashboardFiltrosGastos({
    super.key,
    required this.meses,
    required this.areaId,
    required this.onMesesChanged,
    required this.onAreaChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Consumer<AreasProvider>(
      builder: (_, ap, __) => Wrap(
        spacing: 8,
        crossAxisAlignment: WrapCrossAlignment.center,
        children: [
          DashboardSelectorMeses(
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

// ── Loading Card ──────────────────────────────────────────────

class DashboardLoadingCard extends StatelessWidget {
  const DashboardLoadingCard({super.key});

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

// ── Empty Card ────────────────────────────────────────────────

class DashboardEmptyCard extends StatelessWidget {
  final IconData icon;
  final String message;

  const DashboardEmptyCard({
    super.key,
    required this.icon,
    required this.message,
  });

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(40),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, size: 64, color: Colors.grey[400]),
            const SizedBox(height: 16),
            Text(message,
                style: TextStyle(color: Colors.grey[600], fontSize: 15)),
          ],
        ),
      ),
    );
  }
}
