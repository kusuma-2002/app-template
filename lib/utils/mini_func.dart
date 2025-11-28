// Company: AppifyRetail.
// Author: Kiran
// Version: 1.0
// Date: 2024-11-18

// Description:
// This class helps with tasks like checking if a user input is valid, uploading images, formatting prices, sharing app links, and interacting with external APIs.
// It also manages app data and shows loading screens when needed.

// Modifications:

import 'dart:io';
import 'package:azblob/azblob.dart';
import 'package:device_info_plus/device_info_plus.dart';
import 'package:encrypt_shared_preferences/provider.dart';
import 'package:file_saver/file_saver.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:http/http.dart' show Client;
import 'package:intl/intl.dart';
import 'package:mime/mime.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:path_provider/path_provider.dart';
import 'package:reactive_forms/reactive_forms.dart';
import 'package:share_plus/share_plus.dart';
import 'package:upgrader/upgrader.dart';
// import 'package:shared_preferences/shared_preferences.dart';
import '../constants/api_constants.dart';
import '../constants/enum.dart';
import '../constants/num_constants.dart';
import '../constants/string_constants.dart';
import '../controller/main_page_controller.dart';
import '../controller/member_controller.dart';
import '../controller/product_controller.dart';
import '../controller/theme_controller.dart';
import '../helper/dependencies.dart';
import 'custom_logger.dart';
import '../data/repositories/mini_repo.dart';
import '../models/banner_model.dart';
import '../models/send_alert_model.dart';
import 'package:xml/xml.dart';

String? validatorEmailOrPhoneNo(String value) {
  final val = value.trim();
  // if(Platform.isAndroid){

  //     String emailPattern = r'^[\w-]+(?:\.[\w-]+)*@(?:[\w-]+\.)+[a-zA-Z]{2,7}$';
  //     RegExp regex = RegExp(emailPattern);
  //     if ((val.length == 10 && int.tryParse(val) != null) || (regex.hasMatch(val)) ) {
  //           return null;
  //       }
  //     return "Enter valid Email ID or phone Number";

  // }else{

  if ((val.length == 10 && int.tryParse(val) != null)) {
    return null;
  }
  return "Enter a valid Mobile Number";
  // }
}

bool isFormSameAsInitial(FormGroup form) {
  return form.rawValue.entries.every((entry) {
    final control = form.control(entry.key);
    return control.value == entry.value;
  });
}

String? validatePassword(String password, bool showHint) {
  const text = "Enter a valid Password";
  if (password.length < 8 || password.length > 16) {
    return showHint
        ? "Password length should be between 8 and 16 characters"
        : text;
  } else if (!password.contains(RegExp(r'[A-Z]'))) {
    return showHint
        ? "Password should have at least one uppercase character"
        : text;
  } else if (!password.contains(RegExp(r'[a-z]'))) {
    return showHint
        ? "Password should have at least one lowercase character"
        : text;
  } else if (!password.contains(RegExp(r'[0-9]'))) {
    return showHint ? "Password should have at least one digit" : text;
  } else if (!password.contains(RegExp(r'[!@#\$%^&]'))) {
    return showHint
        ? "Password should have at least one special character"
        : text;
  } else if (password.contains(' ')) {
    return showHint ? "Password should not contain spaces" : text;
  } else {
    return null;
  }
}

Color fromHex(String hexString) {
  final buffer = StringBuffer();
  if (hexString.length == 6 || hexString.length == 7) {
    buffer.write('ff');
  }
  buffer.write(hexString.replaceFirst('#', '').substring(0, 6));
  return Color(int.parse(buffer.toString(), radix: 16));
}

String getIpAdd() {
  final ip = StringConstants.ipAddress;
  CustomLogger.debug("IP ADDRESS ---> $ip");

  return ip;
}

String getAppName() {
  final appName = StringConstants.appName;
  if (appName.isEmpty) {
    PackageInfo.fromPlatform().then((info) {
      StringConstants.appName = info.appName;
    });
  }
  CustomLogger.debug("IP ADDRESS ---> $appName");

  return appName;
}

