import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/utils/role_helper.dart';
import '../../../data/models/catalogo_epp_model.dart';
import '../../providers/inventario_provider.dart';
import '../../providers/auth_provider.dart';
import 'actualizar_inventario_screen.dart';

enum FiltroInventario {
  todos,
  stockBajo,
  stockAdecuado,
}

class InventarioScreen extends StatefulWidget {
  const InventarioScreen({Key? key}) : super(key: key);

  @override
  State<InventarioScreen> createState() => _InventarioScreenState();
}

class _InventarioScreenState extends State<InventarioScreen> {
  String _searchQuery = '';
  FiltroInventario _filtroActual = FiltroInventario.todos;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _cargarInventario();
    });
  }

  void _cargarInventario() {
    final provider = context.read<InventarioProvider>();

    switch (_filtroActual) {
      case FiltroInventario.todos:
        provider.cargarInventario();
        break;
      case FiltroInventario.stockBajo:
        provider.cargarInventarioStockBajo();
        break;
      case FiltroInventario.stockAdecuado:
        provider.cargarInventarioStockAdecuado();
        break;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Inventario Central'),
        backgroundColor: AppColors.primary,
        foregroundColor: Colors.white,
        actions: [
          PopupMenuButton<FiltroInventario>(
            icon: const Icon(Icons.filter_list),
            tooltip: 'Filtrar',
            onSelected: (filtro) {
              setState(() {
                _filtroActual = filtro;
              });
              _cargarInventario();
            },
            itemBuilder: (context) => [
              const PopupMenuItem(
                value: FiltroInventario.todos,
                child: Row(
                  children: [
                    Icon(Icons.list_alt, size: 20),
                    SizedBox(width: 12),
                    Text('Todos los EPPs'),
                  ],
                ),
              ),
              const PopupMenuItem(
                value: FiltroInventario.stockBajo,
                child: Row(
                  children: [
                    Icon(Icons.warning, color: AppColors.error, size: 20),
                    SizedBox(width: 12),
                    Text('Stock Bajo'),
                  ],
                ),
              ),
              const PopupMenuItem(
                value: FiltroInventario.stockAdecuado,
                child: Row(
                  children: [
                    Icon(Icons.check_circle, color: AppColors.success, size: 20),
                    SizedBox(width: 12),
                    Text('Stock Adecuado'),
                  ],
                ),
              ),
            ],
          ),
          IconButton(
            icon: const Icon(Icons.refresh),
            tooltip: 'Actualizar',
            onPressed: _cargarInventario,
          ),
        ],
      ),
      floatingActionButton: Consumer<AuthProvider>(
        builder: (context, authProvider, _) {
          final userRole = RoleHelper.obtenerRolPrimario(authProvider.user?.roles);

          final puedeCrearCatalogo = RoleHelper.puedeCrearEliminarCatalogo(userRole);
          final puedeAgregarInventario = RoleHelper.puedeAgregarInventario(userRole);

          if (!puedeCrearCatalogo && !puedeAgregarInventario) {
            return const SizedBox.shrink();
          }

          return Column(
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              if (puedeCrearCatalogo)
                FloatingActionButton.extended(
                  heroTag: 'btn_catalogo',
                  onPressed: () {
                    Navigator.pushNamed(context, '/registrar-epp').then((_) {
                      _cargarInventario();
                    });
                  },
                  icon: const Icon(Icons.library_add),
                  label: const Text('Nuevo EPP'),
                  backgroundColor: AppColors.info,
                ),

              if (puedeCrearCatalogo && puedeAgregarInventario)
                const SizedBox(height: 16),

              if (puedeAgregarInventario)
                FloatingActionButton.extended(
                  heroTag: 'btn_inventario',
                  onPressed: () {
                    Navigator.pushNamed(context, '/registrar-inventario').then((_) {
                      _cargarInventario();
                    });
                  },
                  icon: const Icon(Icons.add_box),
                  label: const Text('Agregar a Inventario'),
                  backgroundColor: AppColors.primary,
                ),
            ],
          );
        },
      ),

      body: Column(
        children: [
          Container(
            padding: const EdgeInsets.all(16),
            color: Colors.white,
            child: Column(
              children: [
                Row(
                  children: [
                    Expanded(
                      child: TextField(
                        onChanged: (value) {
                          setState(() {
                            _searchQuery = value.toLowerCase();
                          });
                        },
                        decoration: InputDecoration(
                          hintText: 'Buscar por nombre o código...',
                          prefixIcon: const Icon(Icons.search),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 12,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.primary.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                          color: AppColors.primary.withOpacity(0.3),
                        ),
                      ),
                      child: Row(
                        children: [
                          Icon(
                            _getFiltroIcon(),
                            size: 20,
                            color: AppColors.primary,
                          ),
                          const SizedBox(width: 8),
                          Text(
                            _getFiltroText(),
                            style: const TextStyle(
                              fontWeight: FontWeight.w600,
                              color: AppColors.primary,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                _buildQuickStats(),
              ],
            ),
          ),
          Expanded(
            child: Consumer<InventarioProvider>(
              builder: (context, provider, _) {
                if (provider.isLoading) {
                  return const Center(child: CircularProgressIndicator());
                }

                if (provider.errorMessage != null) {
                  return Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Icon(
                          Icons.error_outline,
                          size: 64,
                          color: AppColors.error,
                        ),
                        const SizedBox(height: 16),
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 32),
                          child: Text(
                            provider.errorMessage!,
                            style: const TextStyle(color: AppColors.error),
                            textAlign: TextAlign.center,
                          ),
                        ),
                        const SizedBox(height: 16),
                        ElevatedButton(
                          onPressed: _cargarInventario,
                          child: const Text('Reintentar'),
                        ),
                      ],
                    ),
                  );
                }

                if (provider.inventario.isEmpty) {
                  return Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          Icons.inventory_2_outlined,
                          size: 64,
                          color: Colors.grey[400],
                        ),
                        const SizedBox(height: 16),
                        Text(
                          'No hay EPPs en el inventario',
                          style: TextStyle(
                            fontSize: 18,
                            color: Colors.grey[600],
                          ),
                        ),
                        const SizedBox(height: 8),
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 32),
                          child: Text(
                            'Usa los botones de abajo para agregar EPPs al inventario',
                            style: TextStyle(color: Colors.grey[500]),
                            textAlign: TextAlign.center,
                          ),
                        ),
                      ],
                    ),
                  );
                }

                final inventarioFiltrado = _searchQuery.isEmpty
                    ? provider.inventario
                    : provider.inventario.where((item) {
                        final nombre = item.eppNombre?.toLowerCase() ?? '';
                        final codigo = item.eppCodigoIdentificacion?.toLowerCase() ?? '';
                        return nombre.contains(_searchQuery) ||
                               codigo.contains(_searchQuery);
                      }).toList();

                if (inventarioFiltrado.isEmpty) {
                  return const Center(
                    child: Text('No se encontraron resultados'),
                  );
                }

                return ListView.builder(
                  padding: const EdgeInsets.all(16),
                  itemCount: inventarioFiltrado.length,
                  itemBuilder: (context, index) {
                    final item = inventarioFiltrado[index];
                    // --- CAMBIO 1: Lógica para Tipo Uso ---
                    final String tipoUsoStr = item.tipoUso.name[0] +
                        item.tipoUso.name.substring(1).toLowerCase();
                    final tipoUsoColor = item.tipoUso == TipoUso.DURADERO
                        ? AppColors.info
                        : AppColors.secondary;
                    // --- FIN CAMBIO 1 ---

                    return Card(
                      margin: const EdgeInsets.only(bottom: 12),
                      elevation: 2,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: InkWell(
                        borderRadius: BorderRadius.circular(12),
                        onTap: () {
                          _showDetailDialog(context, item);
                        },
                        child: Padding(
                          padding: const EdgeInsets.all(16),
                          child: Row(
                            children: [
                              Container(
                                width: 60,
                                height: 60,
                                decoration: BoxDecoration(
                                  color: _getStockColor(item).withOpacity(0.1),
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                child: Icon(
                                  Icons.inventory_2,
                                  size: 32,
                                  color: _getStockColor(item),
                                ),
                              ),
                              const SizedBox(width: 16),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      item.eppNombre ?? 'Sin nombre',
                                      style: const TextStyle(
                                        fontSize: 16,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                    const SizedBox(height: 4),
                                    Text(
                                      'Código: ${item.eppCodigoIdentificacion ?? 'N/A'}',
                                      style: TextStyle(
                                        fontSize: 14,
                                        color: Colors.grey[600],
                                      ),
                                    ),

                                    if (item.estadoNombre != null) ...[
                                      const SizedBox(height: 4),
                                      Row(
                                        children: [
                                          Container(
                                            width: 8,
                                            height: 8,
                                            decoration: BoxDecoration(
                                              color: item.estadoColor,
                                              shape: BoxShape.circle,
                                            ),
                                          ),
                                          const SizedBox(width: 6),
                                          Text(
                                            item.estadoNombre!,
                                            style: TextStyle(
                                              fontSize: 12,
                                              color: item.estadoColor,
                                              fontWeight: FontWeight.w600,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ],

                                    const SizedBox(height: 8),
                                    Row(
                                      children: [
                                        Flexible(
                                          child: _buildInfoChip(
                                            'Stock: ${item.cantidadActual}',
                                            _getStockColor(item),
                                          ),
                                        ),
                                        const SizedBox(width: 8),
                                        Flexible(
                                          child: _buildInfoChip(
                                            'Mín: ${item.cantidadMinima}',
                                            Colors.grey,
                                          ),
                                        ),
                                        // --- CAMBIO 1: Chip Tipo Uso ---
                                        const SizedBox(width: 8),
                                        Flexible(
                                          child: _buildInfoChip(
                                            tipoUsoStr, // 'Durable' o 'Consumible'
                                            tipoUsoColor,
                                          ),
                                        ),
                                        // --- FIN CAMBIO 1 ---
                                      ],
                                    ),
                                  ],
                                ),
                              ),

                              // Botones de acción...
                              Consumer<AuthProvider>(
                                builder: (context, authProvider, _) {
                                  final userRole = RoleHelper.obtenerRolPrimario(
                                    authProvider.user?.roles
                                  );

                                  final puedeActualizar = RoleHelper.puedeActualizarInventario(userRole);
                                  final puedeEliminar = RoleHelper.puedeCrearEliminarCatalogo(userRole);

                                  return Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      if (puedeActualizar)
                                        IconButton(
                                          icon: const Icon(Icons.edit),
                                          color: AppColors.primary,
                                          tooltip: 'Editar inventario',
                                          onPressed: () async {
                                            final result = await Navigator.push(
                                              context,
                                              MaterialPageRoute(
                                                builder: (context) => ActualizarInventarioScreen(
                                                  inventario: item,
                                                ),
                                              ),
                                            );

                                            if (result == true) {
                                              _cargarInventario();
                                            }
                                          },
                                        ),
                                      if (puedeEliminar)
                                        IconButton(
                                          icon: const Icon(Icons.delete),
                                          color: AppColors.error,
                                          tooltip: 'Eliminar inventario',
                                          onPressed: () => _confirmarEliminacion(context, item),
                                        ),
                                    ],
                                  );
                                },
                              ),

                              const SizedBox(width: 8),

                              Column(
                                children: [
                                  Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 12,
                                      vertical: 6,
                                    ),
                                    decoration: BoxDecoration(
                                      color: _getStockColor(item).withOpacity(0.1),
                                      borderRadius: BorderRadius.circular(20),
                                    ),
                                    child: Text(
                                      item.estadoStock,
                                      style: TextStyle(
                                        color: _getStockColor(item),
                                        fontWeight: FontWeight.w600,
                                        fontSize: 12,
                                      ),
                                    ),
                                  ),
                                  const SizedBox(height: 8),
                                  Icon(
                                    Icons.chevron_right,
                                    color: Colors.grey[400],
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                      ),
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  IconData _getFiltroIcon() {
    switch (_filtroActual) {
      case FiltroInventario.todos:
        return Icons.list_alt;
      case FiltroInventario.stockBajo:
        return Icons.warning;
      case FiltroInventario.stockAdecuado:
        return Icons.check_circle;
    }
  }

  String _getFiltroText() {
    switch (_filtroActual) {
      case FiltroInventario.todos:
        return 'Todos';
      case FiltroInventario.stockBajo:
        return 'Stock Bajo';
      case FiltroInventario.stockAdecuado:
        return 'Stock Adecuado';
    }
  }

  Widget _buildQuickStats() {
    return Consumer<InventarioProvider>(
      builder: (context, provider, _) {
        final total = provider.inventario.length;
        final stockBajo = provider.inventario
            .where((i) => i.bajoBajoStock)
            .length;
        final stockAdecuado = provider.inventario
            .where((i) => i.stockAdecuado)
            .length;

        return Row(
          children: [
            Expanded(
              child: _buildStatCard(
                'Total EPPs',
                total.toString(),
                Icons.inventory_2,
                Colors.blue,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _buildStatCard(
                'Stock Bajo',
                stockBajo.toString(),
                Icons.warning,
                Colors.orange,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _buildStatCard(
                'Adecuado',
                stockAdecuado.toString(),
                Icons.check_circle,
                Colors.green,
              ),
            ),
          ],
        );
      },
    );
  }

  Widget _buildStatCard(String label, String value, IconData icon, Color color) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        children: [
          Icon(icon, color: color, size: 24),
          const SizedBox(height: 8),
          Text(
            value,
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
              color: color,
            ),
          ),
          Text(
            label,
            style: TextStyle(
              fontSize: 12,
              color: Colors.grey[700],
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  Widget _buildInfoChip(String label, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(6),
      ),
      child: Text(
        label,
        style: TextStyle(
          fontSize: 12,
          color: color,
          fontWeight: FontWeight.w500,
        ),
        overflow: TextOverflow.ellipsis,
        maxLines: 1,
      ),
    );
  }

  Color _getStockColor(item) {
    if (item.bajoBajoStock) return AppColors.error;
    if (item.medioBajoStock) return AppColors.warning;
    return AppColors.success;
  }

  // DIÁLOGO DE CONFIRMACIÓN DE ELIMINACIÓN
  void _confirmarEliminacion(BuildContext context, item) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Row(
          children: [
            Icon(Icons.warning, color: AppColors.error, size: 28),
            SizedBox(width: 12),
            Text('Confirmar Eliminación'),
          ],
        ),
        content: Text(
          '¿Está seguro de eliminar "${item.eppNombre}" del inventario?\n\n'
          'Cantidad actual: ${item.cantidadActual} unidades\n'
          'Esta acción no se puede deshacer.',
          style: const TextStyle(fontSize: 15),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancelar'),
          ),
          ElevatedButton(
            onPressed: () async {
              Navigator.pop(context);

              final provider = context.read<InventarioProvider>();
              final success = await provider.eliminarInventario(
                item.inventarioCentralId!,
              );

              if (mounted) {
                if (success) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Row(
                        children: [
                          Icon(Icons.check_circle, color: Colors.white),
                          SizedBox(width: 12),
                          Text('Inventario eliminado exitosamente'),
                        ],
                      ),
                      backgroundColor: AppColors.success,
                    ),
                  );
                  _cargarInventario();
                } else {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Row(
                        children: [
                          const Icon(Icons.error, color: Colors.white),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Text(
                              provider.errorMessage ?? 'Error al eliminar inventario',
                            ),
                          ),
                        ],
                      ),
                      backgroundColor: AppColors.error,
                    ),
                  );
                }
              }
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.error,
              foregroundColor: Colors.white,
            ),
            child: const Text('Eliminar'),
          ),
        ],
      ),
    );
  }

  void _showDetailDialog(context, item) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Row(
          children: [
            if (item.estadoId != null)
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: item.estadoColor.withOpacity(0.2),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Icon(
                  Icons.circle,
                  color: item.estadoColor,
                  size: 20,
                ),
              ),
            if (item.estadoId != null) const SizedBox(width: 12),
            Expanded(
              child: Text(item.eppNombre ?? 'EPP'),
            ),
          ],
        ),
        content: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              _buildDetailRow('Código', item.eppCodigoIdentificacion ?? 'N/A'),
              _buildDetailRow(
                'Tipo de Uso',
                item.tipoUso.name[0] + item.tipoUso.name.substring(1).toLowerCase(),
              ),

              if (item.estadoNombre != null) ...[
                const Divider(),
                _buildDetailRow('Estado', item.estadoNombre!),
                if (item.estadoDescripcion != null)
                  Padding(
                    padding: const EdgeInsets.only(left: 140, top: 4),
                    child: Text(
                      item.estadoDescripcion!,
                      style: TextStyle(
                        fontSize: 12,
                        color: Colors.grey[600],
                        fontStyle: FontStyle.italic,
                      ),
                    ),
                  ),
              ],

              const Divider(),
              _buildDetailRow('Cantidad Actual', '${item.cantidadActual}'),
              _buildDetailRow('Stock Mínimo', '${item.cantidadMinima}'),
              if (item.cantidadMaxima != null)
                _buildDetailRow('Stock Máximo', '${item.cantidadMaxima}'),
              if (item.ubicacionBodega != null)
                _buildDetailRow('Ubicación', item.ubicacionBodega!),
              if (item.lote != null)
                _buildDetailRow('Lote', item.lote!),
              if (item.proveedor != null)
                _buildDetailRow('Proveedor', item.proveedor!),
              if (item.costoUnitario != null)
                _buildDetailRow('Costo Unitario', 'S/ ${item.costoUnitario!.toStringAsFixed(2)}'),
              if (item.fechaAdquisicion != null)
                _buildDetailRow(
                  'Fecha Adquisición',
                  '${item.fechaAdquisicion!.day}/${item.fechaAdquisicion!.month}/${item.fechaAdquisicion!.year}',
                ),
              if (item.fechaVencimiento != null)
                _buildDetailRow(
                  'Fecha Vencimiento',
                  '${item.fechaVencimiento!.day}/${item.fechaVencimiento!.month}/${item.fechaVencimiento!.year}',
                ),
              if (item.diasParaVencer != null)
                _buildDetailRow('Días para Vencer', '${item.diasParaVencer} días'),
              if (item.observaciones != null && item.observaciones!.isNotEmpty)
                _buildDetailRow('Observaciones', item.observaciones!),
              const Divider(),
              const SizedBox(height: 8),

              Consumer<AuthProvider>(
                builder: (context, authProvider, _) {
                  final userRole = RoleHelper.obtenerRolPrimario(
                    authProvider.user?.roles
                  );
                  final puedeActualizar = RoleHelper.puedeActualizarInventario(userRole);

                  if (!puedeActualizar) {
                    return const SizedBox.shrink();
                  }

                  return Center(
                    child: ElevatedButton.icon(
                      onPressed: () async {
                        Navigator.pop(context);
                        final result = await Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => ActualizarInventarioScreen(
                              inventario: item,
                            ),
                          ),
                        );

                        if (result == true) {
                          _cargarInventario();
                        }
                      },
                      icon: const Icon(Icons.edit),
                      label: const Text('Editar Inventario'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.primary,
                        foregroundColor: Colors.white,
                      ),
                    ),
                  );
                },
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cerrar'),
          ),
        ],
      ),
    );
  }

  Widget _buildDetailRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 140,
            child: Text(
              '$label:',
              style: const TextStyle(fontWeight: FontWeight.w600),
            ),
          ),
          Expanded(
            child: Text(value),
          ),
        ],
      ),
    );
  }
}