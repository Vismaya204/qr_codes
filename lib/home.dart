import 'dart:io';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:qr_codes/service.dart';
import 'package:flutter/services.dart';
import 'package:qr_flutter/qr_flutter.dart';

class Home extends StatefulWidget {
  const Home({super.key});

  @override
  State<Home> createState() => _HomeState();
}

class _HomeState extends State<Home> {
  bool isloading = false;
  String qr = "";
  File? image;
  Future<void> Pickandupload(ImageSource source) async {
    setState(() {
      isloading = true;
    });
    Imageservice imgservice = Imageservice();
    try {
      final picked = await imgservice.images(source);
      if (picked == null) {
        return;
      }
      image = picked;
      final String? url = await imgservice.uploadImg(image!.path);
      if (url != null) {
        if (!mounted) return;
        setState(() {
          qr = url;
        });
      } else {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('Upload failed. Please try again.')),
          );
        }
      }
    } catch (e) {
      print('Upload error: $e');
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text('Error uploading image.')));
      }
    } finally {
      if (mounted) {
        setState(() {
          isloading = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Padding(
        padding: const EdgeInsets.all(8.0),
        child: Column(mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                CircleAvatar(
                  radius: 30,
                  child: IconButton(
                    onPressed: () {
                      Pickandupload(ImageSource.gallery);
                    },
                    icon: Icon(Icons.photo, color: Colors.blue),
                  ),
                ),
                SizedBox(width: 20),
                CircleAvatar(
                  radius: 30,
                  child: IconButton(
                    onPressed: () {
                      Pickandupload(ImageSource.camera);
                    },
                    icon: Icon(Icons.camera_alt, color: Colors.black),
                  ),
                ),
              ],
            ),
            isloading
                ? CircularProgressIndicator()
                : qr.isNotEmpty
                ? Column(
                    children: [
                      GestureDetector(
                        onTap: () async {
                          await Clipboard.setData(ClipboardData(text: qr));
                          if (mounted) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                content: Text('QR text copied to clipboard'),
                              ),
                            );
                          }
                        },
                        child: QrImageView(data: qr, size: 200),
                      ),
                      SizedBox(height: 8),
                      SelectableText(qr),
                    ],
                  )
                : image != null
                ? Image(image: FileImage(image!), height: 300, width: 300)
                : Text("No Image Selected"),
            CircleAvatar(
              radius: 30,
              child: IconButton(
                onPressed: () {
                  if (qr.isNotEmpty) {
                    Imageservice().shareQRImage(
                      'https://api.qrserver.com/v1/create-qr-code/?size=300x300&data=$qr',
                    );
                  } else {
                    if (mounted) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(content: Text('No QR code to share')),
                      );
                    }
                  }
                },
                icon: Icon(Icons.share),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
