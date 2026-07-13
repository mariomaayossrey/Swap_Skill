import 'package:flutter/material.dart';
import 'package:permission_handler/permission_handler.dart';

class PermissionDeniedDialog {
  static void show(BuildContext context, String permission) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Row(
          children: [Icon(Icons.perm_camera_mic, color: Colors.blue), SizedBox(width: 8), Text('Permission Required')],
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('To use your $permission, we need your permission.'),
            const SizedBox(height: 8),
            const Text('This helps you:'),
            const SizedBox(height: 4),
            const Row(children: [Icon(Icons.check_circle, size: 16, color: Colors.green), SizedBox(width: 4), Text('Take profile pictures')]),
            const Row(children: [Icon(Icons.check_circle, size: 16, color: Colors.green), SizedBox(width: 4), Text('Choose photos from gallery')]),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Not Now')),
          ElevatedButton(onPressed: () {
            Navigator.pop(context);
            openAppSettings();
          }, child: const Text('Open Settings')),
        ],
      ),
    );
  }
}