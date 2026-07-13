import 'dart:convert';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:image_cropper/image_cropper.dart';
import '../../../core/constants/colors.dart';
import '../Dialogs/error_dialog.dart';
import '../Dialogs/image_picker_dialog.dart';
import '../Dialogs/permission_denied_dialog.dart';


class ProfileImageHandler {
  XFile? selectedImage;
  String? profileImageBase64;
  bool isImageLoading = false;
  final ImagePicker _imagePicker = ImagePicker();

  ImageProvider? getImageProvider() {
    if (selectedImage != null) {
      return FileImage(File(selectedImage!.path));
    } else if (profileImageBase64 != null && profileImageBase64!.isNotEmpty) {
      try {
        return MemoryImage(base64Decode(profileImageBase64!));
      } catch (e) {
        return null;
      }
    }
    return null;
  }

  Future<String?> convertImageToBase64(String imagePath) async {
    try {
      final file = File(imagePath);
      if (!await file.exists()) return null;
      final bytes = await file.readAsBytes();
      return base64Encode(bytes);
    } catch (e) {
      return null;
    }
  }

  Future<void> pickImage(ImageSource source, BuildContext context, VoidCallback onImageChanged) async {
    XFile? pickedImage;
    try {
      isImageLoading = true;
      if (context.mounted) onImageChanged();

      final status = source == ImageSource.camera
          ? await Permission.camera.request()
          : await Permission.photos.request();

      if (!status.isGranted) {
        PermissionDeniedDialog.show(context, source == ImageSource.camera ? 'Camera' : 'Gallery');
        isImageLoading = false;
        if (context.mounted) onImageChanged();
        return;
      }

      pickedImage = await _imagePicker.pickImage(
        source: source,
        maxWidth: 1080,
        maxHeight: 1080,
        imageQuality: 85,
      );

      if (pickedImage != null) {
        final croppedFile = await ImageCropper().cropImage(
          sourcePath: pickedImage.path,
          aspectRatio: const CropAspectRatio(ratioX: 1, ratioY: 1),
          compressQuality: 85,
          uiSettings: [
            AndroidUiSettings(
              toolbarTitle: 'Crop Image',
              toolbarColor: AppColors.primaryColor,
              toolbarWidgetColor: Colors.white,
              initAspectRatio: CropAspectRatioPreset.original,
              lockAspectRatio: false,
            ),
            IOSUiSettings(title: 'Crop Image'),
          ],
        );

        if (croppedFile != null) {
          selectedImage = XFile(croppedFile.path);
          profileImageBase64 = null;
        } else {
          selectedImage = pickedImage;
          profileImageBase64 = null;
        }
      }
    } catch (e) {
      if (pickedImage != null) {
        selectedImage = pickedImage;
        profileImageBase64 = null;
      }
      ErrorDialog.show(context, 'Failed to Pick Image', e.toString());
    } finally {
      isImageLoading = false;
      if (context.mounted) onImageChanged();
    }
  }

  void showImagePickerDialog(BuildContext context) {
    ImagePickerDialog.show(
      context: context,
      onCameraTap: () => pickImage(ImageSource.camera, context, () {}),
      onGalleryTap: () => pickImage(ImageSource.gallery, context, () {}),
    );
  }

  void dispose() {
    // Clean up if needed
  }
}