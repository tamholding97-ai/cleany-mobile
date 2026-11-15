import 'package:image_picker_android/image_picker_android.dart';
import 'package:image_picker_platform_interface/image_picker_platform_interface.dart';

/// Android: the system photo picker, the one that takes the gallery's
/// `limit` (the photos left of 4). The plugin's default (the old picker)
/// let any number be chosen (QA A9).
void usePhotoPickerOnAndroid([ImagePickerPlatform? platform]) {
  final p = platform ?? ImagePickerPlatform.instance;
  if (p is ImagePickerAndroid) p.useAndroidPhotoPicker = true;
}
