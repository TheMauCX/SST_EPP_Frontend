import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../core/constants/app_colors.dart';
import '../../providers/inventario_provider.dart';
import 'registrar_inventario_screen.dart';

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
    provider.cargarCatalogos(); // Necesario para mostrar nombres
    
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
          // Botón para agregar desde catálogo existente
          IconButton(
            icon: const Icon(Icons.add_box_outlined),
            tooltip: 'Agregar desde Catálogo',
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => const RegistrarInventarioScreen(),
                ),
              ).then((_) {
                _cargarInventario();
              });
            },
          ),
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
      floatingActionButton: Column(
        mainAxisAlignment: MainAxisAlignment.end,
        children: [
          // Botón 1: Agregar EPP al Catálogo (solo admins)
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
          const SizedBox(height: 16),
          // Botón 2: Agregar al Inventario desde catálogo existente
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
      ),
      body: Column(
        children: [
          // Barra de búsqueda y filtro actual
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
          
          // Lista de inventario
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
                        Text(
                          provider.errorMessage!,
                          style: const TextStyle(color: AppColors.error),
                          textAlign: TextAlign.center,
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
                        Text(
                          'Presiona el botón + para agregar EPPs al inventario',
                          style: TextStyle(color: Colors.grey[500]),
                          textAlign: TextAlign.center,
                        ),
                      ],
                    ),
                  );
                }
                
                // Filtrar inventario por búsqueda
                final inventarioFiltrado = _searchQuery.isEmpty
                    ? provider.inventario
                    : provider.inventario.where((item) {
                        final nombre = item.nombreEpp?.toLowerCase() ?? '';
                        final codigo = item.codigoIdentificacion?.toLowerCase() ?? '';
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
                              // Icono del EPP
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
                              
                              // Información del EPP
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      item.nombreEpp ?? 'Sin nombre',
                                      style: const TextStyle(
                                        fontSize: 16,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                    const SizedBox(height: 4),
                                    Text(
                                      'Código: ${item.codigoIdentificacion ?? 'N/A'}',
                                      style: TextStyle(
                                        fontSize: 14,
                                        color: Colors.grey[600],
                                      ),
                                    ),
                                    if (item.tipoUso != null) ...[
                                      const SizedBox(height: 4),
                                      Text(
                                        'Tipo: ${item.tipoUso}',
                                        style: TextStyle(
                                          fontSize: 12,
                                          color: Colors.grey[600],
                                        ),
                                      ),
                                    ],
                                    const SizedBox(height: 8),
                                    Row(
                                      children: [
                                        _buildInfoChip(
                                          'Stock: ${item.cantidadDisponible}',
                                          _getStockColor(item),
                                        ),
                                        const SizedBox(width: 8),
                                        _buildInfoChip(
                                          'Mín: ${item.stockMinimo}',
                                          Colors.grey,
                                        ),
                                      ],
                                    ),
                                  ],
                                ),
                              ),
                              
                              // Estado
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
      ),
    );
  }
  
  Color _getStockColor(item) {
    if (item.bajoBajoStock) return AppColors.error;
    if (item.medioBajoStock) return AppColors.warning;
    return AppColors.success;
  }
  
  void _showDetailDialog(context, item) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(item.nombreEpp ?? 'EPP'),
        content: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              _buildDetailRow('Código', item.codigoIdentificacion ?? 'N/A'),
              if (item.tipoUso != null)
                _buildDetailRow('Tipo', item.tipoUso!),
              const Divider(),
              _buildDetailRow('Cantidad Disponible', '${item.cantidadDisponible}'),
              _buildDetailRow('Stock Mínimo', '${item.stockMinimo}'),
              if (item.stockMaximo != null)
                _buildDetailRow('Stock Máximo', '${item.stockMaximo}'),
              if (item.ubicacionAlmacen != null)
                _buildDetailRow('Ubicación', item.ubicacionAlmacen!),
              if (item.lote != null)
                _buildDetailRow('Lote', item.lote!),
              if (item.fechaIngreso != null)
                _buildDetailRow(
                  'Fecha Ingreso',
                  '${item.fechaIngreso!.day}/${item.fechaIngreso!.month}/${item.fechaIngreso!.year}',
                ),
              if (item.fechaVencimiento != null)
                _buildDetailRow(
                  'Fecha Vencimiento',
                  '${item.fechaVencimiento!.day}/${item.fechaVencimiento!.month}/${item.fechaVencimiento!.year}',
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