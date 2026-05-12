import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/inventario_provider.dart';
import 'registrar_compra_screen.dart'; // Tu nueva pantalla de "carrito"

class InventarioScreen extends StatefulWidget {
  const InventarioScreen({Key? key}) : super(key: key);

  @override
  State<InventarioScreen> createState() => _InventarioScreenState();
}

class _InventarioScreenState extends State<InventarioScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      Provider.of<InventarioProvider>(context, listen: false).cargarInventario();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Inventario Central'),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: () => Provider.of<InventarioProvider>(context, listen: false).cargarInventario(),
          )
        ],
      ),
      body: Consumer<InventarioProvider>(
        builder: (context, provider, child) {
          if (provider.isLoading) {
            return const Center(child: CircularProgressIndicator());
          }

          if (provider.errorMessage != null && provider.inventario.isEmpty) {
            return Center(
              child: Text(
                'Error: ${provider.errorMessage}',
                style: const TextStyle(color: Colors.red),
                textAlign: TextAlign.center,
              ),
            );
          }

          if (provider.inventario.isEmpty) {
            return const Center(child: Text('El almacén está vacío.'));
          }

          return ListView.builder(
            padding: const EdgeInsets.all(12.0),
            itemCount: provider.inventario.length,
            itemBuilder: (context, index) {
              final item = provider.inventario[index];

              return Card(
                elevation: 3,
                margin: const EdgeInsets.symmetric(vertical: 8),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                  side: item.necesitaReposicion 
                      ? const BorderSide(color: Colors.redAccent, width: 2) 
                      : BorderSide.none,
                ),
                child: Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Cabecera: Nombre y Estado
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Expanded(
                            child: Text(
                              item.eppNombre,
                              style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                            decoration: BoxDecoration(
                              color: item.colorEstado.withOpacity(0.1),
                              border: BoxBorder.all(color: item.colorEstado),
                              borderRadius: BorderRadius.circular(20),
                            ),
                            child: Text(
                              item.estadoNombre,
                              style: TextStyle(color: item.colorEstado, fontWeight: FontWeight.bold, fontSize: 12),
                            ),
                          ),
                        ],
                      ),
                      
                      const SizedBox(height: 12),
                      
                      // Fila de Información Central (Stock y Bodega)
                      Row(
                        children: [
                          _buildInfoCard('Stock Actual', '${item.cantidadActual}', Colors.blueGrey),
                          const SizedBox(width: 10),
                          _buildInfoCard('Ubicación', item.ubicacionBodega ?? 'Sin Asignar', Colors.grey.shade600),
                        ],
                      ),
                      
                      const SizedBox(height: 12),
                      
                      // Alertas (Reposición o Vencimiento)
                      if (item.necesitaReposicion || (item.diasParaVencer != null && item.diasParaVencer! < 30))
                        Container(
                          padding: const EdgeInsets.all(8),
                          decoration: BoxDecoration(
                            color: Colors.orange.shade50,
                            borderRadius: BorderRadius.circular(8),
                            border: BoxBorder.all(color: Colors.orange.shade300),
                          ),
                          child: Row(
                            children: [
                              const Icon(Icons.warning_amber_rounded, color: Colors.orange, size: 20),
                              const SizedBox(width: 8),
                              Expanded(
                                child: Text(
                                  item.necesitaReposicion 
                                    ? 'Requiere reposición urgente (Stock Mín: ${item.cantidadMinima ?? 0})'
                                    : 'Vence en ${item.diasParaVencer} días.',
                                  style: TextStyle(color: Colors.orange.shade800, fontSize: 13, fontWeight: FontWeight.w500),
                                ),
                              ),
                            ],
                          ),
                        ),
                        
                      const Divider(height: 24),
                      
                      // Detalles inferiores
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text('Lote: ${item.lote ?? '-'}', style: const TextStyle(color: Colors.grey, fontSize: 12)),
                          Text('Ingreso: ${item.fechaAdquisicion ?? '-'}', style: const TextStyle(color: Colors.grey, fontSize: 12)),
                        ],
                      )
                    ],
                  ),
                ),
              );
            },
          );
        },
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () {
          // Aquí llamamos a la pantalla de compras para agregar stock
          Navigator.push(
            context,
            MaterialPageRoute(builder: (context) => const RegistrarCompraScreen()),
          ).then((_) {
            // Recargar cuando volvamos
            Provider.of<InventarioProvider>(context, listen: false).cargarInventario();
          });
        },
        icon: const Icon(Icons.add_box),
        label: const Text('Ingresar Compra'),
      ),
    );
  }

  // Widget auxiliar para mostrar cajitas de info
  Widget _buildInfoCard(String title, String value, Color color) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.all(10),
        decoration: BoxDecoration(
          color: Colors.grey.shade100,
          borderRadius: BorderRadius.circular(8),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(title, style: TextStyle(color: Colors.grey.shade600, fontSize: 12)),
            const SizedBox(height: 4),
            Text(value, style: TextStyle(color: color, fontSize: 16, fontWeight: FontWeight.bold)),
          ],
        ),
      ),
    );
  }
}