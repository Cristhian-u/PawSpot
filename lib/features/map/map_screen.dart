import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pawspot/features/auth/auth_service.dart';
import 'package:pawspot/features/preferences/preferences_repository.dart';
import 'package:pawspot/features/reports/report_detail_screen.dart';
import 'package:pawspot/features/reports/report_repository.dart';
import 'package:pawspot/features/reports/sighting_report.dart';
import 'package:pawspot/shared/widgets/info_card.dart';
import 'package:url_launcher/url_launcher.dart';

class MapScreen extends StatelessWidget {
  const MapScreen({
    required this.active,
    required this.user,
    required this.reports,
    required this.filter,
    super.key,
  });

  final bool active;
  final AuthUser? user;
  final ReportRepository? reports;
  final PetFilter filter;

  @override
  Widget build(BuildContext context) {
    if (!active) return const SizedBox.shrink();
    final theme = Theme.of(context);

    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 18, 20, 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Mapa de avistamientos', style: theme.textTheme.headlineMedium),
          const SizedBox(height: 8),
          Text('Filtro: ${filter.label}'),
          const SizedBox(height: 18),
          Expanded(child: _mapContent(context)),
        ],
      ),
    );
  }

  Widget _mapContent(BuildContext context) {
    if (reports == null) {
      return _message(
        const InfoCard(
          icon: Icons.cloud_off_outlined,
          title: 'Mapa sin datos todavía',
          message: 'Conecta Firebase para consultar ubicaciones reales.',
        ),
      );
    }
    if (user == null) {
      return _message(
        const InfoCard(
          icon: Icons.lock_outline_rounded,
          title: 'Inicia sesión para ver el mapa',
          message: 'Los marcadores muestran los reportes de la comunidad.',
        ),
      );
    }

    return StreamBuilder<List<SightingReport>>(
      stream: reports!.watchReports(),
      builder: (context, snapshot) {
        if (snapshot.hasError) {
          return _message(
            const InfoCard(
              icon: Icons.error_outline_rounded,
              title: 'No se pudo cargar el mapa',
              message: 'Comprueba la conexión y las reglas de Firestore.',
            ),
          );
        }
        if (!snapshot.hasData) {
          return const Center(child: CircularProgressIndicator());
        }
        final visible = snapshot.data!
            .where((report) => filter.includes(report.petType))
            .toList();
        if (visible.isEmpty) {
          return _message(
            const InfoCard(
              icon: Icons.map_outlined,
              title: 'Sin marcadores para este filtro',
              message: 'Publica un avistamiento para verlo en el mapa.',
            ),
          );
        }

        final first = visible.first;
        return ClipRRect(
          borderRadius: BorderRadius.circular(22),
          child: FlutterMap(
            key: ValueKey(first.id),
            options: MapOptions(
              initialCenter: LatLng(first.latitude, first.longitude),
              initialZoom: 12,
              maxZoom: 18,
            ),
            children: [
              TileLayer(
                urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                userAgentPackageName:
                    'PawSpot/0.1.0 (+https://github.com/Cristhian-u/PawSpot)',
              ),
              MarkerLayer(
                markers: [
                  for (final report in visible)
                    Marker(
                      point: LatLng(report.latitude, report.longitude),
                      width: 54,
                      height: 54,
                      child: IconButton.filled(
                        tooltip: 'Ver reporte de ${report.petType.label}',
                        icon: const Icon(Icons.pets_rounded),
                        onPressed: () => Navigator.of(context).push(
                          MaterialPageRoute<void>(
                            builder: (_) => ReportDetailScreen(
                              report: report,
                              repository: reports!,
                            ),
                          ),
                        ),
                      ),
                    ),
                ],
              ),
              SimpleAttributionLayer.singleLink(
                text: '© OpenStreetMap contributors',
                onTap: () => launchUrl(
                  Uri.parse('https://www.openstreetmap.org/copyright'),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _message(Widget child) => Align(
    alignment: Alignment.topCenter,
    child: SizedBox(width: double.infinity, child: child),
  );
}
