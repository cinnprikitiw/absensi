import 'dart:typed_data';
import 'package:flutter/material.dart';

import '../screens/camera_capture_screen.dart';

class CameraService {
  static Future<Uint8List?> ambilSelfie(BuildContext context) async {
    try {
      final Uint8List? hasil = await Navigator.push<Uint8List?>(
        context,
        MaterialPageRoute(builder: (_) => const CameraCaptureScreen()),
      );

      return hasil;
    } catch (e) {
      print("Error Camera: $e");
      return null;
    }
  }
}