// Company: AppifyRetail.
// Author: Kiran
// Version: 1.0
// Date: 2024-11-10

// Description:
// The MediaUtils class helps you select and crop images from your gallery or camera.
// It also ensures the image size is within the allowed limit before returning it.

// Modifications:


import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:image_cropper/image_cropper.dart';
import 'package:image_picker/image_picker.dart';
import 'package:new_big_boss/templates/gold/widgets/cutom_snackbar.dart';

import 'package:permission_handler/permission_handler.dart';

import '../constants/color_constants.dart';
import 'custom_logger.dart';

class MediaUtils {
  static Future<Uint8List?> cropImage(File imageFile, bool isRect, bool isPNG,
      bool isWider, BuildContext context) async {
    try {
      final croppedImage = await ImageCropper().cropImage(
          sourcePath: imageFile.path,
          aspectRatio: isWider
              ? const CropAspectRatio(ratioX: 16, ratioY: 9)
              : isRect
                  ? const CropAspectRatio(ratioX: 375, ratioY: 465)
                  : const CropAspectRatio(ratioX: 1, ratioY: 1),
          // aspectRatioPresets: [ CropAspectRatioPreset.ratio16x9] ,
          compressQuality: isPNG ? 30 : 50,
          compressFormat:
              isPNG ? ImageCompressFormat.png : ImageCompressFormat.jpg,
          uiSettings: [
            AndroidUiSettings(
                statusBarColor: ColorConstants.primaryColor,
                toolbarColor: ColorConstants.primaryColor,
                toolbarWidgetColor: Colors.white,
                toolbarTitle: "Edit Image"),
            WebUiSettings(
              context: context,
              // zoomable: true,
              // zoomOnWheel: true,
              // cropBoxResizable: true,
              // cropBoxMovable: true,
              // minContainerHeight: min(0.6.sw.toInt(), 400),
              // minContainerWidth: min(0.6.sw.toInt(), 400),
              // size: CropperSize(
              //     height: min(0.6.sw.toInt(), 300),
              //     width: min(0.6.sw.toInt(), 300)),
            ),
          ]);

      if (croppedImage != null) {
        final imageBytes = await croppedImage.readAsBytes();
        final fileSize = imageBytes.length / 1024;

        CustomLogger.debug(fileSize);
        if (isPNG) {
          if (fileSize > 1024) {
            // customSnackBar(
            //     title: "Invalid Size",
            //     message: "Image size should be less than 1MB",
            //     error: true);
            // TODO : STILL HAS BASE IMPORTS
            overlaySnackBar(
                message: "Image size should be less than 1MB", error: true);
            return null;
          }
        } else {
          if (fileSize > 500) {
            // customSnackBar(
            //     title: "Invalid Size",
            //     message: "Image size should be less than 500kb",
            //     error: true);
            overlaySnackBar(
                message: "Image size should be less than 500kb", error: true);
            return null;
          }
        }

        return imageBytes;
      } else {
        return null;
      }
    } catch (e) {
      CustomLogger.error(e);
      return null;
    }
  }

  static Future<Uint8List?> pickMedia(
      {required bool isGallery,
      required BuildContext context,
      bool isRect = false,
      bool isPNG = false,
      bool iswider = false}) async {
    try {
      final source = isGallery ? ImageSource.gallery : ImageSource.camera;
      final pickedFile = await ImagePicker().pickImage(source: source);

      if (pickedFile == null) return null;

      final file = File(pickedFile.path);
      final bytes = await pickedFile.readAsBytes();
      int fileSizeInBytes = bytes.length;
      double fileSizeInKb = fileSizeInBytes / 1024.0;

      CustomLogger.debug(fileSizeInKb);

      return await cropImage(file, isRect, isPNG, iswider, context);
    } on PlatformException catch (e) {
      CustomLogger.error(e);
      if (e.code == "camera_access_denied") {
        Permission.camera.request().then((value) {
          CustomLogger.debug(value);
        });
      }

      CustomLogger.error(e);
      return null;
    } catch (e) {
      CustomLogger.error(e);
      return null;
    } 
  }
}
