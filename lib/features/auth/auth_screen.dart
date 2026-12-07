import 'package:material_ui/material_ui.dart';
import 'package:pawspot/features/auth/auth_service.dart';

enum AuthMode { signIn, register }

class AuthScreen extends StatefulWidget {
  const AuthScreen({
    required this.authService,
    required this.initialMode,
    super.key,
  });

  final AuthService authService;
  final AuthMode initialMode;

  @override
  State<AuthScreen> createState() => _AuthScreenState();
}

class _AuthScreenState extends State<AuthScreen> {
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _confirmController = TextEditingController();

  late AuthMode _mode = widget.initialMode;
  bool _busy = false;
  String? _error;

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    _confirmController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() {
      _busy = true;
      _error = null;
    });

    try {
      final email = _emailController.text.trim();
      final password = _passwordController.text;
      if (_mode == AuthMode.register) {
        await widget.authService.register(email: email, password: password);
      } else {
        await widget.authService.signIn(email: email, password: password);
      }
      if (mounted) Navigator.of(context).pop();
    } on AuthFailure catch (error) {
      if (mounted) setState(() => _error = error.message);
    } catch (_) {
      if (mounted) {
        setState(() => _error = 'Ocurrió un error. Inténtalo otra vez.');
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final isRegistering = _mode == AuthMode.register;
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: Text(isRegistering ? 'Crear cuenta' : 'Iniciar sesión'),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 24, 20, 32),
        children: [
          Icon(Icons.pets_rounded, size: 50, color: theme.colorScheme.primary),
          const SizedBox(height: 18),
          Text(
            isRegistering ? 'Únete a PawSpot' : 'Qué bueno verte de nuevo',
            style: theme.textTheme.headlineMedium,
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 8),
          Text(
            isRegistering
                ? 'Crea tu cuenta para compartir avistamientos.'
                : 'Ingresa para consultar tu perfil y tus reportes.',
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 28),
          Form(
            key: _formKey,
            child: Column(
              children: [
                TextFormField(
                  key: const Key('auth_email'),
                  controller: _emailController,
                  enabled: !_busy,
                  keyboardType: TextInputType.emailAddress,
                  textInputAction: TextInputAction.next,
                  autofillHints: const [AutofillHints.email],
                  autocorrect: false,
                  decoration: const InputDecoration(
                    labelText: 'Correo electrónico',
                    prefixIcon: Icon(Icons.mail_outline_rounded),
                  ),
                  validator: (value) {
                    final email = value?.trim() ?? '';
                    final pattern = RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$');
                    return pattern.hasMatch(email)
                        ? null
                        : 'Ingresa un correo válido.';
                  },
                ),
                const SizedBox(height: 14),
                TextFormField(
                  key: const Key('auth_password'),
                  controller: _passwordController,
                  enabled: !_busy,
                  obscureText: true,
                  textInputAction: isRegistering
                      ? TextInputAction.next
                      : TextInputAction.done,
                  autofillHints: [
                    isRegistering
                        ? AutofillHints.newPassword
                        : AutofillHints.password,
                  ],
                  decoration: const InputDecoration(
                    labelText: 'Contraseña',
                    prefixIcon: Icon(Icons.lock_outline_rounded),
                  ),
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return 'Ingresa tu contraseña.';
                    }
                    if (isRegistering && value.length < 6) {
                      return 'Usa al menos 6 caracteres.';
                    }
                    return null;
                  },
                ),
                if (isRegistering) ...[
                  const SizedBox(height: 14),
                  TextFormField(
                    key: const Key('auth_confirm_password'),
                    controller: _confirmController,
                    enabled: !_busy,
                    obscureText: true,
                    textInputAction: TextInputAction.done,
                    decoration: const InputDecoration(
                      labelText: 'Confirmar contraseña',
                      prefixIcon: Icon(Icons.lock_reset_rounded),
                    ),
                    validator: (value) => value == _passwordController.text
                        ? null
                        : 'Las contraseñas no coinciden.',
                  ),
                ],
                if (_error != null) ...[
                  const SizedBox(height: 16),
                  Text(
                    _error!,
                    key: const Key('auth_error'),
                    style: TextStyle(color: theme.colorScheme.error),
                    textAlign: TextAlign.center,
                  ),
                ],
                const SizedBox(height: 22),
                SizedBox(
                  width: double.infinity,
                  child: FilledButton(
                    key: const Key('auth_submit'),
                    onPressed: _busy ? null : _submit,
                    child: Text(
                      isRegistering ? 'Crear cuenta' : 'Iniciar sesión',
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          TextButton(
            onPressed: _busy
                ? null
                : () => setState(() {
                    _mode = isRegistering ? AuthMode.signIn : AuthMode.register;
                    _error = null;
                    _formKey.currentState?.reset();
                  }),
            child: Text(
              isRegistering
                  ? '¿Ya tienes cuenta? Inicia sesión'
                  : '¿No tienes cuenta? Regístrate',
            ),
          ),
        ],
      ),
    );
  }
}
