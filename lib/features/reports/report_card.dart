import 'dart:typed_data';

import 'package:material_ui/material_ui.dart';
import 'package:intl/intl.dart';
import 'package:pawspot/features/reports/report_repository.dart';
import 'package:pawspot/features/reports/sighting_report.dart';

class ReportCard extends StatefulWidget {
  const ReportCard({
    required this.report,
    required this.repository,
    required this.onTap,
    super.key,
  });

  final SightingReport report;
  final ReportRepository repository;
  final VoidCallback onTap;

  @override
  State<ReportCard> createState() => _ReportCardState();
}

class _ReportCardState extends State<ReportCard> {
  late Future<Uint8List?> _photo;

  @override
  void initState() {
    super.initState();
    _photo = widget.repository.loadPhoto(widget.report.id);
  }

  @override
  void didUpdateWidget(covariant ReportCard oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.report.id != widget.report.id ||
        oldWidget.repository != widget.repository) {
      _photo = widget.repository.loadPhoto(widget.report.id);
    }
  }

  @override
  Widget build(BuildContext context) {
    final report = widget.report;
    final theme = Theme.of(context);

    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: widget.onTap,
        child: Row(
          children: [
            SizedBox(
              width: 104,
              height: 114,
              child: FutureBuilder<Uint8List?>(
                future: _photo,
                builder: (context, snapshot) {
                  final bytes = snapshot.data;
                  return bytes == null
                      ? ColoredBox(
                          color: theme.colorScheme.primaryContainer,
                          child: const Icon(Icons.pets_rounded, size: 36),
                        )
                      : Image.memory(
                          bytes,
                          fit: BoxFit.cover,
                          errorBuilder: (_, _, _) =>
                              const Icon(Icons.broken_image_outlined),
                        );
                },
              ),
            ),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.all(14),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      report.petType.label,
                      style: theme.textTheme.titleMedium,
                    ),
                    const SizedBox(height: 6),
                    Text(
                      DateFormat('dd/MM/yyyy  HH:mm').format(report.observedAt),
                      style: theme.textTheme.bodySmall,
                    ),
                    const SizedBox(height: 6),
                    Text(
                      report.description.isEmpty
                          ? 'Sin descripción adicional'
                          : report.description,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ),
            ),
            const Padding(
              padding: EdgeInsets.only(right: 8),
              child: Icon(Icons.chevron_right_rounded),
            ),
          ],
        ),
      ),
    );
  }
}