double getActualPrice(double amount) {
  if (amount / 1.05 >= 1000) {
    return (amount / 1.12).toPrecision(2);
  }
  return (amount / 1.05).toPrecision(2);
}

double getGstProPrice(double amount) {
  if (amount >= 1000) {
    return double.parse((amount + amount * 0.12).toStringAsFixed(2));
  }
  return double.parse((amount + amount * 0.5).toStringAsFixed(2));
}

Future<String> uploadImageToAzure(
    {required Uint8List content, required Function onError}) async {
  try {
    final storage = AzureStorage.parse(ApiConstants.azBlobUrl);
    final fileName = DateTime.now().millisecondsSinceEpoch;
    final mime = lookupMimeType('', headerBytes: content);
    final extension = extensionFromMime(mime!);

    CustomLogger.debug("file extension ---> $extension");

    await storage.putBlob('/${ApiConstants.azBlobContainer}/$fileName',
        bodyBytes: content, contentType: extension, type: BlobType.blockBlob);
    return "${ApiConstants.azBaseUrl}/$fileName";
  } on AzureStorageException catch (e) {
    // customSnackBar(
    //     title: "Something went wrong", message: e.message, error: true);
    onError(e.message);
    rethrow;
  } catch (err) {
    CustomLogger.error(err);
    // customSnackBar(
    //     title: "Something went wrong",  err.toString(), error: true);
    onError(err.toString());
    rethrow;
  }
}

// Future<void> getAzureImageFolders() async {

//     try{
//         final storage = AzureStorage.parse(ApiConstants.azBlobUrl);
//         final response = await storage.getBlob('/${ApiConstants.azBlobContainer}/${ApiConstants.banners}/') ;
//         print(response.request);
//       //https://appifystorage.blob.core.windows.net/appifystoragecontainer/Banners/VL-Banners-1.jpg
//       final responseBody = await response.stream.bytesToString();
//             print("responseBody :  $responseBody");

//     // Parse the XML response
//       final document = XmlDocument.parse(responseBody);
//       print("document :  $document");
//     // Extract blob names (image names in this case)
//     final blobNames = document.findAllElements('Name').map((element) => element.text).toList();
//     print("blobNames :  $blobNames");

//     // If you need the full URL of each image, you can construct it using the blob name
//     final List<String> imageUrls = blobNames.map((name) => '${ApiConstants.azBaseUrl}/${ApiConstants.azBlobContainer}/${ApiConstants.banners}/$name').toList();

//     print(imageUrls);

//     } on AzureStorageException catch(e){
//         print(e);
//         customSnackBar(title: "Something went wrong", message: e.message, error: true);
//         rethrow;
//     }catch(err){
//         print(err);
//         customSnackBar(title: "Something went wrong", message: err.toString(), error: true);
//         rethrow;
//     }
//   }

Future<void> getAzureImages({Client? client}) async {
  final ProductController productController = Get.find();

  final defaultBanners =
      await getAzureImageFolders(ApiConstants.defaultBanners, client: client);
  // final vendorBanners = await getAzureImageFolders(
  //     NumConstants.vendorID.toString(),
  //     client: client);

  CustomLogger.info("image urlS -->");
  CustomLogger.debug(defaultBanners);

  productController.bannerUrls.addAll(defaultBanners
      .sublist(0, 4 - productController.bannerUrls.length)
      .map((e) {
    return BannerClickModel(imageName: e, bannerType: ClickType.none);
  }));
}

