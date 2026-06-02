import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../core/constants/app_colors.dart';
import '../../../data/models/area_model.dart';
import '../../../data/models/catalogo_epp_model.dart';
import '../../../data/models/entrega_model.dart';
import '../../providers/auth_provider.dart';
import '../../providers/entrega_provider.dart';
import '../../widgets/custom_button.dart';
class RegistrarEntregaScreen extends StatefulWidget {
  final TrabajadorAreaModel trabajador;
  const RegistrarEntregaScreen({super.key, required this.trabajador});

  @override
  State<RegistrarEntregaScreen> createState() => _RegistrarEntregaScreenState();
}

class _RegistrarEntregaScreenState extends State<RegistrarEntregaScreen> {
  final _observacionesController = TextEditingController();
  String _tipoEntrega = 'PRIMERA_ENTREGA';

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final provider = context.read<EntregaProvider>();
      provider.limpiarEntrega();
      // Carga el inventario (consumible y durable) de ESA área
      provider.loadCatalogosParaEntrega(widget.trabajador.areaId);
    });
  }

  @override
  void dispose() {
    _observacionesController.dispose();
    super.dispose();
  }

  Future<void> _handleSubmit() async {
    final provider = context.read<EntregaProvider>();
    final authProvider = context.read<AuthProvider>();

    final jefeAreaId = authProvider.currentUser?.userId;
    if (jefeAreaId == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
            content: Text('Error: No se pudo identificar al Jefe de Área'),
            backgroundColor: AppColors.error),
      );
      return;
    }

    final success = await provider.registrarEntrega(
      trabajadorId: widget.trabajador.trabajadorId,
      jefeAreaId: jefeAreaId,
      tipoEntrega: _tipoEntrega,
      observaciones: _observacionesController.text.trim(),
    );

    if (!mounted) return;

    if (success) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
            content: Text(provider.successMessage ?? 'Entrega Registrada'),
            backgroundColor: AppColors.success),
      );
      Navigator.pop(context);
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
            content: Text(provider.errorMessage ?? 'Error al registrar'),
            backgroundColor: AppColors.error),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Registrar Entrega de EPP'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildTrabajadorHeader(),
            const SizedBox(height: 24),
            _buildFormularioEntrega(),
            const SizedBox(height: 24),
            _buildListaItemsAgregados(),
            const SizedBox(height: 32),
            Consumer<EntregaProvider>(
              builder: (context, provider, _) {
                return CustomButton(
                  text: provider.isSubmitting ? 'Registrando...' : 'Confirmar Entrega',
                  onPressed: provider.isSubmitting ? null : _handleSubmit,
                  icon: const Icon(Icons.check_circle_outline),
                );
              },
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTrabajadorHeader() {
    return Card(
      elevation: 2,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Trabajador',
                style: TextStyle(
                    fontSize: 12,
                    color: AppColors.textSecondary,
                    fontWeight: FontWeight.w600)),
            const SizedBox(height: 8),
            Text(widget.trabajador.nombreCompleto,
                style: const TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                    color: AppColors.primary)),
            const SizedBox(height: 8),
            Row(
              children: [
                Expanded(
                  child: Text('DNI: ${widget.trabajador.dni}',
                      style: const TextStyle(fontSize: 14)),
                ),
                if (widget.trabajador.puesto != null)
                  Expanded(
                    child: Text('Cargo: ${widget.trabajador.puesto!}',
                        style: const TextStyle(fontSize: 14)),
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildFormularioEntrega() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        DropdownButtonFormField<String>(
          value: _tipoEntrega,
          decoration:
              const InputDecoration(labelText: 'Motivo de Entrega *'),
          items: const [
            DropdownMenuItem(
                value: 'PRIMERA_ENTREGA', child: Text('Primera Entrega')),
            DropdownMenuItem(value: 'REPOSICION', child: Text('Reposición')),
            DropdownMenuItem(value: 'EMERGENCIA', child: Text('Emergencia')),
          ],
          onChanged: (value) {
            setState(() => _tipoEntrega = value!);
          },
        ),
        const SizedBox(height: 16),
        TextFormField(
          controller: _observacionesController,
          decoration: const InputDecoration(
            labelText: 'Observaciones (Opcional)',
            hintText: 'Ej. Se renueva casco por desgaste...',
          ),
          maxLines: 3,
        ),
      ],
    );
  }

  Widget _buildListaItemsAgregados() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const Text('EPPs para Entregar',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            TextButton.icon(
              icon: const Icon(Icons.add_circle, size: 20),
              label: const Text('Agregar EPP'),
              onPressed: () => _mostrarDialogoAgregarEpp(context),
            ),
          ],
        ),
        const SizedBox(height: 8),
        Consumer<EntregaProvider>(
          builder: (context, provider, _) {
            if (provider.itemsParaEntrega.isEmpty) {
              return Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  border: Border.all(color: AppColors.border),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Center(
                  child: Text('Aún no has agregado EPPs a la entrega.'),
                ),
              );
            }
            return ListView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: provider.itemsParaEntrega.length,
              itemBuilder: (context, index) {
                final item = provider.itemsParaEntrega[index];
                final esDurable = item.epp.tipoUso == TipoUso.DURADERO.name; // CORREGIDO
                return Card(
                  margin: const EdgeInsets.only(bottom: 8),
                  child: ListTile(
                    leading: Icon(
                      esDurable ? Icons.hdr_strong : Icons.content_cut,
                      color: AppColors.primary,
                    ),
                    title: Text(item.epp.nombreEpp),
                    // AMBOS muestran cantidad, porque el código de serie aún no existe
                    subtitle: Text('Cantidad: ${item.cantidad ?? 0} (Estado: ${item.estadoNombre ?? 'N/A'})'),
                    trailing: IconButton(
                      icon: const Icon(Icons.remove_circle, color: AppColors.error),
                      onPressed: () => provider.removerItem(index),
                    ),
                  ),
                );
              },
            );
          },
        ),
      ],
    );
  }

  void _mostrarDialogoAgregarEpp(BuildContext context) {
    showDialog(
      context: context,
      builder: (dialogContext) {
        return Builder(
          builder: (context) {
            final entregaProvider = Provider.of<EntregaProvider>(context);
            return _AgregarEppDialog(
              provider: entregaProvider,
              areaId: widget.trabajador.areaId,
            );
          }
        );
      },
    );
  }
}

