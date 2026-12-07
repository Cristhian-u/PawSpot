import 'package:material_ui/material_ui.dart';
import 'package:pawspot/features/auth/auth_screen.dart';
import 'package:pawspot/features/auth/auth_service.dart';
import 'package:pawspot/features/preferences/preferences_repository.dart';
import 'package:pawspot/features/reports/report_card.dart';
import 'package:pawspot/features/reports/report_detail_screen.dart';
import 'package:pawspot/features/reports/report_repository.dart';
import 'package:pawspot/features/reports/sighting_report.dart';
import 'package:pawspot/shared/widgets/info_card.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({
    this.authService,
    this.reports,
    this.filter = PetFilter.all,
    this.onFilterChanged,
    this.setupMessage,
    super.key,
  });

  final AuthService? authService;
  final ReportRepository? reports;
  final PetFilter filter;
  final ValueChanged<PetFilter>? onFilterChanged;
  final String? setupMessage;

  void _openAuth(BuildContext context, AuthService service, AuthMode mode) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => AuthScreen(authService: service, initialMode: mode),
      ),
    );
  }

  Future<void> _signOut(BuildContext context, AuthService service) async {
    try {
      await service.signOut();
    } on AuthFailure catch (error) {
      if (context.mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text(error.message)));
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final service = authService;
    if (service == null) return _content(context, null, null);

    return StreamBuilder<AuthUser?>(
      stream: service.authStateChanges,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        }
        if (snapshot.hasError) {
          return _content(context, null, 'No se pudo consultar la sesión.');
        }
        return _content(context, snapshot.data, null);
      },
    );
  }

  Widget _content(BuildContext context, AuthUser? user, String? streamError) {
    final theme = Theme.of(context);
    final service = authService;

    return ListView(
      key: const Key('profile_list'),
      padding: const EdgeInsets.fromLTRB(20, 18, 20, 28),
      children: [
        Text('Tu perfil', style: theme.textTheme.headlineMedium),
        const SizedBox(height: 20),
        if (user != null) ...[
          InfoCard(
            icon: Icons.person_rounded,
            title: 'Sesión iniciada',
            message: user.email ?? 'Cuenta de PawSpot',
          ),
          const SizedBox(height: 12),
          OutlinedButton.icon(
            onPressed: service == null
                ? null
                : () => _signOut(context, service),
            icon: const Icon(Icons.logout_rounded),
            label: const Text('Cerrar sesión'),
          ),
        ] else ...[
          InfoCard(
            icon: Icons.person_outline_rounded,
            title: 'Aún no hay una sesión activa',
            message:
                streamError ??
                setupMessage ??
                'Regístrate o inicia sesión para guardar tus avistamientos.',
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: OutlinedButton(
                  onPressed: service == null
                      ? null
                      : () => _openAuth(context, service, AuthMode.register),
                  child: const Text('Registrarse'),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: FilledButton(
                  onPressed: service == null
                      ? null
                      : () => _openAuth(context, service, AuthMode.signIn),
                  child: const Text('Iniciar sesión'),
                ),
              ),
            ],
          ),
        ],
        const SizedBox(height: 28),
        Text('Mis reportes', style: theme.textTheme.titleLarge),
        const SizedBox(height: 12),
        _history(context, user),
        const SizedBox(height: 26),
        Text('Preferencias', style: theme.textTheme.titleLarge),
        const SizedBox(height: 12),
        DropdownButtonFormField<PetFilter>(
          key: ValueKey(filter),
          initialValue: filter,
          decoration: const InputDecoration(
            labelText: 'Mostrar en Inicio y Mapa',
            prefixIcon: Icon(Icons.tune_rounded),
          ),
          items: [
            for (final option in PetFilter.values)
              DropdownMenuItem(value: option, child: Text(option.label)),
          ],
          onChanged: onFilterChanged == null
              ? null
              : (value) {
                  if (value != null) onFilterChanged!(value);
                },
        ),
      ],
    );
  }

  Widget _history(BuildContext context, AuthUser? user) {
    final repository = reports;
    if (user == null || repository == null) {
      return const InfoCard(
        icon: Icons.history_rounded,
        title: 'Sin historial todavía',
        message:
            'Tus avistamientos aparecerán aquí al iniciar sesión y publicar.',
      );
    }

    return StreamBuilder<List<SightingReport>>(
      stream: repository.watchMine(user.id),
      builder: (context, snapshot) {
        if (snapshot.hasError) {
          return const InfoCard(
            icon: Icons.error_outline_rounded,
            title: 'No se pudo cargar el historial',
            message: 'Comprueba la conexión y las reglas de Firestore.',
          );
        }
        if (!snapshot.hasData) {
          return const Center(child: CircularProgressIndicator());
        }
        if (snapshot.data!.isEmpty) {
          return const InfoCard(
            icon: Icons.history_rounded,
            title: 'Aún no publicaste reportes',
            message: 'Tus avistamientos aparecerán aquí.',
          );
        }
        return Column(
          children: [
            for (final report in snapshot.data!) ...[
              ReportCard(
                key: ValueKey(report.id),
                report: report,
                repository: repository,
                onTap: () => Navigator.of(context).push(
                  MaterialPageRoute<void>(
                    builder: (_) => ReportDetailScreen(
                      report: report,
                      repository: repository,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 8),
            ],
          ],
        );
      },
    );
  }
}
