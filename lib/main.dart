import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

// Core
import 'core/theme/app_theme.dart';

// Data layer
import 'data/services/api_service.dart';
import 'data/repositories/auth_repository.dart';
import 'data/repositories/inventario_repository.dart';
import 'data/repositories/areas_repository.dart';
import 'data/repositories/estado_epp_repository.dart';
import 'data/repositories/trabajador_repository.dart';
import 'data/repositories/entrega_repository.dart';
import 'data/repositories/catalogo_repository.dart';
import 'data/repositories/compra_repository.dart';
import 'data/repositories/reporte_repository.dart';
import 'data/repositories/talla_repository.dart';
import 'data/repositories/norma_repository.dart'; // Sprint 5

// Providers
import 'presentation/providers/auth_provider.dart';
import 'presentation/providers/inventario_provider.dart';
import 'presentation/providers/areas_provider.dart';
import 'presentation/providers/estado_epp_provider.dart';
import 'presentation/providers/trabajador_provider.dart';
import 'presentation/providers/entrega_provider.dart';
import 'presentation/providers/catalogo_provider.dart';
import 'presentation/providers/compra_provider.dart';
import 'presentation/providers/reporte_provider.dart';
import 'presentation/providers/talla_provider.dart';
import 'presentation/providers/norma_provider.dart'; // Sprint 5

// Screens
import 'presentation/screens/auth/login_screen.dart';
import 'presentation/screens/home/home_screen.dart';
import 'presentation/screens/inventario/inventario_screen.dart';
import 'presentation/screens/inventario/actualizar_inventario_screen.dart';
import 'presentation/screens/inventario/registrar_compra_screen.dart';
import 'presentation/screens/areas/areas_screen.dart';
import 'presentation/screens/areas/area_detalle_screen.dart';
import 'presentation/screens/entregas/registrar_entrega_screen.dart';
import 'presentation/screens/areas/widgets/ficha_trabajador_screen.dart';
import 'presentation/screens/catalogo/catalogo_screen.dart';
import 'presentation/screens/dashboard/dashboard_screen.dart';
import 'presentation/screens/mantenimiento/mantenimiento_screen.dart';
// Sub-módulos de mantenimiento integrados en mantenimiento_screen.dart

// Models
import 'data/models/inventario_central_model.dart';
import 'data/models/trabajador_model.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();

  final apiService = ApiService();

  final authRepository = AuthRepository(apiService);
  final inventarioRepository = InventarioRepository(apiService);
  final areasRepository = AreasRepository(apiService);
  final estadoEppRepository = EstadoEppRepository(apiService);
  final trabajadorRepository = TrabajadorRepository(apiService);
  final entregaRepository = EntregaRepository(apiService);
  final catalogoRepository = CatalogoRepository(apiService);
  final compraRepository = CompraRepository();
  final reporteRepository = ReporteRepository(apiService);
  final tallaRepository = TallaRepository(apiService);
  final normaRepository = NormaRepository(apiService); // Sprint 5

  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(
          create: (_) => AuthProvider(authRepository),
        ),
        ChangeNotifierProvider(
          create: (_) => InventarioProvider(inventarioRepository),
        ),
        ChangeNotifierProvider(
          create: (_) => AreasProvider(areasRepository),
        ),
        ChangeNotifierProvider(
          create: (_) => EstadoEppProvider(estadoEppRepository),
        ),
        ChangeNotifierProvider(
          create: (_) => TrabajadorProvider(trabajadorRepository),
        ),
        ChangeNotifierProvider(
          create: (_) => EntregaProvider(entregaRepository, areasRepository),
        ),
        ChangeNotifierProvider(
          create: (_) => CatalogoProvider(catalogoRepository),
        ),
        ChangeNotifierProvider(
          create: (_) => CompraProvider(compraRepository),
        ),
        ChangeNotifierProvider(
          create: (_) => ReporteProvider(reporteRepository),
        ),
        ChangeNotifierProvider(
          create: (_) => TallaProvider(tallaRepository),
        ),
        // Sprint 5: NormaProvider
        ChangeNotifierProvider(
          create: (_) => NormaProvider(normaRepository),
        ),
      ],
      child: const MyApp(),
    ),
  );
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return Consumer<AuthProvider>(
      builder: (context, authProvider, _) => MaterialApp(
        title: 'Safety Digital Suite',
        debugShowCheckedModeBanner: false,
        theme: AppTheme.lightTheme,
        home: const AuthWrapper(),
        onGenerateRoute: (settings) {
          if (!authProvider.isAuthenticated && settings.name != '/') {
            return MaterialPageRoute(
              builder: (_) => const LoginScreen(),
            );
          }

          switch (settings.name) {
            case '/':
              return MaterialPageRoute(builder: (_) => const AuthWrapper());

            case '/home':
              return MaterialPageRoute(builder: (_) => const HomeScreen());

            case '/catalogo':
              return MaterialPageRoute(builder: (_) => const CatalogoScreen());

            case '/inventario':
              return MaterialPageRoute(
                  builder: (_) => const InventarioScreen());

            case '/actualizar-inventario':
              final inventario = settings.arguments as InventarioCentral;
              return MaterialPageRoute(
                builder: (_) =>
                    ActualizarInventarioScreen(inventario: inventario),
              );

            case '/areas':
              return MaterialPageRoute(builder: (_) => const AreasScreen());

            case '/area-detalle':
              final areaId = settings.arguments as int;
              return MaterialPageRoute(
                builder: (_) => AreaDetalleScreen(areaId: areaId),
              );

            case '/registrar-entrega':
              final trabajador = settings.arguments as TrabajadorModel;
              return MaterialPageRoute(
                builder: (_) =>
                    RegistrarEntregaScreen(trabajador: trabajador),
              );

            case '/ficha-trabajador':
              final trabajador = settings.arguments as TrabajadorModel;
              return MaterialPageRoute(
                builder: (_) =>
                    FichaTrabajadorScreen(trabajador: trabajador),
              );

            case '/dashboard':
              return MaterialPageRoute(
                  builder: (_) => const DashboardScreen());

            case '/mantenimiento':
              return MaterialPageRoute(
                  builder: (_) => const MantenimientoScreen());

            // Sub-módulos de mantenimiento manejados internamente en MantenimientoScreen

            default:
              return MaterialPageRoute(builder: (_) => const LoginScreen());
          }
        },
      ),
    );
  }
}

class AuthWrapper extends StatelessWidget {
  const AuthWrapper({super.key});

  @override
  Widget build(BuildContext context) {
    return Consumer<AuthProvider>(
      builder: (context, authProvider, _) {
        if (authProvider.status == AuthStatus.initial) {
          return const Scaffold(
            body: Center(child: CircularProgressIndicator()),
          );
        }
        if (authProvider.isAuthenticated) {
          return const HomeScreen();
        }
        return const LoginScreen();
      },
    );
  }
}