// --- Diálogo para Agregar EPP (CORREGIDO) ---

class _AgregarEppDialog extends StatefulWidget {
  final EntregaProvider provider;
  final int areaId;

  const _AgregarEppDialog({required this.provider, required this.areaId});

  @override
  State<_AgregarEppDialog> createState() => _AgregarEppDialogState();
}

class _AgregarEppDialogState extends State<_AgregarEppDialog> {
  final _formKey = GlobalKey<FormState>();
  final _cantidadController = TextEditingController(text: '1');
  final _motivoController = TextEditingController(text: 'Dotación');

  // EPP seleccionado (del catálogo)
  CatalogoEpp? _eppSeleccionado; // CORREGIDO
  // Inventario seleccionado (para saber stock y estado)
  InventarioAreaModel? _inventarioSeleccionado;

  void _onEppSeleccionado(dynamic epp) {
    setState(() {
      _eppSeleccionado = null;
      _inventarioSeleccionado = null;

      // AMBOS tipos (consumible y durable) ahora son InventarioAreaModel
      if (epp is InventarioAreaModel) {
        _inventarioSeleccionado = epp;
        _eppSeleccionado = CatalogoEpp( // CORREGIDO
          eppId: epp.eppId, // CORREGIDO
          nombreEpp: epp.nombreEpp,
          tipoUso: epp.tipoUso.name, // CORREGIDO
          caracteristicas: '', // Se necesitan estos valores porque son requeridos en el modelo, aunque se usen en DTO
          fabricante: '',
          tiempoUsoFabricante: '',
          tiempoUsoOperacion: '',
          condicionesMantenimiento: '',
          condicionesAlmacenamiento: '',
          condicionesCambioPrematuro: '',
        );
      }
    });
  }

