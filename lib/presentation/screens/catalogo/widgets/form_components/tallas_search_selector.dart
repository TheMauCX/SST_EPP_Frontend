import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../../../data/models/talla_model.dart';
import '../../../../providers/talla_provider.dart';

class TallasSearchSelector extends StatefulWidget {
  final Set<int> tallasSeleccionadas;
  final void Function(int id, bool sel) onToggle;

  const TallasSearchSelector({
    super.key,
    required this.tallasSeleccionadas,
    required this.onToggle,
  });

  @override
  State<TallasSearchSelector> createState() => _TallasSearchSelectorState();
}

class _TallasSearchSelectorState extends State<TallasSearchSelector> {
  final _autocompleteKey = GlobalKey();
  late TextEditingController _textController;

  @override
  Widget build(BuildContext context) {
    return Consumer<TallaProvider>(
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
              Text('Cargando tallas…', style: TextStyle(color: Colors.grey)),
            ]),
          );
        }

        final tallas = provider.tallas;
        if (tallas.isEmpty) return const SizedBox.shrink();

        // Filtrar tallas que no han sido seleccionadas todavía
        final tallasDisponibles = tallas
            .where((t) => !widget.tallasSeleccionadas.contains(t.tallaId))
            .toList();

        final tallasSeleccionadasObjects = tallas
            .where((t) => widget.tallasSeleccionadas.contains(t.tallaId))
            .toList();

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(children: [
              Text('Tallas disponibles',
                  style: Theme.of(context)
                      .textTheme
                      .bodyMedium
                      ?.copyWith(fontWeight: FontWeight.w500)),
              const SizedBox(width: 6),
              Text('(deja vacío si no maneja tallas)',
                  style: TextStyle(fontSize: 11, color: Colors.grey[500])),
            ]),
            const SizedBox(height: 8),

            // Autocomplete para buscar y seleccionar tallas
            Autocomplete<TallaModel>(
              key: _autocompleteKey,
              displayStringForOption: (t) => t.nombre,
              optionsBuilder: (textEditingValue) {
                if (textEditingValue.text.isEmpty) {
                  return tallasDisponibles;
                }
                return tallasDisponibles.where((t) => t.nombre
                    .toLowerCase()
                    .contains(textEditingValue.text.toLowerCase()));
              },
              onSelected: (TallaModel selection) {
                widget.onToggle(selection.tallaId, true);
                // Limpiar el campo de texto después de seleccionar
                _textController.clear();
              },
              fieldViewBuilder: (context, textEditingController, focusNode, onFieldSubmitted) {
                _textController = textEditingController;
                return TextField(
                  controller: textEditingController,
                  focusNode: focusNode,
                  decoration: const InputDecoration(
                    labelText: 'Buscar talla...',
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
                      constraints: const BoxConstraints(maxHeight: 200, maxWidth: 300),
                      child: ListView.builder(
                        padding: EdgeInsets.zero,
                        shrinkWrap: true,
                        itemCount: options.length,
                        itemBuilder: (BuildContext context, int index) {
                          final option = options.elementAt(index);
                          return ListTile(
                            title: Text(option.nombre),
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

            // Mostrar tallas seleccionadas como Chips
            if (tallasSeleccionadasObjects.isNotEmpty)
              Wrap(
                spacing: 7,
                runSpacing: 7,
                children: tallasSeleccionadasObjects.map((talla) {
                  return Chip(
                    label: Text(talla.nombre,
                        style: const TextStyle(
                            fontSize: 12, fontWeight: FontWeight.bold)),
                    onDeleted: () => widget.onToggle(talla.tallaId, false),
                    backgroundColor: Colors.blue.withOpacity(0.15),
                    deleteIconColor: Colors.blue,
                  );
                }).toList(),
              ),

            if (tallasSeleccionadasObjects.isNotEmpty) const SizedBox(height: 14),
          ],
        );
      },
    );
  }
}
