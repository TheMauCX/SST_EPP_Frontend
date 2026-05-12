import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/catalogo_provider.dart';
import 'widgets/catalogo_form_dialog.dart';

class CatalogoScreen extends StatefulWidget {
  const CatalogoScreen({Key? key}) : super(key: key);

  @override
  State<CatalogoScreen> createState() => _CatalogoScreenState();
}

class _CatalogoScreenState extends State<CatalogoScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      Provider.of<CatalogoProvider>(context, listen: false).cargarCatalogo();
    });
  }

  void _mostrarFormulario([dynamic epp]) {
    showDialog(
      context: context,
      builder: (context) => CatalogoFormDialog(eppToEdit: epp),
    );
  }

  void _mostrarAlerta(String mensaje, {bool esError = false}) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(mensaje),
        backgroundColor: esError ? Colors.red : Colors.green,
        behavior: SnackBarBehavior.floating, // Hace que se vea más moderno (flotante)
        duration: const Duration(seconds: 3),
      ),
    );
  }

  void _confirmarEliminacion(int id, String nombre) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Eliminar EPP'),
        content: Text('¿Estás seguro de eliminar "$nombre" del catálogo?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: const Text('Cancelar'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            onPressed: () async {
              Navigator.of(ctx).pop(); // Cerramos el modal de confirmación primero
              
              final provider = Provider.of<CatalogoProvider>(context, listen: false);
              final exito = await provider.eliminarEpp(id);
              
              if (exito) {
                _mostrarAlerta('El EPP "$nombre" fue eliminado correctamente.');
              } else {
                _mostrarAlerta(provider.errorMessage ?? 'Error al intentar eliminar.', esError: true);
              }
            },
            child: const Text('Eliminar', style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Catálogo de EPPs'),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: () {
              Provider.of<CatalogoProvider>(context, listen: false).cargarCatalogo();
            },
          )
        ],
      ),
      body: Consumer<CatalogoProvider>(
        builder: (context, provider, child) {
          if (provider.isLoading) {
            return const Center(child: CircularProgressIndicator());
          }

          if (provider.errorMessage != null && provider.catalogoEpps.isEmpty) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Text(
                  'Error: ${provider.errorMessage}',
                  style: const TextStyle(color: Colors.red),
                  textAlign: TextAlign.center,
                ),
              ),
            );
          }

          if (provider.catalogoEpps.isEmpty) {
            return const Center(child: Text('No hay EPPs registrados en el catálogo.'));
          }

          return ListView.builder(
            padding: const EdgeInsets.all(16.0),
            itemCount: provider.catalogoEpps.length,
            itemBuilder: (context, index) {
              final epp = provider.catalogoEpps[index];
              final bool isActivo = epp.activo;

              return Card(
                elevation: 2,
                margin: const EdgeInsets.only(bottom: 12),
                shape: RoundedRectangleBorder(
                  side: BorderSide(
                    color: isActivo ? Colors.transparent : Colors.red.withOpacity(0.5),
                    width: 2,
                  ),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: ListTile(
                  leading: CircleAvatar(
                    backgroundImage: epp.fotoReferencia != null ? NetworkImage(epp.fotoReferencia!) : null,
                    child: epp.fotoReferencia == null ? const Icon(Icons.security) : null,
                  ),
                  title: Text(epp.nombreEpp, style: const TextStyle(fontWeight: FontWeight.bold)),
                  subtitle: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(epp.caracteristicas, maxLines: 2, overflow: TextOverflow.ellipsis),
                      const SizedBox(height: 4),
                      Text('Fabricante: ${epp.fabricante} | Vida: ${epp.tiempoUsoOperacion}',
                          style: const TextStyle(fontSize: 12, color: Colors.grey)),
                      if (epp.aprobacionesNormas != null)
                        Text('Norma: ${epp.aprobacionesNormas}', style: const TextStyle(fontSize: 12, color: Colors.blueGrey)),
                    ],
                  ),
                  trailing: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      IconButton(
                        icon: const Icon(Icons.edit, color: Colors.blue),
                        onPressed: () => _mostrarFormulario(epp),
                      ),
                      IconButton(
                        icon: const Icon(Icons.delete, color: Colors.red),
                        onPressed: () => _confirmarEliminacion(epp.eppId!, epp.nombreEpp),
                      ),
                    ],
                  ),
                ),
              );
            },
          );
        },
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _mostrarFormulario(),
        icon: const Icon(Icons.add),
        label: const Text('Nuevo EPP'),
      ),
    );
  }
}