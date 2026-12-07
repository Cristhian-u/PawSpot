import 'dart:typed_data';

import 'package:image_picker/image_picker.dart';
import 'package:pawspot/features/reports/firestore_report_repository.dart';
import 'package:pawspot/features/reports/photo_preparation.dart';

class PhotoFailure implements Exception {
  const PhotoFailure(this.message);

  final String message;
}

abstract class PhotoSelectionService {
  Future<Uint8List?> pick(ImageSource source);
}

class DevicePhotoSelectionService implements PhotoSelectionService {
  DevicePhotoSelectionService() : _picker = ImagePicker();

  final ImagePicker _picker;

  @override
  Future<Uint8List?> pick(ImageSource source) async {
    final selected = await _picker.pickImage(
      source: source,
      maxWidth: 1600,
      maxHeight: 1600,
      imageQuality: 85,
      requestFullMetadata: false,
    );
    if (selected == null) return null;

    try {
      final photo = await preparePhoto(await selected.readAsBytes());
      if (photo == null) {
        throw const PhotoFailure('El formato de esta imagen no es compatible.');
      }
      if (photo.length > FirestoreReportRepository.maxPhotoBytes) {
        throw const PhotoFailure(
          'La foto es muy grande. Prueba con otra imagen.',
        );
      }
      return photo;
    } on PhotoFailure {
      rethrow;
    } catch (_) {
      throw const PhotoFailure('No se pudo preparar la fotografía.');
    }
  }
}
