import 'package:flutter/material.dart';
import '../../../../data/models/area_model.dart';
import '../../../../core/constants/app_colors.dart';

class AreaHeader extends StatelessWidget {
  final AreaModel area;
  const AreaHeader({super.key, required this.area});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [AppColors.primary, AppColors.primary.withOpacity(0.7)],
        ),
      ),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(area.nombreArea,
            style: const TextStyle(
                fontSize: 24, fontWeight: FontWeight.bold, color: Colors.white)),
        if (area.codigoArea != null) ...[
          const SizedBox(height: 4),
          Text('Código: ${area.codigoArea}',
              style:
                  TextStyle(fontSize: 13, color: Colors.white.withOpacity(0.9))),
        ],
        if (area.ubicacion != null) ...[
          const SizedBox(height: 6),
          Row(children: [
            const Icon(Icons.location_on_outlined,
                color: Colors.white, size: 16),
            const SizedBox(width: 4),
            Text(area.ubicacion!,
                style: TextStyle(
                    fontSize: 13, color: Colors.white.withOpacity(0.9))),
          ]),
        ],
        if (area.nombreResponsable != null) ...[
          const SizedBox(height: 8),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.2),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Row(mainAxisSize: MainAxisSize.min, children: [
              const Icon(Icons.person, color: Colors.white, size: 14),
              const SizedBox(width: 6),
              Text('Responsable: ${area.nombreResponsable}',
                  style: const TextStyle(fontSize: 12, color: Colors.white)),
            ]),
          ),
        ],
      ]),
    );
  }
}
