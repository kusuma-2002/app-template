// import 'dart:io';
// import 'package:flutter/material.dart';
// import 'package:flutter_screenutil/flutter_screenutil.dart';
// import 'package:get/get.dart';
// import 'package:google_mobile_ads/google_mobile_ads.dart';
// import '../constants/color_constants.dart';
// import '../constants/string_constants.dart';

// class AdMobController extends GetxController implements GetxService {
  
//   String get getNativeAdUnitId => Platform.isAndroid ? StringConstants.androidNativeAdUnitID  : StringConstants.iOSNativeAdUnitAdUnitID;

//   NativeAd? _nativeAd;
//   BannerAd? _bannerAd;

//   BannerAd? get getBannerAd => _bannerAd;
//   NativeAd? get getNativeAd => _nativeAd;


//   void loadNativeBannerAd() {

//       if(_nativeAd != null){
//          return;
//       }

//     _nativeAd = NativeAd(
//         adUnitId: getNativeAdUnitId,
//         listener: NativeAdListener(
//           onAdLoaded: (ad) {
//             debugPrint('$NativeAd loaded.');
//           },
//           onAdFailedToLoad: (ad, error) {
//             debugPrint('$NativeAd failed to load: $error');
//             ad.dispose();
//           },
//         ),
//         request: const AdRequest(),
//         nativeTemplateStyle: NativeTemplateStyle(
//             templateType: TemplateType.small,
//             mainBackgroundColor: Colors.transparent,
//             cornerRadius: 10.r,
//             callToActionTextStyle: NativeTemplateTextStyle(
//                 backgroundColor: ColorConstants.primaryColor,
//                 style: NativeTemplateFontStyle.monospace,
//                 size: 16.0),
//             primaryTextStyle: NativeTemplateTextStyle(
//                 textColor: ColorConstants.primaryColor,
//                 // backgroundColor: Colors.cyan,
//                 style: NativeTemplateFontStyle.italic,
//                 size: 16.0)
//               ))
//       ..load();
//       Future.delayed(const Duration(seconds: 2) , () => update() );

//   }





// }