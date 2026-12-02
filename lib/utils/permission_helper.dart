import 'package:flutter/material.dart';
import 'package:permission_handler/permission_handler.dart';

class PermissionHelper {
  static Future<bool> camera(BuildContext context) async {
    var status = await Permission.camera.status;
    if (status.isGranted) return true;

    status = await Permission.camera.request();
    if (status.isGranted) return true;

    if (status.isPermanentlyDenied && context.mounted) {
      _dialog(context, 'Kamera');
    }
    return false;
  }

  static Future<bool> photos(BuildContext context) async {
    // Android 13+ 
    var status = await Permission.photos.status;
    if (status.isGranted || status.isLimited) return true;

    status = await Permission.photos.request();
    if (status.isGranted || status.isLimited) return true;

    // Android 12 ke bawah
    var storage = await Permission.storage.status;
    if (storage.isGranted) return true;

    storage = await Permission.storage.request();
    if (storage.isGranted) return true;

    if ((status.isPermanentlyDenied || storage.isPermanentlyDenied) &&
        context.mounted) {
      _dialog(context, 'Galeri / Foto');
    }
    return false;
  }

  static void _dialog(BuildContext context, String name) {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Izin ditolak'),
        content: Text(
          'Aktifkan izin $name di Pengaturan agar bisa memilih / mengambil foto.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Batal'),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              openAppSettings();
            },
            child: const Text('Pengaturan'),
          ),
        ],
      ),
    );
  }
}