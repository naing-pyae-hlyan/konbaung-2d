import 'dart:convert';

import 'package:image_picker/image_picker.dart';

class FileUtils {
  static Future<XFile?> _pickImage(ImageSource imageSource) async {
    final picker = ImagePicker();
    final XFile? pickedFile = await picker.pickImage(
      source: imageSource,
      maxWidth: 1080,
      maxHeight: 1080,
      imageQuality: 25,
    );
    return pickedFile;
  }

  static Future<String?> convertedXFileToBase64(ImageSource source) async {
    final XFile? xFile = await _pickImage(source);
    if (xFile != null) {
      final bytes = await xFile.readAsBytes();
      return base64Encode(bytes);
    }
    return null;
  }
}
