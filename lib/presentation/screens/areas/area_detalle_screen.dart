import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/areas_provider.dart';
import '../../providers/inventario_provider.dart';
import 'widgets/area_header.dart';
import 'widgets/area_stats.dart';
import 'widgets/inventario_agrupado_tab.dart';
import 'widgets/trabajadores_tab.dart';
import 'widgets/area_empty_states.dart';

class AreaDetalleScreen extends StatefulWidget {
  final int areaId;
  const AreaDetalleScreen({super.key, required this.areaId});

  @override
  State<AreaDetalleScreen> createState() => _AreaDetalleScreenState();
}

class _AreaDetalleScreenState extends State<AreaDetalleScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<AreasProvider>().seleccionarArea(widget.areaId);
      context.read<InventarioProvider>().cargarAgrupado(tamanio: 200);
    });
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Consumer<AreasProvider>(
        builder: (_, provider, __) {
          if (provider.isLoadingDetalle) {
            return const Center(child: CircularProgressIndicator());
          }
          if (provider.errorMessage != null) {
            return ErrorView(
              message: provider.errorMessage!,
              onRetry: () => provider.seleccionarArea(widget.areaId),
            );
          }
          final area = provider.areaSeleccionada;
          if (area == null) {
            return const Center(child: Text('Área no encontrada'));
          }
          return NestedScrollView(
            headerSliverBuilder: (_, innerBoxIsScrolled) => [
              SliverAppBar(
                title: const Text('Detalle del Área'),
                pinned: true,
                floating: true,
                forceElevated: innerBoxIsScrolled,
                actions: [
                  IconButton(
                    icon: const Icon(Icons.refresh),
                    onPressed: () => provider.seleccionarArea(widget.areaId),
                  ),
                ],
                bottom: TabBar(
                  controller: _tabController,
                  tabs: const [
                    Tab(icon: Icon(Icons.inventory_2), text: 'Inventario'),
                    Tab(icon: Icon(Icons.people), text: 'Trabajadores'),
                  ],
                ),
              ),
              SliverToBoxAdapter(
                child: Column(children: [
                  AreaHeader(area: area),
                  AreaStats(provider: provider),
                  const Divider(height: 1),
                ]),
              ),
            ],
            body: TabBarView(
              controller: _tabController,
              children: [
                InventarioAgrupadoTab(
                    areaId: widget.areaId, provider: provider),
                TrabajadoresTab(
                    areaId: widget.areaId, provider: provider),
              ],
            ),
          );
        },
      ),
    );
  }
}