  void _confirmarAgregar() {
    if (!_formKey.currentState!.validate() || _eppSeleccionado == null) return;

    final item = ItemEntregaSeleccionado(
      epp: _eppSeleccionado!,
      motivo: _motivoController.text,
      cantidad: int.parse(_cantidadController.text),
      instancia: null, 
      // CAMBIO: Se captura el estado del item de inventario seleccionado
      estadoNombre: _inventarioSeleccionado?.estadoNombre,
    );

    widget.provider.agregarItem(item);
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Agregar EPP a la Entrega'),
      content: Form(
        key: _formKey,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildEppSelector(),
              const SizedBox(height: 16),
              if (_eppSeleccionado != null) ...[
                
                // Se usa el mismo campo de cantidad para ambos
                _buildCantidadFields(),
                
                const SizedBox(height: 16),
                TextFormField(
                  controller: _motivoController,
                  decoration: const InputDecoration(labelText: 'Motivo *'),
                  validator: (val) => (val == null || val.isEmpty) ? 'Requerido' : null,
                ),
              ],
            ],
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Cancelar'),
        ),
        ElevatedButton(
          onPressed: _confirmarAgregar,
          child: const Text('Agregar'),
        ),
      ],
    );
  }

  Widget _buildEppSelector() {
    final List<DropdownMenuItem<dynamic>> itemsDropdown = [];

    // --- CONSUMIBLES (InventarioAreaModel) ---
    itemsDropdown.add(const DropdownMenuItem(
      enabled: false,
      child: Text('CONSUMIBLES (En esta Área)', style: TextStyle(fontWeight: FontWeight.bold)),
    ));
    itemsDropdown.addAll(widget.provider.consumiblesDisponibles.map((item) {
      return DropdownMenuItem<InventarioAreaModel>(
        value: item,
        // CAMBIO: Mostrar estado
        child: Text('${item.nombreEpp} (${item.estadoNombre}) - Disp: ${item.cantidadActual}'),
      );
    }));

    // --- DURADEROS (Ahora también InventarioAreaModel) ---
    itemsDropdown.add(const DropdownMenuItem(
      enabled: false,
      child: Text('DURADEROS (En esta Área)', style: TextStyle(fontWeight: FontWeight.bold)),
    ));
    itemsDropdown.addAll(widget.provider.duraderosDisponibles.map((item) {
      return DropdownMenuItem<InventarioAreaModel>( 
        value: item,
         // CAMBIO: Mostrar estado
        child: Text('${item.nombreEpp} (${item.estadoNombre}) - Disp: ${item.cantidadActual}'),
      );
    }));

    // Mensaje si no hay stock de NADA
    if (widget.provider.consumiblesDisponibles.isEmpty && widget.provider.duraderosDisponibles.isEmpty) {
      itemsDropdown.add(const DropdownMenuItem(
        enabled: false,
        child: Text('No hay EPPs con stock usable en esta área.'),
      ));
    }

    return DropdownButtonFormField<dynamic>(
      decoration: const InputDecoration(labelText: 'Seleccionar EPP *'),
      isExpanded: true,
      items: itemsDropdown,
      onChanged: (value) => _onEppSeleccionado(value),
      validator: (_) => _eppSeleccionado == null ? 'Seleccione un EPP' : null,
    );
  }

  Widget _buildCantidadFields() {
    return TextFormField(
      controller: _cantidadController,
      decoration: InputDecoration(
        labelText: 'Cantidad *',
        helperText: 'Max: ${_inventarioSeleccionado?.cantidadActual ?? 0}',
      ),
      keyboardType: TextInputType.number,
      validator: (val) {
        if (val == null || val.isEmpty) return 'Requerido';
        final cant = int.tryParse(val);
        if (cant == null || cant <= 0) return 'Cantidad > 0';
        if (cant > (_inventarioSeleccionado?.cantidadActual ?? 0)) {
          return 'Stock insuficiente';
        }
        return null;
      },
    );
  }
}