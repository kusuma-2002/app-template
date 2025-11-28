/// Company: AppifyRetail.
/// Author: Kusuma
/// Version: 1.0
/// Date: 2024-11-18
///
/// Description:

/// The `PDFViewerPage` is a Flutter widget that displays a PDF file.
///  It includes an app bar with a custom back button and a share button.
/// The page uses `PDFView` to render the PDF and `Share` functionality to share the file.

/// Modifications:
///
///

import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_pdfview/flutter_pdfview.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:share_plus/share_plus.dart';

import '../../../../../utils/custom_logger.dart';
import '../../../widgets/mini_widgets.dart';

class PDFViewerPage extends StatelessWidget {
  final File file;
  const PDFViewerPage({super.key, required this.file});

  @override
  Widget build(BuildContext context) {
    // final name = basename(widget.file.path);
    return Scaffold(
      resizeToAvoidBottomInset: false,
      backgroundColor: Colors.white,
      appBar: AppBar(
        leading: customBackButton(context),
        title: Text(
          file.path.split("/").last.split(".pdf")[0],
          style: Theme.of(context).textTheme.bodyLarge,
        ),
        actions: [
          Semantics(
            identifier: "btn_share_file",
            child: GestureDetector(
                onTap: () async {
                  try {
                    await Share.shareXFiles([XFile(file.path)]);
                  } catch (e) {
                    CustomLogger.error(e);
                  }
                },
                child:
                    SvgPicture.asset("lib/assets/icons/minimalist/Share.svg")),
          )
        ],
      ),
      body: PDFView(
        nightMode: false,
        filePath: file.path,
      ),
    );
  }
}
