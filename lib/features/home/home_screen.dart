import 'package:material_ui/material_ui.dart';
import 'package:pawspot/app/app_theme.dart';
import 'package:pawspot/features/auth/auth_service.dart';
import 'package:pawspot/features/preferences/preferences_repository.dart';
import 'package:pawspot/features/reports/report_card.dart';
import 'package:pawspot/features/reports/report_detail_screen.dart';
import 'package:pawspot/features/reports/report_repository.dart';
import 'package:pawspot/features/reports/sighting_report.dart';
import 'package:pawspot/shared/widgets/info_card.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({
    required this.onOpenMap,
    required this.user,
    required this.reports,
    required this.filter,
    super.key,
  });

  final VoidCallback onOpenMap;
  final AuthUser? user;
  final ReportRepository? reports;
  final PetFilter filter;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 18, 20, 28),
      children: [
        Text('Una comunidad que cuida', style: theme.textTheme.headlineMedium),
        const SizedBox(height: 8),
        Text(
          'Comparte avistamientos para ayudar a las mascotas a volver a casa.',
          style: theme.textTheme.bodyLarge,
        ),
        const SizedBox(height: 24),
        Card(
          color: AppTheme.sage,
          child: Padding(
            padding: const EdgeInsets.all(22),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Icon(
                  Icons.pets_rounded,
                  color: AppTheme.forest,
                  size: 42,
                ),
                const SizedBox(height: 15),
                Text(
                  'Cada avistamiento cuenta',
                  style: theme.textTheme.titleLarge,
                ),
                const SizedBox(height: 8),
                const Text('Explora los reportes publicados por la comunidad.'),
                const SizedBox(height: 18),
                FilledButton.icon(
                  onPressed: onOpenMap,
                  icon: const Icon(Icons.map_outlined),
                  label: const Text('Ir al mapa'),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 28),
        Text('Avistamientos recientes', style: theme.textTheme.titleLarge),
        const SizedBox(height: 5),
        Text('Filtro: ${filter.label}', style: theme.textTheme.bodySmall),
        const SizedBox(height: 12),
        if (reports == null)
          const InfoCard(
            icon: Icons.cloud_off_outlined,
            title: 'Configura Firebase',
            message:
                'Los reportes aparecerán cuando el proyecto esté conectado.',
          )
        else if (user == null)
          const InfoCard(
            icon: Icons.lock_outline_rounded,
            title: 'Inicia sesión para explorar',
            message: 'Los reportes de la comunidad solo están disponibles para usuarios autenticados.',
          )
        else
          StreamBuilder<List<SightingReport>>(
            stream: reports!.watchReports(),
            builder: (context, snapshot) {
              if (snapshot.hasError) {
                return const InfoCard(
                  icon: Icons.error_outline_rounded,
                  title: 'No se pudieron cargar los reportes',
                  message: 'Comprueba la conexión y las reglas de Firestore.',
                );
              }
              if (!snapshot.hasData) {
                return const Center(child: CircularProgressIndicator());
              }
              final visible = snapshot.data!
                  .where((report) => filter.includes(report.petType))
                  .toList();
              if (visible.isEmpty) {
                return const InfoCard(
                  icon: Icons.inbox_outlined,
                  title: 'Sin reportes para este filtro',
                  message: 'Cuando haya avistamientos, aparecerán aquí.',
                );
              }
              return Column(
                children: [
                  for (final report in visible) ...[
                    ReportCard(
                      key: ValueKey(report.id),
                      report: report,
                      repository: reports!,
                      onTap: () => Navigator.of(context).push(
                        MaterialPageRoute<void>(
                          builder: (_) => ReportDetailScreen(
                            report: report,
                            repository: reports!,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 8),
                  ],
                ],
              );
            },
          ),
      ],
    );
  }
}
