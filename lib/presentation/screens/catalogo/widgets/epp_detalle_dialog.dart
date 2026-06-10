// ============================================================
// epp_detalle_dialog.dart  —  Sprint 5
// NUEVO: sección "Normas aplicables" que muestra los chips de
//   cada norma con un panel desplegable de descripción completa.
//   Usa los datos de epp.normasAplicables (List<NormaModel>).
// ============================================================

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import '../../../../data/models/catalogo_epp_model.dart';
import '../../../../data/models/norma_model.dart';
import '../../../../core/constants/app_colors.dart';

class EppDetalleDialog extends StatelessWidget {
  final CatalogoEpp epp;

  const EppDetalleDialog({super.key, required this.epp});

  @override
  Widget build(BuildContext context) {
    final isMobile = MediaQuery.of(context).size.width < 600;

    return Dialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      insetPadding: EdgeInsets.symmetric(
        horizontal: isMobile ? 12 : 48,
        vertical: isMobile ? 16 : 40,
      ),
      child: Container(
        constraints: const BoxConstraints(maxWidth: 680),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // ── Header con imagen ─────────────────────────────────────
            _HeroHeader(epp: epp),

            // ── Cuerpo scrollable ─────────────────────────────────────
            Flexible(
              child: SingleChildScrollView(
                padding: EdgeInsets.all(isMobile ? 16 : 24),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Badges de tipo + estado + tallas
                    _BadgesRow(epp: epp),
                    const SizedBox(height: 20),

                    // Ficha técnica PDF (si existe)
                    if (epp.tieneFichaTecnica) ...[
                      _FichaTecnicaButton(url: epp.fichaTecnicaPath!),
                      const SizedBox(height: 20),
                    ],

                    // ── NUEVO: Normas aplicables ──────────────────────
                    if (epp.tieneNormas) ...[
                      _NormasSection(normas: epp.normasAplicables),
                      const SizedBox(height: 4),
                    ],

                    // Secciones de información
                    if (epp.caracteristicas.isNotEmpty)
                      _InfoSection(
                          titulo: 'Características',
                          icono: Icons.list_alt_outlined,
                          contenido: epp.caracteristicas),

                    _InfoGrid(epp: epp, isMobile: isMobile),

                    const SizedBox(height: 16),
                    _CondicionesSection(epp: epp),
                  ],
                ),
              ),
            ),

            // ── Footer ────────────────────────────────────────────────
            Container(
              padding:
                  const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
              decoration: BoxDecoration(
                border:
                    Border(top: BorderSide(color: Colors.grey.shade200)),
              ),
              child: Align(
                alignment: Alignment.centerRight,
                child: TextButton(
                  onPressed: () => Navigator.pop(context),
                  child: const Text('Cerrar'),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ── Sección de normas aplicables ─────────────────────────────────────────

class _NormasSection extends StatelessWidget {
  final List<NormaModel> normas;

  const _NormasSection({required this.normas});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Título de sección
        Row(children: [
          const Icon(Icons.verified_outlined,
              size: 16, color: AppColors.primary),
          const SizedBox(width: 6),
          Text(
            'Normas aplicables (${normas.length})',
            style: const TextStyle(
                fontWeight: FontWeight.bold, fontSize: 14),
          ),
        ]),
        const SizedBox(height: 12),

        // Una tarjeta desplegable por norma
        ...normas.map((norma) => _NormaCard(norma: norma)),

        const Divider(height: 28),
      ],
    );
  }
}

/// Tarjeta individual de una norma con chip coloreado y panel desplegable.
class _NormaCard extends StatefulWidget {
  final NormaModel norma;

  const _NormaCard({required this.norma});

  @override
  State<_NormaCard> createState() => _NormaCardState();
}

class _NormaCardState extends State<_NormaCard> {
  bool _expandida = false;

