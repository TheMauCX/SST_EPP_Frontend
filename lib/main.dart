import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'core/theme/app_theme.dart';
import 'data/services/api_service.dart';
import 'data/repositories/auth_repository.dart';
import 'data/repositories/inventario_repository.dart';
import 'presentation/providers/auth_provider.dart';
import 'presentation/providers/inventario_provider.dart';
import 'presentation/screens/auth/login_screen.dart';
import 'presentation/screens/auth/forgot_password_screen.dart';
import 'presentation/screens/home/home_screen.dart';
import 'presentation/screens/inventario/inventario_screen.dart';
import 'presentation/screens/inventario/registrar_inventario_screen.dart';
import 'presentation/screens/inventario/registrar_epp_screen.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    // Inicializar servicios
    final apiService = ApiService();
    final authRepository = AuthRepository(apiService);
    final inventarioRepository = InventarioRepository(apiService);

    return MultiProvider(
      providers: [
        ChangeNotifierProvider(
          create: (_) => AuthProvider(authRepository),
        ),
        ChangeNotifierProvider(
          create: (_) => InventarioProvider(inventarioRepository),
        ),
      ],
      child: MaterialApp(
        title: 'Safety Digital Suite',
        debugShowCheckedModeBanner: false,
        theme: AppTheme.lightTheme,
        initialRoute: '/',
        routes: {
          '/': (context) => const AuthWrapper(),
          '/login': (context) => const LoginScreen(),
          '/forgot-password': (context) => const ForgotPasswordScreen(),
          '/home': (context) => const HomeScreen(),
          '/inventario': (context) => InventarioScreen(),
          '/registrar-inventario': (context) => RegistrarInventarioScreen(),
          '/registrar-epp': (context) => RegistrarEppScreen(),
        },
      ),
    );
  }
}

// Wrapper para verificar autenticación inicial
class AuthWrapper extends StatelessWidget {
  const AuthWrapper({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Consumer<AuthProvider>(
      builder: (context, authProvider, _) {
        // Mostrar loading mientras se verifica el estado
        if (authProvider.status == AuthStatus.initial ||
            authProvider.status == AuthStatus.loading) {
          return const Scaffold(
            body: Center(
              child: CircularProgressIndicator(),
            ),
          );
        }

        // Si está autenticado, ir al home
        if (authProvider.isAuthenticated) {
          return const HomeScreen();
        }

        // Si no está autenticado, ir al login
        return const LoginScreen();
      },
    );
  }
}