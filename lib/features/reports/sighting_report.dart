import 'dart:typed_data';

enum PetType { dog, cat }

extension PetTypeLabel on PetType {
  String get label => this == PetType.dog ? 'Perro' : 'Gato';

  String get firestoreValue => name;
}

class SightingReport {
  const SightingReport({
    required this.id,
    required this.ownerId,
    required this.petType,
    required this.description,
    required this.latitude,
    required this.longitude,
    required this.observedAt,
  });

  final String id;
  final String ownerId;
  final PetType petType;
  final String description;
  final double latitude;
  final double longitude;
  final DateTime observedAt;
}

class ReportDraft {
  const ReportDraft({
    required this.ownerId,
    required this.petType,
    required this.description,
    required this.latitude,
    required this.longitude,
    required this.observedAt,
    required this.photoBytes,
  });

  final String ownerId;
  final PetType petType;
  final String description;
  final double latitude;
  final double longitude;
  final DateTime observedAt;
  final Uint8List photoBytes;
}