  @override
  Widget build(BuildContext context) {
    final color = Color(widget.norma.colorValue);
    final tieneDescripcion = widget.norma.descripcion != null &&
        widget.norma.descripcion!.isNotEmpty;

    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: color.withOpacity(0.25), width: 1.2),
        color: color.withOpacity(0.03),
      ),
      child: Column(
        children: [
          // ── Cabecera siempre visible ──────────────────────
          InkWell(
            onTap: tieneDescripcion
                ? () => setState(() => _expandida = !_expandida)
                : null,
            borderRadius: BorderRadius.circular(10),
            child: Padding(
              padding: const EdgeInsets.symmetric(
                  horizontal: 14, vertical: 12),
              child: Row(
                children: [
                  // Icono de la norma (si tiene URL) o fallback con letra
                  _NormaAvatar(norma: widget.norma, color: color),
                  const SizedBox(width: 12),

                  // Código + nombre corto
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(children: [
                          // Badge del código
                          Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 8, vertical: 3),
                            decoration: BoxDecoration(
                              color: color,
                              borderRadius: BorderRadius.circular(6),
                            ),
                            child: Text(
                              widget.norma.codigo,
                              style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 12,
                                  fontWeight: FontWeight.bold,
                                  letterSpacing: 0.4),
                            ),
                          ),
                          const SizedBox(width: 8),
                          // Badge del organismo
                          Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 6, vertical: 3),
                            decoration: BoxDecoration(
                              color: color.withOpacity(0.12),
                              borderRadius: BorderRadius.circular(6),
                              border: Border.all(
                                  color: color.withOpacity(0.4)),
                            ),
                            child: Text(
                              widget.norma.organismo,
                              style: TextStyle(
                                  color: color,
                                  fontSize: 10,
                                  fontWeight: FontWeight.w600),
                            ),
                          ),
                        ]),
                        const SizedBox(height: 4),
                        Text(
                          widget.norma.nombreCorto,
                          style: const TextStyle(
                              fontSize: 13, fontWeight: FontWeight.w500),
                        ),
                        const SizedBox(height: 2),
                        // Categoría
                        Text(
                          _labelCategoria(widget.norma.categoria),
                          style: TextStyle(
                              fontSize: 11, color: Colors.grey[600]),
                        ),
                      ],
                    ),
                  ),

                  // Flecha de expansión (si tiene descripción)
                  if (tieneDescripcion)
                    AnimatedRotation(
                      turns: _expandida ? 0.5 : 0,
                      duration: const Duration(milliseconds: 200),
                      child: Icon(Icons.keyboard_arrow_down,
                          color: Colors.grey[500], size: 20),
                    ),
                ],
              ),
            ),
          ),

          // ── Panel de descripción desplegable ─────────────
          AnimatedSize(
            duration: const Duration(milliseconds: 220),
            curve: Curves.easeInOut,
            child: _expandida && tieneDescripcion
                ? Container(
                    width: double.infinity,
                    padding: const EdgeInsets.fromLTRB(14, 0, 14, 14),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Divider(
                            height: 1, color: color.withOpacity(0.2)),
                        const SizedBox(height: 10),
                        Container(
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: color.withOpacity(0.05),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Icon(Icons.info_outline,
                                  size: 16, color: color),
                              const SizedBox(width: 8),
                              Expanded(
                                child: Text(
                                  widget.norma.descripcion!,
                                  style: TextStyle(
                                      fontSize: 12,
                                      color: Colors.grey[800],
                                      height: 1.5),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  )
                : const SizedBox.shrink(),
          ),
        ],
      ),
    );
  }

  String _labelCategoria(String categoria) {
    const map = {
      'CABEZA': '🪖 Protección de cabeza',
      'OJOS': '👁️ Protección ocular',
      'OIDOS': '👂 Protección auditiva',
      'RESPIRATORIA': '😷 Protección respiratoria',
      'MANOS': '🧤 Protección de manos',
      'PIES': '👢 Protección de pies',
      'CAIDAS': '🦺 Protección contra caídas',
      'CUERPO': '🦺 Protección corporal',
      'SENALIZACION': '⚠️ Señalización',
      'MULTIPLE': '🔰 Protección múltiple',
    };
    return map[categoria] ?? categoria;
  }
}

/// Avatar de la norma: muestra el icono si tiene URL, si no muestra
/// las iniciales del organismo sobre un fondo coloreado.
class _NormaAvatar extends StatelessWidget {
  final NormaModel norma;
  final Color color;

