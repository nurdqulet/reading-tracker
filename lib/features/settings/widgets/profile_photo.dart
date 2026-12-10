import 'dart:async';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:path_provider/path_provider.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:provider/provider.dart';

import '../settings_model.dart';

/// The profile photo: gallery, or camera behind a permission asked at the
/// tap. Saved into Documents; its path goes to settings.
class ProfilePhoto extends StatelessWidget {
  const ProfilePhoto({super.key});

  Future<void> _takePhoto(BuildContext context) async {
    final messenger = ScaffoldMessenger.of(context);
    final status = await Permission.camera.request();
    if (!context.mounted) return;
    switch (status) {
      case PermissionStatus.granted || PermissionStatus.limited:
        await _pick(context, ImageSource.camera);
      case PermissionStatus.denied:
        messenger.showSnackBar(
          const SnackBar(
            content: Text(
              'The camera is needed for a photo. '
              'You can still choose one from the gallery.',
            ),
          ),
        );
      case PermissionStatus.permanentlyDenied:
        await _askSettings(context);
      case PermissionStatus.restricted || PermissionStatus.provisional:
        messenger.showSnackBar(
          const SnackBar(content: Text('The camera is restricted here.')),
        );
    }
  }

  Future<void> _askSettings(BuildContext context) async {
    final open = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Camera is off'),
        content: const Text(
          'Allow the camera in the app settings to take '
          'a profile photo.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: const Text('Not now'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(ctx).pop(true),
            child: const Text('Open settings'),
          ),
        ],
      ),
    );
    if (open ?? false) await openAppSettings();
  }

  Future<void> _pick(BuildContext context, ImageSource source) async {
    final settings = context.read<SettingsModel>();
    final picked = await ImagePicker().pickImage(
      source: source,
      maxWidth: 1024,
      imageQuality: 85,
    );
    if (picked == null) return; // Cancel
    final dir = await getApplicationDocumentsDirectory();
    // a new name each time, so the image cache never shows the old photo
    final name = 'photo_${DateTime.now().millisecondsSinceEpoch}.jpg';
    final saved = await File(picked.path).copy('${dir.path}/$name');
    final old = settings.photoPath;
    await settings.setPhotoPath(saved.path);
    if (old != null) {
      try {
        await File(old).delete(); // the previous photo is not needed
      } on FileSystemException {
        // already gone: nothing to do
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final path = context.select((SettingsModel s) => s.photoPath);
    final file = path == null ? null : File(path);
    final exists = file != null && file.existsSync();
    return ListTile(
      leading: CircleAvatar(
        radius: 28,
        backgroundImage: exists ? FileImage(file) : null,
        child: exists ? null : const Icon(Icons.person),
      ),
      title: const Text('Profile photo'),
      subtitle: Wrap(
        spacing: 8,
        children: [
          TextButton.icon(
            onPressed: () => unawaited(_pick(context, ImageSource.gallery)),
            icon: const Icon(Icons.photo_library),
            label: const Text('Gallery'),
          ),
          TextButton.icon(
            onPressed: () => unawaited(_takePhoto(context)),
            icon: const Icon(Icons.photo_camera),
            label: const Text('Camera'),
          ),
        ],
      ),
    );
  }
}
