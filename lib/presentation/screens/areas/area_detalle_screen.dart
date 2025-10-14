// lib/presentation/screens/areas/area_detalle_screen.dart

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/areas_provider.dart';
import '../../providers/inventario_provider.dart';
import '../../../core/constants/app_colors.dart';

class AreaDetalleScreen extends StatefulWidget {
  final int areaId;

  const AreaDetalleScreen({super.key, required this.areaId});

  @override
  State<AreaDetalleScreen> createState() => _AreaDetalleScreenState();
}

class _AreaDetalleScreenState extends State<AreaDetalleScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<AreasProvider>().seleccionarArea(widget.areaId);
    });
  }

  // Método _showNotification eliminado - no se usa en este screen
  // Las notificaciones se manejan directamente en el diálogo _AgregarEppDialog

  void _mostrarDialogoAgregarEpp(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => _AgregarEppDialog(areaId: widget.areaId),
    );
  }

  void _mostrarTrabajadores(BuildContext context) {
    final provider = context.read<AreasProvider>();
    
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) => DraggableScrollableSheet(
        initialChildSize: 0.7,
        minChildSize: 0.5,
        maxChildSize: 0.95,
        expand: false,
        builder: (context, scrollController) {
          return Column(
            children: [
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: AppColors.primary.withOpacity(0.1),
                  borderRadius: const BorderRadius.vertical(
                    top: Radius.circular(20),
                  ),
                ),
                child: Row(
                  children: [
                    const Icon(Icons.people, color: AppColors.primary),
                    const SizedBox(width: 12),
                    const Text(
                      'Trabajadores del Área',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const Spacer(),
                    IconButton(
                      icon: const Icon(Icons.close),
                      onPressed: () => Navigator.pop(context),
                    ),
                  ],
                ),
              ),
              Expanded(
                child: provider.trabajadores.isEmpty
                    ? Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(
                              Icons.person_off_outlined,
                              size: 64,
                              color: Colors.grey[400],
                            ),
                            const SizedBox(height: 16),
                            Text(
                              'No hay trabajadores en esta área',
                              style: TextStyle(
                                color: Colors.grey[600],
                                fontSize: 16,
                              ),
                            ),
                          ],
                        ),
                      )
                    : ListView.builder(
                        controller: scrollController,
                        padding: const EdgeInsets.all(16),
                        itemCount: provider.trabajadores.length,
                        itemBuilder: (context, index) {
                          final trabajador = provider.trabajadores[index];
                          return Card(
                            margin: const EdgeInsets.only(bottom: 12),
                            child: ListTile(
                              leading: CircleAvatar(
                                backgroundColor:
                                    AppColors.primary.withOpacity(0.1),
                                child: Text(
                                  trabajador.nombres[0] +
                                      trabajador.apellidos[0],
                                  style: const TextStyle(
                                    color: AppColors.primary,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ),
                              title: Text(
                                trabajador.nombreCompleto,
                                style: const TextStyle(
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                              subtitle: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text('DNI: ${trabajador.dni}'),
                                  if (trabajador.puesto != null)
                                    Text('Puesto: ${trabajador.puesto}'),
                                ],
                              ),
                              trailing: Icon(
                                trabajador.activo
                                    ? Icons.check_circle
                                    : Icons.cancel,
                                color: trabajador.activo
                                    ? AppColors.success
                                    : AppColors.error,
                              ),
                            ),
                          );
                        },
                      ),
              ),
            ],
          );
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Detalles del Área'),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: () {
              context.read<AreasProvider>().seleccionarArea(widget.areaId);
            },
          ),
        ],
      ),
      body: Consumer<AreasProvider>(
        builder: (context, provider, _) {
          if (provider.isLoadingDetalle) {
            return const Center(child: CircularProgressIndicator());
          }

          if (provider.errorMessage != null) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.error_outline,
                    size: 64,
                    color: Colors.grey[400],
                  ),
                  const SizedBox(height: 16),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 32),
                    child: Text(
                      provider.errorMessage!,
                      style: TextStyle(
                        color: Colors.grey[600],
                        fontSize: 16,
                      ),
                      textAlign: TextAlign.center,
                    ),
                  ),
                  const SizedBox(height: 24),
                  ElevatedButton.icon(
                    onPressed: () =>
                        provider.seleccionarArea(widget.areaId),
                    icon: const Icon(Icons.refresh),
                    label: const Text('Reintentar'),
                  ),
                ],
              ),
            );
          }

          final area = provider.areaSeleccionada;
          if (area == null) {
            return const Center(child: Text('Área no encontrada'));
          }

          return SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Información del área
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(24),
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: [
                        AppColors.primary,
                        AppColors.primary.withOpacity(0.7),
                      ],
                    ),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        area.nombreArea,
                        style: const TextStyle(
                          fontSize: 28,
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                        ),
                      ),
                      if (area.codigoArea != null) ...[
                        const SizedBox(height: 8),
                        Text(
                          'Código: ${area.codigoArea}',
                          style: TextStyle(
                            fontSize: 16,
                            color: Colors.white.withOpacity(0.9),
                          ),
                        ),
                      ],
                      if (area.ubicacion != null) ...[
                        const SizedBox(height: 4),
                        Row(
                          children: [
                            const Icon(
                              Icons.location_on_outlined,
                              color: Colors.white,
                              size: 20,
                            ),
                            const SizedBox(width: 4),
                            Text(
                              area.ubicacion!,
                              style: TextStyle(
                                fontSize: 14,
                                color: Colors.white.withOpacity(0.9),
                              ),
                            ),
                          ],
                        ),
                      ],
                      if (area.descripcion != null) ...[
                        const SizedBox(height: 12),
                        Text(
                          area.descripcion!,
                          style: TextStyle(
                            fontSize: 14,
                            color: Colors.white.withOpacity(0.8),
                          ),
                        ),
                      ],
                    ],
                  ),
                ),

                // Jefe de área responsable
                if (area.nombreResponsable != null)
                  Container(
                    margin: const EdgeInsets.all(16),
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                        color: AppColors.primary.withOpacity(0.2),
                      ),
                    ),
                    child: Row(
                      children: [
                        CircleAvatar(
                          backgroundColor: AppColors.primary.withOpacity(0.1),
                          radius: 28,
                          child: const Icon(
                            Icons.person,
                            color: AppColors.primary,
                            size: 32,
                          ),
                        ),
                        const SizedBox(width: 16),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text(
                                'Jefe de Área',
                                style: TextStyle(
                                  fontSize: 12,
                                  color: Colors.grey,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                area.nombreResponsable!,
                                style: const TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),

                // Estadísticas
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: Row(
                    children: [
                      Expanded(
                        child: _InfoCard(
                          icon: Icons.people,
                          label: 'Trabajadores',
                          value: '${provider.totalTrabajadores}',
                          color: AppColors.info,
                          onTap: () => _mostrarTrabajadores(context),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: _InfoCard(
                          icon: Icons.inventory_2,
                          label: 'EPPs Asignados',
                          value: '${provider.totalEppsArea}',
                          color: AppColors.success,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: _InfoCard(
                          icon: Icons.warning_amber,
                          label: 'Stock Bajo',
                          value: '${provider.eppsStockBajo}',
                          color: AppColors.error,
                        ),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 24),

                // Inventario del área
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text(
                        'Inventario del Área',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      ElevatedButton.icon(
                        onPressed: () => _mostrarDialogoAgregarEpp(context),
                        icon: const Icon(Icons.add),
                        label: const Text('Agregar EPP'),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppColors.primary,
                          foregroundColor: Colors.white,
                        ),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 12),

                // Lista de inventario
                if (provider.inventarioArea.isEmpty)
                  Container(
                    margin: const EdgeInsets.all(16),
                    padding: const EdgeInsets.all(32),
                    decoration: BoxDecoration(
                      color: Colors.grey[100],
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Center(
                      child: Column(
                        children: [
                          Icon(
                            Icons.inventory_2_outlined,
                            size: 48,
                            color: Colors.grey[400],
                          ),
                          const SizedBox(height: 12),
                          Text(
                            'No hay EPPs asignados a esta área',
                            style: TextStyle(
                              color: Colors.grey[600],
                              fontSize: 14,
                            ),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            'Agrega EPPs desde el inventario central',
                            style: TextStyle(
                              color: Colors.grey[500],
                              fontSize: 12,
                            ),
                          ),
                        ],
                      ),
                    ),
                  )
                else
                  ListView.builder(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    itemCount: provider.inventarioArea.length,
                    itemBuilder: (context, index) {
                      final item = provider.inventarioArea[index];
                      final stockBajo =
                          item.cantidadActual < item.cantidadMinima;

                      return Card(
                        margin: const EdgeInsets.only(bottom: 12),
                        child: ListTile(
                          leading: CircleAvatar(
                            backgroundColor: stockBajo
                                ? AppColors.error.withOpacity(0.1)
                                : AppColors.success.withOpacity(0.1),
                            child: Icon(
                              Icons.shield_outlined,
                              color: stockBajo
                                  ? AppColors.error
                                  : AppColors.success,
                            ),
                          ),
                          title: Text(
                            item.nombreEpp,
                            style: const TextStyle(
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          subtitle: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text('Código: ${item.codigoEpp}'),
                              if (item.ubicacion != null)
                                Text('Ubicación: ${item.ubicacion}'),
                            ],
                          ),
                          trailing: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            crossAxisAlignment: CrossAxisAlignment.end,
                            children: [
                              Text(
                                '${item.cantidadActual}',
                                style: TextStyle(
                                  fontSize: 20,
                                  fontWeight: FontWeight.bold,
                                  color: stockBajo
                                      ? AppColors.error
                                      : AppColors.success,
                                ),
                              ),
                              Text(
                                'Mín: ${item.cantidadMinima}',
                                style: TextStyle(
                                  fontSize: 12,
                                  color: Colors.grey[600],
                                ),
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  ),

                const SizedBox(height: 24),
              ],
            ),
          );
        },
      ),
    );
  }
}

class _InfoCard extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;
  final Color color;
  final VoidCallback? onTap;

  const _InfoCard({
    required this.icon,
    required this.label,
    required this.value,
    required this.color,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: color.withOpacity(0.1),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: color.withOpacity(0.3),
          ),
        ),
        child: Column(
          children: [
            Icon(icon, color: color, size: 28),
            const SizedBox(height: 8),
            Text(
              value,
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: color,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              label,
              style: TextStyle(
                fontSize: 12,
                color: Colors.grey[600],
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
}

// Diálogo para agregar EPP al área
class _AgregarEppDialog extends StatefulWidget {
  final int areaId;

  const _AgregarEppDialog({required this.areaId});

  @override
  State<_AgregarEppDialog> createState() => _AgregarEppDialogState();
}

class _AgregarEppDialogState extends State<_AgregarEppDialog> {
  final _formKey = GlobalKey<FormState>();
  final _cantidadActualController = TextEditingController();
  final _cantidadMinimaController = TextEditingController();
  final _cantidadMaximaController = TextEditingController();
  final _observacionesController = TextEditingController();
  int? _eppSeleccionado;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<InventarioProvider>().cargarCatalogos();
    });
  }

  @override
  void dispose() {
    _cantidadActualController.dispose();
    _cantidadMinimaController.dispose();
    _cantidadMaximaController.dispose();
    _observacionesController.dispose();
    super.dispose();
  }

  Future<void> _agregarEpp() async {
    if (!_formKey.currentState!.validate()) return;
    if (_eppSeleccionado == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Selecciona un EPP')),
      );
      return;
    }

    final areasProvider = context.read<AreasProvider>();
    final success = await areasProvider.agregarEppAlArea(
      areaId: widget.areaId,
      eppId: _eppSeleccionado!,
      cantidadActual: int.parse(_cantidadActualController.text),
      cantidadMinima: int.parse(_cantidadMinimaController.text),
      cantidadMaxima: _cantidadMaximaController.text.isNotEmpty
          ? int.parse(_cantidadMaximaController.text)
          : null,
      observaciones: _observacionesController.text.isNotEmpty
          ? _observacionesController.text
          : null,
    );

    if (!mounted) return;

    if (success) {
      Navigator.pop(context);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Row(
            children: [
              const Icon(Icons.check_circle_outline, color: Colors.white),
              const SizedBox(width: 12),
              Text(areasProvider.successMessage ?? 'EPP agregado correctamente'),
            ],
          ),
          backgroundColor: AppColors.success,
          behavior: SnackBarBehavior.floating,
        ),
      );
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Row(
            children: [
              const Icon(Icons.error_outline, color: Colors.white),
              const SizedBox(width: 12),
              Expanded(
                child: Text(areasProvider.errorMessage ??
                    'Error al agregar EPP'),
              ),
            ],
          ),
          backgroundColor: AppColors.error,
          behavior: SnackBarBehavior.floating,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
      ),
      child: Container(
        constraints: const BoxConstraints(maxWidth: 500),
        padding: const EdgeInsets.all(24),
        child: Form(
          key: _formKey,
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Agregar EPP al Área',
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  'Selecciona un EPP disponible del inventario central',
                  style: TextStyle(
                    fontSize: 14,
                    color: Colors.grey[600],
                  ),
                ),
                const SizedBox(height: 24),

                // Selector de EPP
                Consumer<InventarioProvider>(
                  builder: (context, provider, _) {
                    if (provider.catalogos.isEmpty) {
                      return const Center(
                        child: Padding(
                          padding: EdgeInsets.all(16),
                          child: CircularProgressIndicator(),
                        ),
                      );
                    }

                    return DropdownButtonFormField<int>(
                      decoration: const InputDecoration(
                        labelText: 'EPP *',
                        border: OutlineInputBorder(),
                      ),
                      value: _eppSeleccionado,
                      items: provider.catalogos.map((catalogo) {
                        return DropdownMenuItem(
                          value: catalogo.catalogoEppId,
                          child: Text(
                            '${catalogo.nombreEpp} (${catalogo.codigoIdentificacion})',
                          ),
                        );
                      }).toList(),
                      onChanged: (value) {
                        setState(() {
                          _eppSeleccionado = value;
                        });
                      },
                      validator: (value) {
                        if (value == null) {
                          return 'Selecciona un EPP';
                        }
                        return null;
                      },
                    );
                  },
                ),

                const SizedBox(height: 16),

                // Cantidad actual
                TextFormField(
                  controller: _cantidadActualController,
                  decoration: const InputDecoration(
                    labelText: 'Cantidad actual *',
                    helperText: 'Cantidad inicial a asignar al área',
                    border: OutlineInputBorder(),
                  ),
                  keyboardType: TextInputType.number,
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return 'Ingresa la cantidad actual';
                    }
                    if (int.tryParse(value) == null || int.parse(value) < 0) {
                      return 'Ingresa un número válido mayor o igual a 0';
                    }
                    return null;
                  },
                ),

                const SizedBox(height: 16),

                // Cantidad mínima
                TextFormField(
                  controller: _cantidadMinimaController,
                  decoration: const InputDecoration(
                    labelText: 'Stock mínimo *',
                    helperText: 'Alerta cuando el stock sea menor',
                    border: OutlineInputBorder(),
                  ),
                  keyboardType: TextInputType.number,
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return 'Ingresa el stock mínimo';
                    }
                    if (int.tryParse(value) == null || int.parse(value) < 0) {
                      return 'Ingresa un número válido mayor o igual a 0';
                    }
                    return null;
                  },
                ),

                const SizedBox(height: 16),

                // Cantidad máxima (opcional)
                TextFormField(
                  controller: _cantidadMaximaController,
                  decoration: const InputDecoration(
                    labelText: 'Stock máximo (opcional)',
                    helperText: 'Capacidad máxima de almacenamiento',
                    border: OutlineInputBorder(),
                  ),
                  keyboardType: TextInputType.number,
                  validator: (value) {
                    if (value != null && value.isNotEmpty) {
                      if (int.tryParse(value) == null || int.parse(value) < 0) {
                        return 'Ingresa un número válido';
                      }
                      final minimo = int.tryParse(_cantidadMinimaController.text);
                      if (minimo != null && int.parse(value) < minimo) {
                        return 'El máximo debe ser mayor al mínimo';
                      }
                    }
                    return null;
                  },
                ),

                const SizedBox(height: 16),

                // Observaciones (opcional)
                TextFormField(
                  controller: _observacionesController,
                  decoration: const InputDecoration(
                    labelText: 'Observaciones (opcional)',
                    helperText: 'Notas adicionales sobre este inventario',
                    border: OutlineInputBorder(),
                  ),
                  maxLines: 3,
                ),

                const SizedBox(height: 24),

                // Botones
                Row(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    TextButton(
                      onPressed: () => Navigator.pop(context),
                      child: const Text('Cancelar'),
                    ),
                    const SizedBox(width: 12),
                    ElevatedButton.icon(
                      onPressed: _agregarEpp,
                      icon: const Icon(Icons.add),
                      label: const Text('Agregar EPP'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.primary,
                        foregroundColor: Colors.white,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}