Future<List<String>> getAzureImageFolders(String folderName,
    {Client? client}) async {
  List<String> banners = [];

  try {
    final Uri uri = Uri.parse(
        '${ApiConstants.azBaseUrl}?restype=container&comp=list&prefix=$folderName');
    final response =
        client != null ? await client.get(uri) : await Client().get(uri);
    if (response.statusCode == 200) {
      final responseBody = response.body;
      final document =
          XmlDocument.parse(responseBody); //  Parse the XML response
      final blobNames = document
          .findAllElements('Blob')
          .map((element) => element.findElements('Name').single.text)
          .toList(); // Extract blob names (image names in this case)
      banners = blobNames
          .map((name) => '${ApiConstants.azBaseUrl}/$name')
          .toList(); //  Construct full URLs
    } else {
      CustomLogger.debug('Error fetching blobs: ${response.body}');
    }
  } catch (e) {
    CustomLogger.error('An error occurred: $e');
  }

  return banners;
}

Future<bool> deleteBlob(
    {required String img, required Function onError,Function? onSuccess}) async {
  try {
    CustomLogger.info("deleted image url --->");
    CustomLogger.debug(img);
    CustomLogger.info("image url --->");

    final storage = AzureStorage.parse(ApiConstants.azBlobUrl);

    CustomLogger.info("config data : --->");
    CustomLogger.debug(storage.config);

    final response = await storage.deleteBlob(
        "${ApiConstants.azBlobContainer}${img.split(ApiConstants.azBaseUrl)[1]}");

    CustomLogger.debug(response);

    CustomLogger.debug(response.request);

    CustomLogger.debug(response.stream);

    CustomLogger.debug(response.statusCode);

    CustomLogger.debug(response.headers);
     if (onSuccess != null) {
      onSuccess();
    }

    return true;
  } on AzureStorageException catch (e) {
    CustomLogger.error("<---- error from Azure Storage Exception ---> $e");

    // customSnackBar(
    //     title: "Something went wrong", message: e.message, error: true);
    onError(e.message);
    rethrow;
  } catch (err) {
    CustomLogger.error("<---- error from az blob ---> $err");
    // customSnackBar(
    //     title: "Something went wrong", message: err.toString(), error: true);
    onError(err.toString());
    rethrow;
  }
}

Future<String?> getFileUpload(
    {required dynamic img, required Function onError,Function? onSuccess}) async {
  if (img is Uint8List) {
    CustomLogger.info("entered insdied");
    return await uploadImageToAzure(content: img, onError: onError);
    
  }
  return null;
}

Future<int> getMemberId() async {
  final MemberController memberController = Get.find();
  // if (memberController.userId == 0) {
  //   final EncryptedSharedPreferencesAsync prefs = Get.find();
  //   final user = await prefs.getString(StringConstants.member);
  //   if (user != null && user.isNotEmpty) {
  //     final member = MemberModel.fromJson(jsonDecode(user));
  //     memberController.userId = member.userId;
  //   }
  // }
  return memberController.member?.userId ?? 0;
}

Future<File?> urlToFile(
    {required String imageUrl, required Function onError}) async {
  try {
    CustomLogger.info("<<< image url >>");

    CustomLogger.debug(imageUrl);

    if (imageUrl.isEmpty) {
      return null;
    }

    if (!imageUrl.contains(ApiConstants.azBaseUrl)) {
      imageUrl = "${ApiConstants.azBaseUrl}/$imageUrl";
    }

    final fileName = imageUrl.split("/").last;
    Directory tempDir = await getTemporaryDirectory();
    String tempPath = tempDir.path;
    File file = File('$tempPath/$fileName');
    final response = await Client().get(Uri.parse(imageUrl));
    await file.writeAsBytes(response.bodyBytes);
    return file;
  } catch (e) {
    onError(e.toString());
    // customSnackBar(
    //   title: "Something Went wrong",
    //   message: e.toString(),
    //   error: true,
    // );
    return null;
  }
}

String indValue(double value) {
  final formatter = NumberFormat('#,##,##0.00', 'en_IN');
  return formatter.format(value);
}

