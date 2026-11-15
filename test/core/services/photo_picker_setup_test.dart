import 'package:cleany/core/services/photo_picker_setup.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:image_picker_android/image_picker_android.dart';

void main() {
  test('Android uses the photo picker, which takes the limit', () {
    final android = ImagePickerAndroid();
    expect(android.useAndroidPhotoPicker, isFalse);
    usePhotoPickerOnAndroid(android);
    expect(android.useAndroidPhotoPicker, isTrue);
  });
}
