import 'dart:convert';
import 'dart:io';

import 'package:http/http.dart' as http;
import 'package:image_picker/image_picker.dart';
import 'package:share_plus/share_plus.dart';

class Imageservice {
  final ImagePicker picker = ImagePicker();

  // Pick image from camera or gallery
  Future<File?> images(ImageSource source) async {
    final XFile? picked = await picker.pickImage(source: source);
    if (picked == null) {
      return null;
    }
    return File(picked.path);
  }

  // Upload image to Cloudinary
  Future<String?> uploadImg(String filePath) async {
    final cloudName = "dc0ny45w9";
    final presetName = "qrimge";
    final url = "https://api.cloudinary.com/v1_1/$cloudName/image/upload";

    final request = http.MultipartRequest("POST", Uri.parse(url))
      ..fields['upload_preset'] = presetName
      ..files.add(await http.MultipartFile.fromPath('file', filePath));

    final response = await request.send();
    final body = await response.stream.bytesToString();

    if (response.statusCode == 200) {
      final data = jsonDecode(body);
      return data['secure_url'];
    } else {
      print("Failed to upload image: ${response.statusCode}");
      return null;
    }
  }

  // Share QR code image from URL
  Future<void> shareQRImage(String imageUrl) async {
    try {
      final response = await http.get(Uri.parse(imageUrl));
      if (response.statusCode == 200) {
        final bytes = response.bodyBytes;
        final tempDir = Directory.systemTemp;
        final file = await File('${tempDir.path}/qr_image.jpg').create();
        await file.writeAsBytes(bytes);

        await Share.shareXFiles(
          [XFile(file.path)],
          text: 'Scan this QR code!',
        );
      } else {
        print('Failed to download image: ${response.statusCode}');
      }
    } catch (e) {
      print('Error sharing QR image: $e');
    }
  }

  // Full flow: pick → upload → generate QR → share
  Future<void> pickUploadAndShareImage(ImageSource source) async {
    final file = await images(source);
    if (file == null) {
      print('No image selected.');
      return;
    }

    final uploadedUrl = await uploadImg(file.path);
    if (uploadedUrl == null) {
      print('Image upload failed.');
      return;
    }

    final qrCodeUrl =
        'https://api.qrserver.com/v1/create-qr-code/?size=300x300&data=$uploadedUrl';

    await shareQRImage(qrCodeUrl);
  }
}