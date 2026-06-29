import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../providers/areas_provider.dart';
import '../../../../data/models/trabajador_model.dart';
import '../../../../core/constants/app_colors.dart';
import 'registrar_trabajador_dialog.dart';

class TrabajadoresTab extends StatelessWidget {
  final int areaId;
  final AreasProvider provider;

  const TrabajadoresTab({super.key, required this.areaId, required this.provider});

  @override
  Widget build(BuildContext context) {
    return Column(children: [
      Padding(
        padding: const EdgeInsets.all(16),
        child: SizedBox(
          width: double.infinity,
          child: ElevatedButton.icon(
            onPressed: () => _mostrarRegistro(context),
            icon: const Icon(Icons.person_add_alt_1),
            label: const Text('Agregar Trabajador'),
            style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.info, foregroundColor: Colors.white),
          ),
        ),
      ),
      Expanded(
        child: provider.trabajadores.isEmpty
            ? const Center(child: Text('No hay trabajadores en esta área'))
            : ListView.builder(
                padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                itemCount: provider.trabajadores.length,
                itemBuilder: (_, i) => TrabajadorCard(
                  trabajador: provider.trabajadores[i],
                ),
              ),
      ),
    ]);
  }

  Future<void> _mostrarRegistro(BuildContext context) async {
    final ok = await showDialog<bool>(
      context: context,
      barrierDismissible: false,
      builder: (_) => RegistrarTrabajadorDialog(areaId: areaId),
    );
    if (ok == true && context.mounted) {
      context.read<AreasProvider>().seleccionarArea(areaId);
    }
  }
}

class TrabajadorCard extends StatelessWidget {
  final TrabajadorModel trabajador;
  const TrabajadorCard({super.key, required this.trabajador});

  Color get _estadoColor {
    switch (trabajador.estado) {
      case 'ACTIVO': return AppColors.success;
      case 'SUSPENDIDO': return AppColors.warning;
      default: return AppColors.disabled;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 10),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        child: Row(children: [
          CircleAvatar(
            backgroundColor: AppColors.info.withOpacity(0.1),
            child: Text(
              trabajador.iniciales,
              style: const TextStyle(
                  color: AppColors.info, fontWeight: FontWeight.bold),
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Row(children: [
                Expanded(
                  child: Text(trabajador.nombreCompleto,
                      style: const TextStyle(fontWeight: FontWeight.w600)),
                ),
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
                  decoration: BoxDecoration(
                    color: _estadoColor.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Text(
                    trabajador.estado,
                    style: TextStyle(
                        fontSize: 10,
                        fontWeight: FontWeight.bold,
                        color: _estadoColor),
                  ),
                ),
              ]),
              const SizedBox(height: 3),
              Text('DNI: ${trabajador.dni}',
                  style: TextStyle(fontSize: 12, color: Colors.grey[600])),
              if (trabajador.cargo != null)
                Text(trabajador.cargo!,
                    style: TextStyle(fontSize: 12, color: Colors.grey[500])),
            ]),
          ),
          const SizedBox(width: 8),
          Row(mainAxisSize: MainAxisSize.min, children: [
            _ActionBtn(
              icon: Icons.add_task,
              tooltip: 'Registrar Entrega de EPPs',
              color: AppColors.primary,
              onTap: () => Navigator.pushNamed(
                context,
                '/registrar-entrega',
                arguments: trabajador,
              ),
            ),
            _ActionBtn(
              icon: Icons.badge_outlined,
              tooltip: 'Ver Ficha del Trabajador',
              color: Colors.teal,
              onTap: () => Navigator.pushNamed(
                context,
                '/ficha-trabajador',
                arguments: trabajador,
              ),
            ),
            _ActionBtn(
              icon: Icons.edit_outlined,
              tooltip: 'Editar Trabajador',
              color: Colors.blueGrey,
              onTap: () => showDialog(
                context: context,
                barrierDismissible: false,
                builder: (_) => RegistrarTrabajadorDialog(
                  areaId: trabajador.areaId,
                  trabajadorAEditar: trabajador,
                ),
              ),
            ),
          ]),
        ]),
      ),
    );
  }
}

class _ActionBtn extends StatelessWidget {
  final IconData icon;
  final String tooltip;
  final Color color;
  final VoidCallback onTap;

  const _ActionBtn({
    required this.icon,
    required this.tooltip,
    required this.color,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: tooltip,
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(8),
          child: Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: color.withOpacity(0.08),
              borderRadius: BorderRadius.circular(8),
            ),
            margin: const EdgeInsets.only(left: 4),
            child: Icon(icon, size: 18, color: color),
          ),
        ),
      ),
    );
  }
}
