import 'package:flutter_test/flutter_test.dart';
import 'dart:ui' as ui;
import 'package:image/image.dart' as img;

void main() {
  test('convert ui.image to img.image', () async {
    final recorder = ui.PictureRecorder();
    final canvas = ui.Canvas(recorder);
    canvas.drawRect(const ui.Rect.fromLTWH(0, 0, 10, 10), ui.Paint());
    final picture = recorder.endRecording();
    final imgUi = await picture.toImage(10, 10);
    final byteData = await imgUi.toByteData(format: ui.ImageByteFormat.rawRgba);

    final b = byteData!.buffer.asUint8List();
    final image = img.Image.fromBytes(
      width: 10,
      height: 10,
      bytes: b.buffer,
      numChannels: 4,
    );
    expect(image.width, 10);
  });
}
