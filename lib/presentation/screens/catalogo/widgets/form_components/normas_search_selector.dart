import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../../../data/models/norma_model.dart';
import '../../../../providers/norma_provider.dart';

class NormasSearchSelector extends StatefulWidget {
  final Set<int> normasSeleccionadas;
  final void Function(int id, bool sel) onToggle;

  const NormasSearchSelector({
    super.key,
    required this.normasSeleccionadas,
    required this.onToggle,
  });

  @override
  State<NormasSearchSelector> createState() => _NormasSearchSelectorState();
}

class _NormasSearchSelectorState extends State<NormasSearchSelector> {
  final _autocompleteKey = GlobalKey();
  late TextEditingController _textController;

  @override
  Widget build(BuildContext context) {
    return Consumer<NormaProvider>(
      builder: (_, provider, __) {
        if (provider.isLoading) {
          return const Padding(
            padding: EdgeInsets.symmetric(vertical: 8),
            child: Row(children: [
              SizedBox(
                  width: 18,
                  height: 18,
                  child: CircularProgressIndicator(strokeWidth: 2)),
              SizedBox(width: 10),
              Text('Cargando normas…', style: TextStyle(color: Colors.grey)),
            ]),
          );
        }

        final normas = provider.normas;
        if (normas.isEmpty) return const SizedBox.shrink();

        // Filtrar normas activas que no han sido seleccionadas todavía
        // (no se ofrecen normas inactivas para asignar a un EPP).
        final normasDisponibles = normas
            .where((n) =>
                n.activo && !widget.normasSeleccionadas.contains(n.normaId))
            .toList();

        final normasSeleccionadasObjects = normas
            .where((n) => widget.normasSeleccionadas.contains(n.normaId))
            .toList();

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(children: [
              Icon(Icons.verified_outlined, size: 16, color: Colors.grey[600]),
              const SizedBox(width: 6),
              const Text('Normas aplicables',
                  style: TextStyle(fontWeight: FontWeight.w600, fontSize: 13)),
              const SizedBox(width: 5),
              Text('(selección opcional — múltiple)',
                  style: TextStyle(fontSize: 11, color: Colors.grey[500])),
            ]),
            const SizedBox(height: 8),

            // Autocomplete para buscar y seleccionar normas
            Autocomplete<NormaModel>(
              key: _autocompleteKey,
              displayStringForOption: (n) => n.codigo,
              optionsBuilder: (textEditingValue) {
                if (textEditingValue.text.isEmpty) {
                  return normasDisponibles;
                }
                return normasDisponibles.where((n) =>
                    n.codigo.toLowerCase().contains(textEditingValue.text.toLowerCase()) ||
                    n.nombreCorto.toLowerCase().contains(textEditingValue.text.toLowerCase()));
              },
              onSelected: (NormaModel selection) {
                widget.onToggle(selection.normaId, true);
                _textController.clear();
              },
              fieldViewBuilder: (context, textEditingController, focusNode, onFieldSubmitted) {
                _textController = textEditingController;
                return TextField(
                  controller: textEditingController,
                  focusNode: focusNode,
                  decoration: const InputDecoration(
                    labelText: 'Buscar norma por código o nombre...',
                    prefixIcon: Icon(Icons.search),
                    suffixIcon: Icon(Icons.arrow_drop_down),
                    border: OutlineInputBorder(),
                  ),
                  onSubmitted: (String value) {
                    onFieldSubmitted();
                  },
                );
              },
              optionsViewBuilder: (context, onSelected, options) {
                return Align(
                  alignment: Alignment.topLeft,
                  child: Material(
                    elevation: 4.0,
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(maxHeight: 250, maxWidth: 300),
                      child: ListView.builder(
                        padding: EdgeInsets.zero,
                        shrinkWrap: true,
                        itemCount: options.length,
                        itemBuilder: (BuildContext context, int index) {
                          final option = options.elementAt(index);
                          final color = Color(option.colorValue);
                          return ListTile(
                            leading: option.iconoUrl != null
                                ? Image.network(
                                    option.iconoUrl!,
                                    width: 24,
                                    height: 24,
                                    errorBuilder: (_, __, ___) => const Icon(Icons.verified),
                                  )
                                : Icon(Icons.verified, color: color),
                            title: Text(option.codigo),
                            subtitle: Text(option.nombreCorto, maxLines: 1, overflow: TextOverflow.ellipsis),
                            onTap: () {
                              onSelected(option);
                            },
                          );
                        },
                      ),
                    ),
                  ),
                );
              },
            ),

            const SizedBox(height: 12),

            // Mostrar normas seleccionadas como Chips interactivos
            if (normasSeleccionadasObjects.isNotEmpty)
              Wrap(
                spacing: 7,
                runSpacing: 7,
                children: normasSeleccionadasObjects.map((norma) {
                  final color = Color(norma.colorValue);
                  return Chip(
                    avatar: norma.iconoUrl != null
                        ? Image.network(
                            norma.iconoUrl!,
                            width: 16,
                            height: 16,
                            errorBuilder: (_, __, ___) => const SizedBox.shrink(),
                          )
                        : null,
                    label: Text(
                      norma.codigo,
                      style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 12, color: Colors.white),
                    ),
                    onDeleted: () => widget.onToggle(norma.normaId, false),
                    backgroundColor: color,
                    deleteIconColor: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                      side: BorderSide(color: color),
                    ),
                    padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 0),
                  );
                }).toList(),
              ),

            if (normasSeleccionadasObjects.isNotEmpty) ...[
              const SizedBox(height: 6),
              Text(
                '${normasSeleccionadasObjects.length} norma(s) seleccionada(s)',
                style: const TextStyle(
                    fontSize: 11, color: Colors.blue, fontWeight: FontWeight.w500),
              ),
              const SizedBox(height: 4),
            ],
          ],
        );
      },
    );
  }
}
