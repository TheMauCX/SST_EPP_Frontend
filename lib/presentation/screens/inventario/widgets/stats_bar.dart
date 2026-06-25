import 'package:flutter/material.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../providers/inventario_provider.dart';

class StatsBar extends StatelessWidget {
  final InventarioProvider provider;

  const StatsBar({super.key, required this.provider});

  @override
  Widget build(BuildContext context) {
    final totalEpps = provider.totalElementos;
    final enPagina = provider.inventarioAgrupado.length;
    final critico = provider.totalCritico;
    final tallaBaja = provider.totalTallaBaja;
    final cargando = provider.isLoadingAlertas;

    return Container(
      width: double.infinity,
      color: Colors.white,
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.end,
        children: [
          StatChip(
            icon: Icons.inventory_2_outlined,
            iconColor: AppColors.primary,
            value: '$totalEpps',
            label: 'Tipos de EPPs',
            loading: provider.isLoading,
          ),
          const SizedBox(width: 20),
          StatChip(
            icon: Icons.format_list_bulleted,
            iconColor: AppColors.info,
            value: '$enPagina',
            label: 'En página',
            loading: provider.isLoading,
          ),
          const SizedBox(width: 20),
          if (tallaBaja > 0) ...[
            StatChip(
              icon: Icons.warning_amber_rounded,
              iconColor: Colors.orange,
              value: '$tallaBaja',
              label: 'Talla baja',
              loading: cargando,
            ),
            const SizedBox(width: 20),
          ],
          StatChip(
            icon: Icons.error_outline,
            iconColor: AppColors.error,
            value: '$critico',
            label: 'Stock crítico',
            loading: cargando,
          ),
        ],
      ),
    );
  }
}

class StatChip extends StatelessWidget {
  final IconData icon;
  final Color iconColor;
  final String value;
  final String label;
  final bool loading;

  const StatChip({
    super.key,
    required this.icon,
    required this.iconColor,
    required this.value,
    required this.label,
    this.loading = false,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 18, color: iconColor),
        const SizedBox(width: 6),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            loading
                ? SizedBox(
                    width: 28,
                    height: 14,
                    child: LinearProgressIndicator(
                      color: iconColor,
                      backgroundColor: iconColor.withOpacity(0.15),
                    ),
                  )
                : Text(
                    value,
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: iconColor,
                    ),
                  ),
            Text(
              label,
              style: TextStyle(fontSize: 10, color: Colors.grey[600]),
            ),
          ],
        ),
      ],
    );
  }
}