  const _NormaAvatar({required this.norma, required this.color});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 44,
      height: 44,
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: color.withOpacity(0.3)),
      ),
      child: norma.iconoUrl != null && norma.iconoUrl!.isNotEmpty
          ? ClipRRect(
              borderRadius: BorderRadius.circular(9),
              child: Image.network(
                norma.iconoUrl!,
                fit: BoxFit.contain,
                errorBuilder: (_, __, ___) => _initials(color),
              ),
            )
          : _initials(color),
    );
  }

  Widget _initials(Color color) {
    final initials = norma.organismo.length >= 2
        ? norma.organismo.substring(0, 2)
        : norma.organismo;
    return Center(
      child: Text(
        initials,
        style: TextStyle(
            color: color,
            fontWeight: FontWeight.bold,
            fontSize: 13),
      ),
    );
  }
}

// ── Hero con imagen del EPP ───────────────────────────────────────────────

class _HeroHeader extends StatelessWidget {
  final CatalogoEpp epp;

  const _HeroHeader({required this.epp});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        borderRadius: const BorderRadius.vertical(top: Radius.circular(16)),
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [AppColors.primary, AppColors.primary.withOpacity(0.75)],
        ),
      ),
      child: Stack(
        children: [
          if (epp.fotoReferencia?.isNotEmpty == true)
            Positioned.fill(
              child: ClipRRect(
                borderRadius:
                    const BorderRadius.vertical(top: Radius.circular(16)),
                child: Opacity(
                  opacity: 0.25,
                  child: Image.network(
                    epp.fotoReferencia!,
                    fit: BoxFit.cover,
                    errorBuilder: (_, __, ___) => const SizedBox(),
                  ),
                ),
              ),
            ),
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 20, 56, 20),
            child: Row(
              children: [
                Container(
                  width: 70, height: 70,
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.15),
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(
                        color: Colors.white.withOpacity(0.4), width: 1.5),
                  ),
                  child: epp.fotoReferencia?.isNotEmpty == true
                      ? ClipRRect(
                          borderRadius: BorderRadius.circular(9),
                          child: Image.network(
                            epp.fotoReferencia!,
                            fit: BoxFit.cover,
                            errorBuilder: (_, __, ___) => const Icon(
                                Icons.security,
                                color: Colors.white54,
                                size: 32),
                          ),
                        )
                      : const Icon(Icons.security,
                          color: Colors.white54, size: 32),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        epp.nombreEpp,
                        style: const TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                        ),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                      if (epp.fabricante.isNotEmpty) ...[
                        const SizedBox(height: 4),
                        Text(
                          epp.fabricante,
                          style: TextStyle(
                              fontSize: 13,
                              color: Colors.white.withOpacity(0.85)),
                        ),
                      ],
                      // Resumen rápido de normas en el header
                      if (epp.tieneNormas) ...[
                        const SizedBox(height: 6),
                        Wrap(
                          spacing: 4,
                          runSpacing: 4,
                          children: epp.normasAplicables
                              .take(3)
                              .map((n) => Container(
                                    padding: const EdgeInsets.symmetric(
                                        horizontal: 6, vertical: 2),
                                    decoration: BoxDecoration(
                                      color: Colors.white.withOpacity(0.2),
                                      borderRadius: BorderRadius.circular(4),
                                    ),
                                    child: Text(
                                      n.codigo,
                                      style: const TextStyle(
                                          color: Colors.white,
                                          fontSize: 10,
                                          fontWeight: FontWeight.bold),
                                    ),
                                  ))
                              .toList(),
                        ),
                        if (epp.normasAplicables.length > 3)
                          Padding(
                            padding: const EdgeInsets.only(top: 2),
                            child: Text(
                              '+${epp.normasAplicables.length - 3} más',
                              style: TextStyle(
                                  color: Colors.white.withOpacity(0.7),
                                  fontSize: 10),
                            ),
                          ),
                      ],
                    ],
                  ),
                ),
              ],
            ),
          ),
          Positioned(
            top: 8, right: 8,
            child: IconButton(
              icon: const Icon(Icons.close, color: Colors.white),
              onPressed: () => Navigator.pop(context),
              tooltip: 'Cerrar',
            ),
          ),
        ],
      ),
    );
  }
}

// ── Badges de tipo, estado, color, tallas ─────────────────────────────────

class _BadgesRow extends StatelessWidget {
  final CatalogoEpp epp;

