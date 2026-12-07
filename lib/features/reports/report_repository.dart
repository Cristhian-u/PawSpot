import 'dart:typed_data';

import 'package:pawspot/features/reports/sighting_report.dart';

abstract class ReportRepository {
  Stream<List<SightingReport>> watchReports();

  Stream<List<SightingReport>> watchMine(String ownerId);

  Future<Uint8List?> loadPhoto(String reportId);

  Future<String> create(ReportDraft draft);
}
