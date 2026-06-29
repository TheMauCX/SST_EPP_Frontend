// ============================================================
// pagination_bar.dart
// Widget reutilizable que se coloca en la parte inferior de
// cualquier listado paginado.
// Muestra: "X – Y de N resultados" + flechas anterior/siguiente
// + selector de tamaño de página.
// ============================================================

import 'package:flutter/material.dart';

class PaginationBar extends StatelessWidget {
  final int paginaActual;   // 0-based (igual que el backend Spring)
  final int totalPaginas;
  final int totalElementos;
  final int tamanioPagina;
  final bool isLoading;
  final ValueChanged<int> onPaginaCambia;     // recibe página 0-based
  final ValueChanged<int>? onTamanioCambia;   // null = no mostrar selector

  /// Opciones de tamaño de página disponibles en el selector
  final List<int> tamanosDisponibles;

  const PaginationBar({
    super.key,
    required this.paginaActual,
    required this.totalPaginas,
    required this.totalElementos,
    required this.tamanioPagina,
    required this.isLoading,
    required this.onPaginaCambia,
    this.onTamanioCambia,
    this.tamanosDisponibles = const [10, 20, 50],
  });

  /// Rango visible: "Mostrando 1–20 de 87"
  String get _rangoTexto {
    if (totalElementos == 0) return '0 resultados';
    final desde = paginaActual * tamanioPagina + 1;
    final hasta =
        ((paginaActual + 1) * tamanioPagina).clamp(0, totalElementos);
    return 'Mostrando $desde–$hasta de $totalElementos';
  }

  @override
  Widget build(BuildContext context) {
    if (totalElementos == 0 && !isLoading) return const SizedBox.shrink();

    final hayAnterior = paginaActual > 0 && !isLoading;
    final haySiguiente = paginaActual < totalPaginas - 1 && !isLoading;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
      decoration: BoxDecoration(
        color: Colors.white,
        border: Border(top: BorderSide(color: Colors.grey.shade200)),
        boxShadow: [
          BoxShadow(
              color: Colors.black.withOpacity(0.03),
              blurRadius: 4,
              offset: const Offset(0, -2)),
        ],
      ),
      child: Wrap(
        alignment: WrapAlignment.spaceBetween,
        crossAxisAlignment: WrapCrossAlignment.center,
        spacing: 16,
        runSpacing: 12,
        children: [
          // ── Texto de rango ──────────────────────────────────────
          Text(
            _rangoTexto,
            style: TextStyle(
                fontSize: 12,
                color: Colors.grey[600],
                fontWeight: FontWeight.w500),
          ),

          // ── Controles ───────────────────────────────────────────
          Wrap(
            crossAxisAlignment: WrapCrossAlignment.center,
            spacing: 16,
            runSpacing: 12,
            children: [
              // ── Selector de tamaño (opcional) ───────────────────────
              if (onTamanioCambia != null)
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text('Por página:',
                        style: TextStyle(fontSize: 12, color: Colors.grey[500])),
                    const SizedBox(width: 6),
                    Container(
                      height: 30,
                      padding: const EdgeInsets.symmetric(horizontal: 8),
                      decoration: BoxDecoration(
                        border: Border.all(color: Colors.grey.shade300),
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: DropdownButtonHideUnderline(
                        child: DropdownButton<int>(
                          value: tamanosDisponibles.contains(tamanioPagina)
                              ? tamanioPagina
                              : tamanosDisponibles.first,
                          isDense: true,
                          style: const TextStyle(fontSize: 12, color: Colors.black87),
                          items: tamanosDisponibles
                              .map((t) => DropdownMenuItem(
                                    value: t,
                                    child: Text('$t'),
                                  ))
                              .toList(),
                          onChanged: isLoading
                              ? null
                              : (v) {
                                  if (v != null) onTamanioCambia!(v);
                                },
                        ),
                      ),
                    ),
                  ],
                ),

              // ── Navegación ─────────────────────────────────────────
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  // Primera página
                  _NavBtn(
                    icon: Icons.first_page,
                    enabled: hayAnterior,
                    tooltip: 'Primera página',
                    onTap: () => onPaginaCambia(0),
                  ),
                  // Anterior
                  _NavBtn(
                    icon: Icons.chevron_left,
                    enabled: hayAnterior,
                    tooltip: 'Página anterior',
                    onTap: () => onPaginaCambia(paginaActual - 1),
                  ),

                  // Indicador de página actual
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                    decoration: BoxDecoration(
                      color: Theme.of(context).colorScheme.primary.withOpacity(0.08),
                      borderRadius: BorderRadius.circular(6),
                    ),
                    child: isLoading
                        ? const SizedBox(
                            width: 14,
                            height: 14,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          )
                        : Text(
                            '${paginaActual + 1} / ${totalPaginas.clamp(1, 999)}',
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.bold,
                              color: Theme.of(context).colorScheme.primary,
                            ),
                          ),
                  ),

                  // Siguiente
                  _NavBtn(
                    icon: Icons.chevron_right,
                    enabled: haySiguiente,
                    tooltip: 'Página siguiente',
                    onTap: () => onPaginaCambia(paginaActual + 1),
                  ),
                  // Última página
                  _NavBtn(
                    icon: Icons.last_page,
                    enabled: haySiguiente,
                    tooltip: 'Última página',
                    onTap: () => onPaginaCambia(totalPaginas - 1),
                  ),
                ],
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _NavBtn extends StatelessWidget {
  final IconData icon;
  final bool enabled;
  final String tooltip;
  final VoidCallback onTap;

  const _NavBtn({
    required this.icon,
    required this.enabled,
    required this.tooltip,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: tooltip,
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: enabled ? onTap : null,
          borderRadius: BorderRadius.circular(6),
          child: Padding(
            padding: const EdgeInsets.all(6),
            child: Icon(
              icon,
              size: 20,
              color: enabled
                  ? Theme.of(context).colorScheme.primary
                  : Colors.grey[350],
            ),
          ),
        ),
      ),
    );
  }
}