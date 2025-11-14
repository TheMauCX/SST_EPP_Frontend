import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/utils/role_helper.dart';
// Importa los modelos necesarios
import '../../../data/models/catalogo_epp_model.dart';
import '../../../data/models/inventario_central_model.dart';
import '../../../data/models/ajuste_inventario_dto.dart'; // ✅ NUEVO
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

      // BOTONES CON CONTROL DE ROLES
      floatingActionButton: Consumer<AuthProvider>(
        builder: (context, authProvider, _) {
          final userRole = RoleHelper.obtenerRolPrimario(authProvider.user?.roles);

          final puedeCrearCatalogo = RoleHelper.puedeCrearEliminarCatalogo(userRole);
          final puedeAgregarInventario = RoleHelper.puedeAgregarInventario(userRole);

          // Si no tiene permisos, no mostrar botones
          if (!puedeCrearCatalogo && !puedeAgregarInventario) {
            return const SizedBox.shrink();
          }

          return Column(
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              // Botón "Nuevo EPP" - Solo ADMINISTRADOR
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

              // Botón "Agregar a Inventario" - ADMIN, SUPERVISOR, JEFE_AREA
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
                    // --- Lógica para Tipo Uso ---
                    final String tipoUsoStr = item.tipoUso.name[0] +
                        item.tipoUso.name.substring(1).toLowerCase();
                    final tipoUsoColor = item.tipoUso == TipoUso.DURADERO
                        ? AppColors.info
                        : AppColors.secondary;
                    // --- FIN Lógica ---

                    return Card(
                      margin: const EdgeInsets.only(bottom: 12),
                      elevation: 2,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: InkWell(
                        borderRadius: BorderRadius.circular(12),
                        onTap: () {
                          // ✅ CORRECCIÓN: 'item' se pasa aquí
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
                                        const SizedBox(width: 8),
                                        Flexible(
                                          child: _buildInfoChip(
                                            tipoUsoStr, // 'Durable' o 'Consumible'
                                            tipoUsoColor,
                                          ),
                                        ),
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
                                  
                                  // ✅ NUEVO: Permiso para ajustar
                                  final puedeAjustar = RoleHelper.puedeActualizarInventario(userRole);


                                  return Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      // ✅ NUEVO: Botón de Ajustar Stock
                                      if (puedeAjustar)
                                        IconButton(
                                          icon: const Icon(Icons.sync_alt),
                                          color: AppColors.warning,
                                          tooltip: 'Ajustar Stock',
                                          onPressed: () {
                                            _showAjustarStockDialog(context, item, authProvider.currentUser?.userId);
                                          },
                                        ),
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
                                          // ✅ CORRECCIÓN: 'item' se pasa aquí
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
  // ✅ CORRECCIÓN: Se añadió el tipo 'InventarioCentralModel' al parámetro 'item'
  void _confirmarEliminacion(BuildContext context, InventarioCentralModel item) {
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

  // ✅ CORRECCIÓN: Se añadió el tipo 'InventarioCentralModel' al parámetro 'item'
  void _showDetailDialog(BuildContext context, InventarioCentralModel item) {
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
              // ✅ CORRECCIÓN: 'item.tipoUso.name' ahora funcionará
              _buildDetailRow(
                'Tipo de Uso',
                item.tipoUso.name[0] +
                    item.tipoUso.name.substring(1).toLowerCase(),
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
  
  // ✅ NUEVO: Diálogo para Ajustar Stock
  void _showAjustarStockDialog(BuildContext context, InventarioCentralModel item, int? usuarioId) {
    if (usuarioId == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Error: Usuario no identificado. No se puede ajustar stock.'),
          backgroundColor: AppColors.error,
        ),
      );
      return;
    }

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) {
        return _AjustarStockDialog(
          item: item,
          usuarioId: usuarioId,
          onAjusteExitoso: () {
            _cargarInventario();
          },
        );
      },
    );
  }
}

// ✅ NUEVO: Widget de Diálogo para Ajustar Stock
class _AjustarStockDialog extends StatefulWidget {
  final InventarioCentralModel item;
  final int usuarioId;
  final VoidCallback onAjusteExitoso;

  const _AjustarStockDialog({
    required this.item,
    required this.usuarioId,
    required this.onAjusteExitoso,
  });

  @override
  State<_AjustarStockDialog> createState() => _AjustarStockDialogState();
}

class _AjustarStockDialogState extends State<_AjustarStockDialog> {
  final _formKey = GlobalKey<FormState>();
  final _cantidadController = TextEditingController();
  final _motivoController = TextEditingController();
  String _tipoAjuste = 'INGRESO'; // "INGRESO" o "SALIDA"

  @override
  void dispose() {
    _cantidadController.dispose();
    _motivoController.dispose();
    super.dispose();
  }

  Future<void> _handleSubmit() async {
    if (!_formKey.currentState!.validate()) return;

    final provider = context.read<InventarioProvider>();
    final cantidad = int.tryParse(_cantidadController.text);

    if (cantidad == null) return;

    final dto = AjusteInventarioDTO(
      cantidadAjuste: cantidad,
      motivo: _motivoController.text.trim(),
      tipoAjuste: _tipoAjuste,
      usuarioResponsableId: widget.usuarioId,
    );

    final success = await provider.ajustarStock(
      widget.item.inventarioCentralId!,
      dto,
    );

    if (!mounted) return;

    if (success) {
      Navigator.pop(context);
      widget.onAjusteExitoso(); // Llama al callback para recargar
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Stock ajustado correctamente'),
          backgroundColor: AppColors.success,
        ),
      );
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(provider.errorMessage ?? 'Error al ajustar stock'),
          backgroundColor: AppColors.error,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<InventarioProvider>();

    return AlertDialog(
      title: const Row(
        children: [
          Icon(Icons.sync_alt, color: AppColors.warning),
          SizedBox(width: 12),
          Text('Ajustar Stock'),
        ],
      ),
      content: Form(
        key: _formKey,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                widget.item.eppNombre ?? 'EPP Seleccionado',
                style: const TextStyle(fontWeight: FontWeight.bold),
              ),
              Text(
                'Stock Actual: ${widget.item.cantidadActual} | Estado: ${widget.item.estadoNombre}',
                style: TextStyle(fontSize: 13, color: Colors.grey[600]),
              ),
              const SizedBox(height: 24),
              
              // Selector de Tipo de Ajuste
              Text(
                'Tipo de Ajuste *',
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      fontWeight: FontWeight.w500,
                    ),
              ),
              const SizedBox(height: 8),
              SegmentedButton<String>(
                style: SegmentedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 12),
                  backgroundColor: Colors.grey[200],
                  foregroundColor: Colors.grey[700],
                  selectedBackgroundColor: _tipoAjuste == 'INGRESO' 
                      ? AppColors.success.withOpacity(0.9)
                      : AppColors.error.withOpacity(0.9),
                  selectedForegroundColor: Colors.white,
                ),
                segments: const [
                  ButtonSegment(
                    value: 'INGRESO',
                    label: Text('Ingreso'),
                    icon: Icon(Icons.add),
                  ),
                  ButtonSegment(
                    value: 'SALIDA',
                    label: Text('Salida'),
                    icon: Icon(Icons.remove),
                  ),
                ],
                selected: {_tipoAjuste},
                onSelectionChanged: (Set<String> newSelection) {
                  setState(() {
                    _tipoAjuste = newSelection.first;
                  });
                },
              ),
              const SizedBox(height: 16),
              
              // Campo de Cantidad
              TextFormField(
                controller: _cantidadController,
                decoration: const InputDecoration(
                  labelText: 'Cantidad a Ajustar *',
                  hintText: 'Ej: 10',
                  prefixIcon: Icon(Icons.numbers),
                  border: OutlineInputBorder(),
                ),
                keyboardType: TextInputType.number,
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Campo requerido';
                  }
                  final cant = int.tryParse(value);
                  if (cant == null || cant <= 0) {
                    return 'Debe ser un número mayor a 0';
                  }
                  if (_tipoAjuste == 'SALIDA' &&
                      cant > widget.item.cantidadActual) {
                    return 'No se puede sacar más de lo que hay (${widget.item.cantidadActual})';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),
              
              // Campo de Motivo
              TextFormField(
                controller: _motivoController,
                decoration: const InputDecoration(
                  labelText: 'Motivo del Ajuste *',
                  hintText: 'Ej: Corrección de conteo',
                  prefixIcon: Icon(Icons.description_outlined),
                  border: OutlineInputBorder(),
                ),
                maxLines: 3,
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return 'El motivo es obligatorio';
                  }
                  return null;
                },
              ),
            ],
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: provider.isAdjusting ? null : () => Navigator.pop(context),
          child: const Text('Cancelar'),
        ),
        ElevatedButton(
          onPressed: provider.isAdjusting ? null : _handleSubmit,
          style: ElevatedButton.styleFrom(
            backgroundColor: _tipoAjuste == 'INGRESO' 
                ? AppColors.success 
                : AppColors.error,
            foregroundColor: Colors.white,
          ),
          child: provider.isAdjusting
              ? const SizedBox(
                  width: 20,
                  height: 20,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    color: Colors.white,
                  ),
                )
              : const Text('Confirmar Ajuste'),
        ),
      ],
    );
  }
}