import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:image/image.dart' as img;
import 'package:pawspot/features/reports/photo_preparation.dart';

void main() {
  test('reduce una foto grande y la vuelve a codificar como JPEG', () async {
    final original = img.Image(width: 1200, height: 600);
    img.fill(original, color: img.ColorRgb8(80, 150, 100));

    final prepared = await preparePhoto(
      Uint8List.fromList(img.encodePng(original)),
    );

    expect(prepared, isNotNull);
    expect(prepared!.take(2), [0xff, 0xd8]);
    final decoded = img.decodeJpg(prepared);
    expect(decoded, isNotNull);
    expect(decoded!.width, 800);
    expect(decoded.height, 400);
  });
}