  const _BadgesRow({required this.epp});

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: [
        _Badge(
          epp.tipoUso,
          epp.tipoUso == 'DURADERO' ? Colors.teal : Colors.orange,
        ),
        _Badge(
          epp.activo ? 'ACTIVO' : 'INACTIVO',
          epp.activo ? AppColors.success : AppColors.error,
        ),
        if (epp.color != null && epp.color!.isNotEmpty)
          _Badge('Color: ${epp.color!}', Colors.purple),
        if (epp.tieneFichaTecnica)
          _Badge('Ficha PDF', Colors.blue, icon: Icons.picture_as_pdf),
        if (epp.tieneTallas)
          _Badge('${epp.tallasDisponibles.length} tallas', Colors.indigo),
        if (epp.tieneNormas)
          _Badge('${epp.normasAplicables.length} norma(s)',
              Colors.green.shade700,
              icon: Icons.verified_outlined),
      ],
    );
  }
}

class _Badge extends StatelessWidget {
  final String label;
  final Color color;
  final IconData? icon;

  const _Badge(this.label, this.color, {this.icon});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        border: Border.all(color: color.withOpacity(0.5)),
        borderRadius: BorderRadius.circular(6),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (icon != null) ...[
            Icon(icon, size: 12, color: color),
            const SizedBox(width: 4),
          ],
          Text(
            label,
            style: TextStyle(
                color: color, fontSize: 11, fontWeight: FontWeight.bold),
          ),
        ],
      ),
    );
  }
}

// ── Botón ficha técnica PDF ───────────────────────────────────────────────

class _FichaTecnicaButton extends StatelessWidget {
  final String url;

  const _FichaTecnicaButton({required this.url});

  Future<void> _abrirPdf(BuildContext context) async {
    if (kIsWeb) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
        content: Row(children: [
          const Icon(Icons.open_in_new, color: Colors.white, size: 18),
          const SizedBox(width: 8),
          Expanded(child: Text('Abriendo PDF: $url')),
        ]),
        backgroundColor: AppColors.info,
        behavior: SnackBarBehavior.floating,
        action: SnackBarAction(
          label: 'Abrir',
          textColor: Colors.white,
          onPressed: () {},
        ),
      ));
    }
  }

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: () => _abrirPdf(context),
      borderRadius: BorderRadius.circular(10),
      child: Container(
        padding:
            const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        decoration: BoxDecoration(
          color: Colors.blue.withOpacity(0.06),
          border: Border.all(color: Colors.blue.withOpacity(0.4)),
          borderRadius: BorderRadius.circular(10),
        ),
        child: Row(children: [
          const Icon(Icons.picture_as_pdf, color: Colors.blue, size: 24),
          const SizedBox(width: 12),
          const Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Ficha técnica disponible',
                    style: TextStyle(
                        fontWeight: FontWeight.w600,
                        color: Colors.blue,
                        fontSize: 13)),
                Text('Toca para ver el documento PDF',
                    style: TextStyle(
                        color: Colors.blueGrey, fontSize: 11)),
              ],
            ),
          ),
          const Icon(Icons.open_in_new, color: Colors.blue, size: 18),
        ]),
      ),
    );
  }
}

// ── Sección de información simple ─────────────────────────────────────────

class _InfoSection extends StatelessWidget {
  final String titulo;
  final IconData icono;
  final String contenido;

  const _InfoSection({
    required this.titulo,
    required this.icono,
    required this.contenido,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(children: [
            Icon(icono, size: 16, color: AppColors.primary),
            const SizedBox(width: 6),
            Text(titulo,
                style: const TextStyle(
                    fontWeight: FontWeight.bold, fontSize: 13)),
          ]),
          const SizedBox(height: 6),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: Colors.grey[50],
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: Colors.grey.shade200),
            ),
            child: Text(contenido,
                style: const TextStyle(fontSize: 13, height: 1.5)),
          ),
        ],
      ),
    );
  }
}

// ── Grid de datos clave ───────────────────────────────────────────────────

class _InfoGrid extends StatelessWidget {
  final CatalogoEpp epp;
  final bool isMobile;

  const _InfoGrid({required this.epp, required this.isMobile});

