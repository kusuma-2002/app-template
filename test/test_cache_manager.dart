import 'dart:async';
import 'dart:io';

import 'package:file/local.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_cache_manager/flutter_cache_manager.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:path/path.dart';

Future<File> _downloadFile(String url, String filename) async {
  File file = File('test/assets/$filename');
  if (!file.existsSync()) {
    await file.create(recursive: true);
  } else {
    print("file exists skipping download");
    return file;
  }
  var httpClient = HttpClient();
  var request = await httpClient.getUrl(Uri.parse(url));
  var response = await request.close();
  var bytes = await consolidateHttpClientResponseBytes(response);
  await file.writeAsBytes(bytes);
  return file;
}

class MyCacheManager extends Mock implements CacheManager {
  final WidgetTester tester;

  MyCacheManager(this.tester);

  @override
  Stream<FileResponse> getFileStream(String url,
      {String? key,
      Map<String, String>? headers,
      bool withProgress = false}) async* {
    final uri = Uri.parse(url);
    final fileName = basename(uri.path);
    await _downloadFile(url, fileName);
    final file =
        const LocalFileSystem().currentDirectory.childFile('test/assets/$fileName');
    yield FileInfo(
      file,
      FileSource.Online,
      DateTime(2050),
      url,
    );
  }
}
