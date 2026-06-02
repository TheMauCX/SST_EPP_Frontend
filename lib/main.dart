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

// Providers
import 'presentation/providers/auth_provider.dart';
import 'presentation/providers/inventario_provider.dart';
import 'presentation/providers/areas_provider.dart';
import 'presentation/providers/estado_epp_provider.dart';
import 'presentation/providers/trabajador_provider.dart';
import 'presentation/providers/entrega_provider.dart';
import 'presentation/providers/catalogo_provider.dart';
import 'presentation/providers/compra_provider.dart';

// Screens
import 'presentation/screens/auth/login_screen.dart';
import 'presentation/screens/auth/forgot_password_screen.dart';
import 'presentation/screens/home/home_screen.dart';
import 'presentation/screens/inventario/inventario_screen.dart';
import 'presentation/screens/inventario/actualizar_inventario_screen.dart';
import 'presentation/screens/areas/areas_screen.dart';
import 'presentation/screens/areas/area_detalle_screen.dart';
import 'presentation/screens/entregas/registrar_entrega_screen.dart';
import 'presentation/screens/catalogo/catalogo_screen.dart';

// Models
import 'data/models/inventario_central_model.dart'; // Asegúrate que esta importación sea correcta según tu proyecto
// import 'data/models/area_model.dart';
// import 'data/models/trabajador_model.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();

  // Inicializar servicio API
  final apiService = ApiService();

  // Inicializar repositorios
  final authRepository = AuthRepository(apiService);
  final inventarioRepository = InventarioRepository(); // Si tu InventarioRepository recibe apiService, ponlo aquí
  /*final areasRepository = AreasRepository(apiService);*/
  final estadoEppRepository = EstadoEppRepository(apiService);
  final trabajadorRepository = TrabajadorRepository(apiService);
  //final entregaRepository = EntregaRepository(apiService);
  
  // NUEVOS REPOSITORIOS
  final catalogoRepository = CatalogoRepository(); 
  final compraRepository = CompraRepository();

  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(
          create: (_) => AuthProvider(authRepository),
        ),
        ChangeNotifierProvider(
          create: (_) => InventarioProvider(inventarioRepository),
        ),
        /*ChangeNotifierProvider(
          create: (_) => AreasProvider(areasRepository),
        ),*/
        ChangeNotifierProvider(
          create: (_) => EstadoEppProvider(estadoEppRepository),
        ),
        ChangeNotifierProvider(
          create: (_) => TrabajadorProvider(trabajadorRepository),
        ),
        /*ChangeNotifierProvider(
          create: (_) => EntregaProvider(entregaRepository),
        ),*/
        
        // NUEVOS PROVIDERS (Con Inyección de Dependencias)
        ChangeNotifierProvider(
          create: (_) => CatalogoProvider(catalogoRepository),
        ),
        ChangeNotifierProvider(
          create: (_) => CompraProvider(compraRepository),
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
        title: 'SST EPP App',
        debugShowCheckedModeBanner: false,
        theme: AppTheme.lightTheme,
        // En lugar de usar initialRoute, usamos home para manejar el estado
        home: const AuthWrapper(),
        onGenerateRoute: (settings) {
          // Si no está autenticado y no es login o forgot password, redirigir a login
          if (!authProvider.isAuthenticated &&
              settings.name != '/' &&
              settings.name != '/forgot-password') {
            return MaterialPageRoute(
              builder: (context) => const LoginScreen(),
            );
          }

          switch (settings.name) {
            case '/':
              return MaterialPageRoute(
                builder: (context) => const AuthWrapper(),
              );
            case '/forgot-password':
              return MaterialPageRoute(
                builder: (context) => const ForgotPasswordScreen(),
              );
            case '/home':
              return MaterialPageRoute(
                builder: (context) => const HomeScreen(),
              );
            
            // RUTAS ACTIVAS
            case '/catalogo':
              return MaterialPageRoute(
                builder: (context) => const CatalogoScreen(),
              );
            case '/inventario':
              return MaterialPageRoute(
                builder: (context) => const InventarioScreen(),
              );
              
            // RUTAS AÚN COMENTADAS O POR ARREGLAR
            /*case '/actualizar-inventario':
              final inventario = settings.arguments as InventarioAreaModel;
              return MaterialPageRoute(
                builder: (context) =>
                    ActualizarInventarioScreen(inventario: inventario),
              );
            case '/areas':
              return MaterialPageRoute(
                builder: (context) => const AreasScreen(),
              );
            case '/area-detalle':
              final areaId = settings.arguments as int;
              return MaterialPageRoute(
                builder: (context) => AreaDetalleScreen(areaId: areaId),
              );
            case '/registrar-entrega':
              final trabajador = settings.arguments as TrabajadorAreaModel;
              return MaterialPageRoute(
                builder: (context) =>
                    RegistrarEntregaScreen(trabajador: trabajador),
              );*/
            default:
              return MaterialPageRoute(
                builder: (context) => const LoginScreen(),
              );
          }
        },
      ),
    );
  }
}

// Auth Wrapper
class AuthWrapper extends StatelessWidget {
  const AuthWrapper({super.key});

  @override
  Widget build(BuildContext context) {
    return Consumer<AuthProvider>(
      builder: (context, authProvider, _) {
        if (authProvider.status == AuthStatus.initial) {
          return const Scaffold(
            body: Center(
              child: CircularProgressIndicator(),
            ),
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