  @override
  Widget build(BuildContext context) {
    final items = <_GridItem>[
      if (epp.tiempoUsoFabricante.isNotEmpty)
        _GridItem(Icons.factory_outlined, 'Vida útil (fabricante)',
            epp.tiempoUsoFabricante),
      if (epp.tiempoUsoOperacion.isNotEmpty)
        _GridItem(Icons.access_time_outlined, 'Vida útil (operación)',
            epp.tiempoUsoOperacion),
      if (epp.color?.isNotEmpty == true)
        _GridItem(Icons.palette_outlined, 'Color', epp.color!),
    ];

    if (epp.tieneTallas) {
      items.add(_GridItem(
        Icons.straighten_outlined,
        'Tallas disponibles',
        epp.tallasDisponibles.map((t) => t.nombre).join(' · '),
      ));
    }

    // Stock min/max
    if (epp.cantidadMinima != null || epp.cantidadMaxima != null) {
      final min = epp.cantidadMinima != null ? 'Mín: ${epp.cantidadMinima}' : '';
      final max = epp.cantidadMaxima != null ? 'Máx: ${epp.cantidadMaxima}' : '';
      final val = [min, max].where((s) => s.isNotEmpty).join('  ·  ');
      if (val.isNotEmpty) {
        items.add(_GridItem(Icons.inventory_outlined, 'Umbrales de stock', val));
      }
    }

    if (items.isEmpty) return const SizedBox.shrink();

    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Wrap(
        spacing: 12,
        runSpacing: 12,
        children: items
            .map((item) => SizedBox(
                  width: isMobile ? double.infinity : 300,
                  child: _GridTile(item: item),
                ))
            .toList(),
      ),
    );
  }
}

class _GridItem {
  final IconData icon;
  final String label;
  final String value;

  const _GridItem(this.icon, this.label, this.value);
}

class _GridTile extends StatelessWidget {
  final _GridItem item;

  const _GridTile({required this.item});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppColors.primary.withOpacity(0.04),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: AppColors.primary.withOpacity(0.15)),
      ),
      child: Row(children: [
        Icon(item.icon, size: 18, color: AppColors.primary),
        const SizedBox(width: 10),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(item.label,
                  style: TextStyle(
                      fontSize: 10,
                      color: Colors.grey[600],
                      fontWeight: FontWeight.w500)),
              const SizedBox(height: 2),
              Text(item.value,
                  style: const TextStyle(
                      fontSize: 13, fontWeight: FontWeight.w600)),
            ],
          ),
        ),
      ]),
    );
  }
}

// ── Condiciones ───────────────────────────────────────────────────────────

class _CondicionesSection extends StatelessWidget {
  final CatalogoEpp epp;

  const _CondicionesSection({required this.epp});

  @override
  Widget build(BuildContext context) {
    final condiciones = <_CondItem>[
      if (epp.condicionesMantenimiento.isNotEmpty)
        _CondItem(Icons.build_outlined, 'Mantenimiento',
            epp.condicionesMantenimiento),
      if (epp.condicionesAlmacenamiento.isNotEmpty)
        _CondItem(Icons.warehouse_outlined, 'Almacenamiento',
            epp.condicionesAlmacenamiento),
      if (epp.condicionesCambioPrematuro.isNotEmpty)
        _CondItem(Icons.warning_amber_outlined, 'Cambio prematuro',
            epp.condicionesCambioPrematuro),
    ];

    if (condiciones.isEmpty) return const SizedBox.shrink();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Divider(height: 24),
        const Text('Condiciones de uso',
            style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
        const SizedBox(height: 12),
        ...condiciones.map((c) => _CondTile(item: c)),
      ],
    );
  }
}

class _CondItem {
  final IconData icon;
  final String titulo;
  final String contenido;

  const _CondItem(this.icon, this.titulo, this.contenido);
}

class _CondTile extends StatelessWidget {
  final _CondItem item;

  const _CondTile({required this.item});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(6),
            decoration: BoxDecoration(
              color: AppColors.primary.withOpacity(0.08),
              borderRadius: BorderRadius.circular(6),
            ),
            child: Icon(item.icon, size: 16, color: AppColors.primary),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(item.titulo,
                    style: const TextStyle(
                        fontWeight: FontWeight.w600, fontSize: 12)),
                const SizedBox(height: 4),
                Text(item.contenido,
                    style: TextStyle(
                        fontSize: 12,
                        color: Colors.grey[700],
                        height: 1.4)),
              ],
            ),
          ),
        ],
      ),
    );
  }
}