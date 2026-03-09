import 'package:image/image.dart' as img;
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('Image.fromBytes is tear-offable', () {
    expect(img.Image.fromBytes, isNotNull);
  });
}