String doubleToWords(double value) {
  final List<String> units = [
    '',
    'One',
    'Two',
    'Three',
    'Four',
    'Five',
    'Six',
    'Seven',
    'Eight',
    'Nine'
  ];

  final List<String> teens = [
    'Ten',
    'Eleven',
    'Twelve',
    'Thirteen',
    'Fourteen',
    'Fifteen',
    'Sixteen',
    'Seventeen',
    'Eighteen',
    'Nineteen'
  ];

  final List<String> tens = [
    '',
    '',
    'Twenty',
    'Thirty',
    'Forty',
    'Fifty',
    'Sixty',
    'Seventy',
    'Eighty',
    'Ninety'
  ];

  String convertLessThanThousand(int num, bool includeAnd) {
    if (num == 0) {
      return '';
    } else if (num < 10) {
      return units[num];
    } else if (num < 20) {
      return teens[num - 10];
    } else if (num < 100) {
      return '${tens[num ~/ 10]} ${units[num % 10]}'.trim();
    } else {
      if (num % 100 == 0) {
        return '${units[num ~/ 100]} Hundred';
      } else {
        return '${units[num ~/ 100]} Hundred and ${convertLessThanThousand(num % 100, false)}';
      }
    }
  }

  String convertToWords(int num) {
    if (num == 0) {
      return '';
    }

    String words = '';
    if (num >= 100000) {
      words += '${convertLessThanThousand(num ~/ 100000, true)} Lakh';
      num %= 100000;
      if (num > 0) words += ' and ';
    }
    if (num >= 1000) {
      words += '${convertLessThanThousand(num ~/ 1000, true)} Thousand';
      num %= 1000;
      if (num > 0) words += ' and ';
    }
    if (num > 0) {
      words += convertLessThanThousand(num, true);
    }
    return words;
  }

  if (value == 0) {
    return 'Rupees Zero only';
  }

  final String numString = value.toStringAsFixed(2);
  final List<String> parts = numString.split('.');
  final int rupeesPart = int.parse(parts[0]);
  final int paisePart = int.parse(parts[1]);

  String rupeesWords = 'Rupees ${convertToWords(rupeesPart)}';

  if (paisePart > 0) {
    rupeesWords += ' and ${convertLessThanThousand(paisePart, false)} paise';
  }

  return '$rupeesWords only';
}

String getIndRupee(double val) =>
    NumberFormat.currency(locale: 'en_IN', symbol: '\u20B9').format(val);

Future shareApp({required Function onError}) async {
  try {
    await Share.share(
        "Upgrade your shopping vibe! Download now for an elevated experience !!!.\n\nAndroid App : https://play.google.com/store/apps/details?id=${StringConstants.bundleID} \n\nIos App : https://apps.apple.com/in/app/id${NumConstants.appID}");
  } catch (e) {
    CustomLogger.error(e);
    onError(e.toString());
  }
}

double getDiscountAmt(
    {required int discountType,
    required double discountValue,
    required double actualAmount}) {
  double discAmount = 0;
  if (discountType == NumConstants.disAmountType) {
    discAmount = actualAmount - discountValue;
  } else if (discountType == NumConstants.disPercentType) {
    discAmount = actualAmount * (1 - discountValue / 100);
  }

  return discAmount > 0 ? discAmount : actualAmount;
}

String getDiscPercent(
    {required double actualPrice, required double discountAmount}) {
  return ((discountAmount / actualPrice) * 100).toStringAsPrecision(2);
}

String getTwoFractionalVal(double val) {
  if (val.truncate() == val) {
    return val.truncate().toString();
  } else {
    return val.toStringAsFixed(2);
  }
}

Future<void> sendAlertFn(
    {required ThirdPartyServices service,
    required String module,
    int orderId = 0}) async {
  try {
    final miniRepository = MiniRepository();
    final MemberController memberController = Get.find();
    final MainPageController mainPageController = Get.find();
    await miniRepository.sendAlert(
        alertInfo: SendAlertModel(
            service: service.name,
            memberID: memberController.member?.userId ?? 0,
            memberTyoe: NumConstants.memberType,
            orderID: orderId,
            appVersion: mainPageController.getAppVersion,
            appName: StringConstants.appName),
        module: module);
  } catch (e) {
    CustomLogger.error(e);
  }
}

