import 'dart:typed_data';

import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pawspot/features/reports/report_repository.dart';
import 'package:pawspot/features/reports/sighting_report.dart';

class ReportDetailScreen extends StatelessWidget {
  const ReportDetailScreen({
    required this.report,
    required this.repository,
    super.key,
  });

  final SightingReport report;
  final ReportRepository repository;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(title: const Text('Detalle del avistamiento')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 28),
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(22),
            child: SizedBox(
              height: 280,
              child: FutureBuilder<Uint8List?>(
                future: repository.loadPhoto(report.id),
                builder: (context, snapshot) {
                  if (snapshot.hasError) {
                    return const Center(
                      child: Text('No se pudo cargar la fotografía.'),
                    );
                  }
                  final bytes = snapshot.data;
                  if (bytes == null) {
                    return snapshot.connectionState == ConnectionState.waiting
                        ? const Center(child: CircularProgressIndicator())
                        : const Center(
                            child: Text('Fotografía no disponible.'),
                          );
                  }
                  return Image.memory(
                    bytes,
                    fit: BoxFit.cover,
                    errorBuilder: (_, _, _) =>
                        const Center(child: Text('Fotografía no disponible.')),
                  );
                },
              ),
            ),
          ),
          const SizedBox(height: 22),
          Text(report.petType.label, style: theme.textTheme.headlineMedium),
          const SizedBox(height: 14),
          _DetailLine(
            icon: Icons.schedule_rounded,
            text: DateFormat('dd/MM/yyyy, HH:mm').format(report.observedAt),
          ),
          const SizedBox(height: 10),
          _DetailLine(
            icon: Icons.location_on_outlined,
            text:
                '${report.latitude.toStringAsFixed(5)}, ${report.longitude.toStringAsFixed(5)}',
          ),
          const SizedBox(height: 24),
          Text('Descripción', style: theme.textTheme.titleMedium),
          const SizedBox(height: 8),
          Text(
            report.description.isEmpty
                ? 'Sin descripción adicional.'
                : report.description,
          ),
        ],
      ),
    );
  }
}

class _DetailLine extends StatelessWidget {
  const _DetailLine({required this.icon, required this.text});

  final IconData icon;
  final String text;

  @override
  Widget build(BuildContext context) => Row(
    children: [
      Icon(icon, size: 20),
      const SizedBox(width: 9),
      Expanded(child: Text(text)),
    ],
  );
}
