import 'dart:convert';
import 'dart:typed_data';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:pawspot/features/reports/report_repository.dart';
import 'package:pawspot/features/reports/sighting_report.dart';

class FirestoreReportRepository implements ReportRepository {
  FirestoreReportRepository(this._firestore);

  static const maxPhotoBytes = 500000;

  final FirebaseFirestore _firestore;

  CollectionReference<Map<String, dynamic>> get _reports =>
      _firestore.collection('reports');

  CollectionReference<Map<String, dynamic>> get _photos =>
      _firestore.collection('report_photos');

  @override
  Stream<List<SightingReport>> watchReports() => _reports
      .orderBy('observedAt', descending: true)
      .limit(100)
      .snapshots()
      .map((snapshot) => snapshot.docs.map(_fromDocument).toList());

  @override
  Stream<List<SightingReport>> watchMine(String ownerId) => _reports
      .where('ownerId', isEqualTo: ownerId)
      .limit(100)
      .snapshots()
      .map((snapshot) {
        final reports = snapshot.docs.map(_fromDocument).toList();
        reports.sort((a, b) => b.observedAt.compareTo(a.observedAt));
        return reports;
      });

  @override
  Future<Uint8List?> loadPhoto(String reportId) async {
    final document = await _photos.doc(reportId).get();
    final encoded = document.data()?['imageBase64'] as String?;
    return encoded == null ? null : base64Decode(encoded);
  }

  @override
  Future<String> create(ReportDraft draft) async {
    if (draft.photoBytes.isEmpty || draft.photoBytes.length > maxPhotoBytes) {
      throw StateError('La fotografía debe ocupar menos de 500 KB.');
    }
    final reportDocument = _reports.doc();
    final photoDocument = _photos.doc(reportDocument.id);
    final batch = _firestore.batch();

    batch.set(reportDocument, {
      'ownerId': draft.ownerId,
      'petType': draft.petType.firestoreValue,
      'description': draft.description.trim(),
      'latitude': draft.latitude,
      'longitude': draft.longitude,
      'observedAt': Timestamp.fromDate(draft.observedAt.toUtc()),
      'createdAt': FieldValue.serverTimestamp(),
      'photoId': reportDocument.id,
    });
    batch.set(photoDocument, {
      'ownerId': draft.ownerId,
      'imageBase64': base64Encode(draft.photoBytes),
    });

    await batch.commit();
    return reportDocument.id;
  }

  SightingReport _fromDocument(
    QueryDocumentSnapshot<Map<String, dynamic>> document,
  ) {
    final data = document.data();
    return SightingReport(
      id: document.id,
      ownerId: data['ownerId'] as String,
      petType: PetType.values.byName(data['petType'] as String),
      description: data['description'] as String,
      latitude: (data['latitude'] as num).toDouble(),
      longitude: (data['longitude'] as num).toDouble(),
      observedAt: (data['observedAt'] as Timestamp).toDate(),
    );
  }
}
