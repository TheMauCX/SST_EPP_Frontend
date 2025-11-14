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
import 'data/repositories/entrega_repository.dart'; // ✅ NUEVO
// Providers
import 'presentation/providers/auth_provider.dart';
import 'presentation/providers/inventario_provider.dart';
import 'presentation/providers/areas_provider.dart';
import 'presentation/providers/estado_epp_provider.dart';
import 'presentation/providers/trabajador_provider.dart';
import 'presentation/providers/entrega_provider.dart'; // ✅ NUEVO

// Screens
import 'presentation/screens/auth/login_screen.dart';
import 'presentation/screens/auth/forgot_password_screen.dart';
import 'presentation/screens/home/home_screen.dart';
import 'presentation/screens/inventario/inventario_screen.dart';
import 'presentation/screens/inventario/registrar_epp_screen.dart';
import 'presentation/screens/inventario/registrar_inventario_screen.dart';
import 'presentation/screens/inventario/actualizar_inventario_screen.dart';
import 'presentation/screens/areas/areas_screen.dart';
import 'presentation/screens/areas/area_detalle_screen.dart';
import 'presentation/screens/entregas/registrar_entrega_screen.dart';

// Models
import 'data/models/inventario_central_model.dart';
import 'data/models/area_model.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    // Inicializar servicios
    final apiService = ApiService();

    // Inicializar repositorios
    final authRepository = AuthRepository(apiService);
    final inventarioRepository = InventarioRepository(apiService);
    final areasRepository = AreasRepository(apiService);
    final estadoEppRepository = EstadoEppRepository(apiService);
    final trabajadorRepository = TrabajadorRepository(apiService);
    final entregaRepository = EntregaRepository(apiService);

    return MultiProvider(
      providers: [
        // Auth Provider
        ChangeNotifierProvider(
          create: (_) => AuthProvider(authRepository),
        ),
        // Inventario Provider
        ChangeNotifierProvider(
          create: (_) => InventarioProvider(inventarioRepository),
        ),
        // Areas Provider
        ChangeNotifierProvider(
          create: (_) => AreasProvider(areasRepository),
        ),
        // NUEVO: Estado EPP Provider
        ChangeNotifierProvider(
          create: (_) => EstadoEppProvider(estadoEppRepository),
        ),
        //  NUEVO PROVIDER
        ChangeNotifierProvider(
          create: (_) => TrabajadorProvider(trabajadorRepository),
        ),
        ChangeNotifierProvider(
          create: (_) => EntregaProvider(entregaRepository, inventarioRepository),
        ),
      ],
      child: MaterialApp(
        title: 'Sistema de Gestión de EPPs',
        debugShowCheckedModeBanner: false,
        theme: AppTheme.lightTheme,
        initialRoute: '/',
        onGenerateRoute: (settings) {
          switch (settings.name) {
            case '/':
              return MaterialPageRoute(
                builder: (context) => const AuthWrapper(),
              );
            case '/login':
              return MaterialPageRoute(
                builder: (context) => const LoginScreen(),
              );
            case '/forgot-password':
              return MaterialPageRoute(
                builder: (context) => const ForgotPasswordScreen(),
              );
            case '/home':
              return MaterialPageRoute(
                builder: (context) => const HomeScreen(),
              );
            case '/inventario':
              return MaterialPageRoute(
                builder: (context) => const InventarioScreen(),
              );
            case '/registrar-epp':
              return MaterialPageRoute(
                builder: (context) => const RegistrarEppScreen(),
              );
            case '/registrar-inventario':
              return MaterialPageRoute(
                builder: (context) => const RegistrarInventarioScreen(),
              );
            case '/actualizar-inventario':
              final inventario = settings.arguments as InventarioCentralModel;
              return MaterialPageRoute(
                builder: (context) => ActualizarInventarioScreen(
                  inventario: inventario,
                ),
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
              );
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