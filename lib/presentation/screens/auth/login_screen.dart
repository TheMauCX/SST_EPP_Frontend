// login_screen.dart — Sprint 6
// CAMBIO: presionar Enter en cualquier campo del formulario
//   lanza el login (equivalente a pulsar el botón).

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../core/constants/app_colors.dart';
import '../../providers/auth_provider.dart';
import '../../widgets/custom_text_field.dart';
import '../../widgets/custom_button.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({Key? key}) : super(key: key);

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _formKey = GlobalKey<FormState>();
  final _usernameController = TextEditingController();
  final _passwordController = TextEditingController();

  // FocusNodes para manejar Tab y Enter entre campos
  final _usernameFocus = FocusNode();
  final _passwordFocus = FocusNode();

  bool _rememberMe = false;

  @override
  void dispose() {
    _usernameController.dispose();
    _passwordController.dispose();
    _usernameFocus.dispose();
    _passwordFocus.dispose();
    super.dispose();
  }

  Future<void> _handleLogin() async {
    if (_formKey.currentState!.validate()) {
      final authProvider = context.read<AuthProvider>();
      final success = await authProvider.login(
        _usernameController.text.trim(),
        _passwordController.text,
      );
      if (mounted) {
        if (success) {
          Navigator.of(context).pushReplacementNamed('/home');
        } else {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(
                  authProvider.errorMessage ?? 'Error al iniciar sesión'),
              backgroundColor: AppColors.error,
            ),
          );
        }
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;
    final isMobile = size.width < 768;

    return Scaffold(
      body: Center(
        child: SingleChildScrollView(
          child: Padding(
            padding: EdgeInsets.symmetric(
              horizontal: isMobile ? 24 : 0,
              vertical: 40,
            ),
            child: Container(
              constraints: const BoxConstraints(maxWidth: 480),
              child: Card(
                elevation: isMobile ? 0 : 8,
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(24)),
                child: Padding(
                  padding: const EdgeInsets.all(40),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      // Logo y título
                      Column(children: [
                        Container(
                          width: 80, height: 80,
                          decoration: BoxDecoration(
                            color: AppColors.primary.withOpacity(0.1),
                            shape: BoxShape.circle,
                          ),
                          child: const Icon(Icons.security,
                              size: 40, color: AppColors.primary),
                        ),
                        const SizedBox(height: 24),
                        Text('Safety Digital Suite',
                            style:
                                Theme.of(context).textTheme.displayMedium,
                            textAlign: TextAlign.center),
                        const SizedBox(height: 8),
                        Text('Gestión de EPPs - UPeU',
                            style:
                                Theme.of(context).textTheme.bodyMedium,
                            textAlign: TextAlign.center),
                      ]),
                      const SizedBox(height: 40),

                      // Formulario con soporte de Enter
                      Form(
                        key: _formKey,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            // Campo usuario — al presionar Enter pasa al campo de contraseña
                            _EnterTextField(
                              controller: _usernameController,
                              focusNode: _usernameFocus,
                              nextFocus: _passwordFocus,
                              label: 'Nombre de Usuario',
                              hint: 'usuario',
                              keyboardType: TextInputType.text,
                              prefixIcon: const Icon(Icons.person_outline),
                              validator: (value) {
                                if (value == null || value.isEmpty) {
                                  return 'Por favor ingresa tu usuario';
                                }
                                return null;
                              },
                            ),
                            const SizedBox(height: 24),

                            // Campo contraseña — al presionar Enter ejecuta el login
                            _EnterPasswordField(
                              controller: _passwordController,
                              focusNode: _passwordFocus,
                              onSubmit: _handleLogin,
                              label: 'Contraseña',
                              hint: 'password',
                              validator: (value) {
                                if (value == null || value.isEmpty) {
                                  return 'Por favor ingresa tu contraseña';
                                }
                                if (value.length < 6) {
                                  return 'Mínimo 6 caracteres';
                                }
                                return null;
                              },
                            ),
                            const SizedBox(height: 16),

                            Wrap(
                              alignment: WrapAlignment.spaceBetween,
                              crossAxisAlignment: WrapCrossAlignment.center,
                              children: [
                                Row(mainAxisSize: MainAxisSize.min, children: [
                                  Checkbox(
                                    value: _rememberMe,
                                    onChanged: (value) => setState(
                                        () => _rememberMe = value ?? false),
                                  ),
                                  const Text('Recordarme'),
                                ]),
                                TextButton(
                                  onPressed: () => Navigator.of(context)
                                      .pushNamed('/forgot-password'),
                                  child: const Text('¿Olvidaste tu Contraseña?'),
                                ),
                              ],
                            ),
                            const SizedBox(height: 32),

                            // Botón de login
                            Consumer<AuthProvider>(
                              builder: (context, authProvider, _) =>
                                  CustomButton(
                                text: 'Iniciar sesión',
                                onPressed: _handleLogin,
                                isLoading: authProvider.isLoading,
                              ),
                            ),
                            const SizedBox(height: 32),

                            Text(
                              'Al iniciar sesión aceptas los Términos de Servicio y la Política de Privacidad.',
                              style: Theme.of(context).textTheme.bodySmall,
                              textAlign: TextAlign.center,
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

// ── Campo de texto que avanza al siguiente con Enter ──────────

class _EnterTextField extends StatelessWidget {
  final TextEditingController controller;
  final FocusNode focusNode;
  final FocusNode nextFocus;
  final String label;
  final String? hint;
  final TextInputType? keyboardType;
  final Widget? prefixIcon;
  final String? Function(String?)? validator;

  const _EnterTextField({
    required this.controller,
    required this.focusNode,
    required this.nextFocus,
    required this.label,
    this.hint,
    this.keyboardType,
    this.prefixIcon,
    this.validator,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label,
            style: Theme.of(context)
                .textTheme
                .bodyMedium
                ?.copyWith(fontWeight: FontWeight.w500)),
        const SizedBox(height: 8),
        TextFormField(
          controller: controller,
          focusNode: focusNode,
          keyboardType: keyboardType,
          textInputAction: TextInputAction.next,
          validator: validator,
          decoration: InputDecoration(
            hintText: hint,
            prefixIcon: prefixIcon,
          ),
          onFieldSubmitted: (_) {
            FocusScope.of(context).requestFocus(nextFocus);
          },
        ),
      ],
    );
  }
}

// ── Campo contraseña que ejecuta el login con Enter ───────────

class _EnterPasswordField extends StatefulWidget {
  final TextEditingController controller;
  final FocusNode focusNode;
  final VoidCallback onSubmit;
  final String label;
  final String? hint;
  final String? Function(String?)? validator;

  const _EnterPasswordField({
    required this.controller,
    required this.focusNode,
    required this.onSubmit,
    required this.label,
    this.hint,
    this.validator,
  });

  @override
  State<_EnterPasswordField> createState() => _EnterPasswordFieldState();
}

class _EnterPasswordFieldState extends State<_EnterPasswordField> {
  bool _obscure = true;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(widget.label,
            style: Theme.of(context)
                .textTheme
                .bodyMedium
                ?.copyWith(fontWeight: FontWeight.w500)),
        const SizedBox(height: 8),
        TextFormField(
          controller: widget.controller,
          focusNode: widget.focusNode,
          obscureText: _obscure,
          textInputAction: TextInputAction.done,
          validator: widget.validator,
          decoration: InputDecoration(
            hintText: widget.hint,
            prefixIcon: const Icon(Icons.lock_outline),
            suffixIcon: IconButton(
              icon: Icon(_obscure ? Icons.visibility_off : Icons.visibility),
              onPressed: () => setState(() => _obscure = !_obscure),
            ),
          ),
          // Presionar Enter = pulsar el botón de login
          onFieldSubmitted: (_) => widget.onSubmit(),
        ),
      ],
    );
  }
}