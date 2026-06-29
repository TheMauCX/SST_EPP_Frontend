import 'package:flutter/material.dart';
import '../../../providers/areas_provider.dart';
import '../../../../core/constants/app_colors.dart';

class AreaStats extends StatelessWidget {
  final AreasProvider provider;
  const AreaStats({super.key, required this.provider});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      color: Colors.grey[50],
      child: Row(children: [
        Expanded(child: _Chip(Icons.people, 'Trabajadores',
            '${provider.totalTrabajadores}', AppColors.info)),
        const SizedBox(width: 12),
        Expanded(child: _Chip(Icons.inventory_2, 'EPPs en área',
            '${provider.totalEppsArea}', AppColors.success)),
        const SizedBox(width: 12),
        Expanded(child: _Chip(Icons.warning_amber, 'Stock bajo',
            '${provider.eppsStockBajo}',
            provider.eppsStockBajo > 0 ? AppColors.error : AppColors.disabled)),
      ]),
    );
  }
}

class _Chip extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;
  final Color color;
  const _Chip(this.icon, this.label, this.value, this.color);

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: color.withOpacity(0.08),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: color.withOpacity(0.3)),
      ),
      child: Column(children: [
        Icon(icon, color: color, size: 20),
        const SizedBox(height: 4),
        Text(value,
            style: TextStyle(
                fontSize: 17, fontWeight: FontWeight.bold, color: color)),
        Text(label,
            style: const TextStyle(fontSize: 10, color: Colors.grey),
            textAlign: TextAlign.center),
      ]),
    );
  }
}
