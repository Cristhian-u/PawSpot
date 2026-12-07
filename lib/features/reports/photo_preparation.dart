import 'package:flutter/foundation.dart';
import 'package:image/image.dart' as img;

/// Reduce la foto y la vuelve a codificar sin metadatos del archivo original.
Future<Uint8List?> preparePhoto(Uint8List source) =>
    compute(_preparePhotoInIsolate, source);

Uint8List? _preparePhotoInIsolate(Uint8List source) {
  final decoded = img.decodeImage(source);
  if (decoded == null) return null;

  final longestSide = decoded.width > decoded.height
      ? decoded.width
      : decoded.height;
  final resized = longestSide > 800
      ? decoded.width >= decoded.height
            ? img.copyResize(decoded, width: 800)
            : img.copyResize(decoded, height: 800)
      : decoded;

  // Una imagen nueva conserva solo los píxeles; no copia EXIF ni GPS de la foto.
  final clean = img.Image(width: resized.width, height: resized.height);
  img.fill(clean, color: img.ColorRgb8(255, 255, 255));
  img.compositeImage(clean, resized);
  return Uint8List.fromList(img.encodeJpg(clean, quality: 60));
}
