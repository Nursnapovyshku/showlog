import 'dart:async';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:provider/provider.dart';

import '../../../core/storage/photo_store.dart';
import '../../../core/widgets/confirm_dialog.dart';
import '../providers/account_notifier.dart';
import '../providers/settings_notifier.dart';

/// Profile photo from the camera (R31). The permission is requested at the
/// tap, every status is handled, permanentlyDenied → our dialog → settings.
class ProfilePhotoTile extends StatefulWidget {
  const ProfilePhotoTile({super.key});

  @override
  State<ProfilePhotoTile> createState() => _ProfilePhotoTileState();
}

class _ProfilePhotoTileState extends State<ProfilePhotoTile> {
  bool _busy = false;

  Future<void> _takePhoto() async {
    setState(() => _busy = true);
    try {
      final status = await Permission.camera.request();
      if (!mounted) return;
      // Exhaustive: a new PermissionStatus would not compile here.
      switch (status) {
        case PermissionStatus.granted:
        case PermissionStatus.limited:
        case PermissionStatus.provisional:
          await _pickAndSave();
        case PermissionStatus.denied:
          _snack('Camera permission is needed to take a profile photo.');
        case PermissionStatus.restricted:
          _snack('The camera is restricted on this device.');
        case PermissionStatus.permanentlyDenied:
          await _offerSettings();
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _pickAndSave() async {
    final picked = await ImagePicker().pickImage(
      source: ImageSource.camera,
      maxWidth: 800,
    );
    if (picked == null) return; // the user pressed Cancel
    // Out of the picker's temporary file into the documents dir (R32).
    final path = await const PhotoStore().savePermanent(picked.path);
    if (!mounted) return;
    await context.read<SettingsNotifier>().setPhotoPath(path);
  }

  Future<void> _offerSettings() async {
    final open = await ConfirmDialog.show(
      context,
      title: 'Camera access is off',
      message: 'Allow the camera for ShowLog in the system settings.',
      confirmLabel: 'Open settings',
    );
    if (open) await openAppSettings();
  }

  void _snack(String text) =>
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(text)));

  @override
  Widget build(BuildContext context) {
    final photoPath = context.watch<SettingsNotifier>().photoPath;
    final session = context.watch<AccountNotifier>().session;
    final hasPhoto = photoPath != null && File(photoPath).existsSync();
    return ListTile(
      leading: CircleAvatar(
        radius: 28,
        backgroundImage: hasPhoto ? FileImage(File(photoPath)) : null,
        child: hasPhoto ? null : const Icon(Icons.person),
      ),
      title: Text(session?.displayName ?? 'Viewer'),
      subtitle: Text(session?.email ?? ''),
      trailing: IconButton(
        tooltip: 'Take a profile photo',
        onPressed: _busy ? null : () => unawaited(_takePhoto()),
        icon: _busy
            ? const SizedBox.square(
                dimension: 20,
                child: CircularProgressIndicator(strokeWidth: 2),
              )
            : const Icon(Icons.photo_camera),
      ),
    );
  }
}