OrderTypes getOrderStatus(String status) {
  if (status == StringConstants.currentStausGRP) {
    return OrderTypes.Current;
  } else if (status == StringConstants.completedStatusGRP) {
    return OrderTypes.Completed;
  } else if (status == StringConstants.cancelledStausGRP) {
    return OrderTypes.Cancelled;
  } else if (status == StringConstants.returnedStausGRP) {
    return OrderTypes.Returned;
  } else if (status == StringConstants.declinedStausGRP) {
    return OrderTypes.Declined;
  } else {
    return OrderTypes.Others;
  }
}

Future<void> downloadFile(
    {required File file,
    required String name,
    required Function onSuccess,
    required Function onError}) async {
  try {
    final response = await FileSaver.instance.saveAs(
        name: name,
        file: file,
        fileExtension: file.path.split('.').last.toLowerCase(),
        mimeType: MimeType.pdf);

    CustomLogger.debug({response});

    if (response != null) {
      onSuccess("File has been saved at $response");
    }
  } catch (e) {
    CustomLogger.error(e);
    onError(e.toString());
  }
}

String formatExactDouble(double value) {
  String formattedValue = value.toString();
  if (formattedValue.contains('.')) {
    formattedValue = formattedValue.replaceFirst(RegExp(r'\.?0+$'), '');
  }

  return formattedValue;
}

Future<String?> getAuthToken() async {
  final EncryptedSharedPreferencesAsync prefs = Get.find();
  String? token = await prefs.getString(StringConstants.appifyToken);
  CustomLogger.debug("🔄 Retrieved Token from Storage: $token");
  if (token == null || token.isEmpty) {
    return null;
  }
  return token;
}

Future<String?> getDeviceId() async {
  DeviceInfoPlugin deviceInfo = DeviceInfoPlugin();
  try {
    if (Platform.isAndroid) {
      AndroidDeviceInfo androidInfo = await deviceInfo.androidInfo;
      return androidInfo.id; // Unique Android Device ID
    } else if (Platform.isIOS) {
      IosDeviceInfo iosInfo = await deviceInfo.iosInfo;
      return iosInfo.identifierForVendor; // Unique iOS Device ID
    }
  } catch (e) {
    print("Error getting device ID: $e");
  }

  return null;
}

String getCategoryName(String breadcrumb) {
  String catName = "";
  final catNameList = breadcrumb.split(">>").toList();
  if (catNameList.length >= 3) {
    catName = "${catNameList[1]} > ${catNameList[2]}";
  } else {
    catName = catNameList.last;
  }
  return catName;
}


String getFeaturedCategoryName(String breadcrumb) {
  final parts = breadcrumb.split('>>');
  if (parts.length > 3) {
    return "${parts[0]}>>${parts[1]}>>${parts[2]}";
  }
  return breadcrumb;
}

Widget pageInitalization() {
  final ThemeController controller = Get.find();
  return UpgradeAlert(
    upgrader: Upgrader(
        showLater: false,
        showIgnore: false,
        dialogStyle: (kIsWeb || Platform.isAndroid)
            ? UpgradeDialogStyle.material
            : UpgradeDialogStyle.cupertino),
    child:  FutureBuilder(
            future: getUserPrefInitializer(),
            builder: (context, snapshot) {
              if (snapshot.connectionState == ConnectionState.waiting) {
                return Center(
    child:

        (kIsWeb || Platform.isAndroid)
            ? CircularProgressIndicator(
                color: Colors.black,
                strokeWidth: 4.r,
              )
            : CupertinoActivityIndicator(
                radius: 14.r,
                color: Colors.black,
              ),
  );
              }
              print("<<<<< running initialization >>>>>>");
              return controller.getTemplateWidget();
            }),
  );
}