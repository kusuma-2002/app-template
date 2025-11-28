/// Company: AppifyRetail.
/// Author: Kusuma
/// Version: 1.0
/// Date: 2024-11-05
///
/// Description:

/// The `PdfApi` class handles saving and sharing PDF files, with methods to save documents and open files for sharing.

/// Modifications:
///
///

import 'dart:io';
import 'package:path_provider/path_provider.dart';
import 'package:pdf/widgets.dart';
import 'package:share_plus/share_plus.dart';
import 'mini_func.dart';

class PdfApi {
  static Future<File> saveDocument({
    required String name,
    required Document pdf,
  }) async {
    final bytes = await pdf.save();
    Directory? directory;

    if (Platform.isIOS) {
      directory = await getApplicationDocumentsDirectory();
    } else {
      directory = await getExternalStorageDirectory();
    }
    final file = File('${directory!.absolute.path}/$name');

    await file.writeAsBytes(bytes);
    print(file.path);

    return file;
  }

  // static Future openFile(File file, String fileName) async {
  //   //  var status = await Permission.storage.request();
  //   // print("<<<<<<<<<  permission status   >>>>>>");
  //   // print(status);
  //   // print("<<<<<<<<<  permission status   >>>>>>");
  //   // if(status == PermissionStatus.denied){
  //   //     await openAppSettings();
  //   // }

  //   // if(status){

  //   // }
  //   await Share.shareXFiles([XFile(file.path)]);

  //   // Get.to(() => PDFViewerPage(file: file));
  // }

  static Future openFile({required  file , required String fileName , required Function onError ,required Function onSuccess}) async {
     await downloadFile(file: file , name: fileName ,onError: onError,onSuccess:onSuccess );
     Future.delayed(const Duration(milliseconds: 300) , () => Share.shareXFiles([XFile(file.path)]));
   }
}


