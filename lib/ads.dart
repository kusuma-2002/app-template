// Company: AppifyRetail.
// Author: Kiran
// Version: 1.0
// Date: 2024-11-10

// Description:
// This code sets up Google Mobile Ads in a Flutter app, including showing app open ads and displaying banner and native ads.
// It uses AdBannerWidget and NativeBannerWidget to load and show ads, or placeholders if ads fail.

// Modifications:

import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';
import 'constants/color_constants.dart';
import 'constants/string_constants.dart';
import 'utils/custom_logger.dart';

Future<void> initateAdEnable() async {
  await MobileAds.instance.initialize();
  final isShowOpenAd = Platform.isAndroid
      ? StringConstants.androidAppOpenAdUnitID.isNotEmpty
      : StringConstants.iOSAppOpenAdUnitID.isNotEmpty;
  if (isShowOpenAd) {
    showAppOpenAd();
  }
}

void showAppOpenAd() {
  final getAppOpenAdUnitId = Platform.isAndroid
      ? StringConstants.androidAppOpenAdUnitID
      : StringConstants.iOSAppOpenAdUnitID;

  try {
    AppOpenAd.load(
      adUnitId: getAppOpenAdUnitId,
      request: const AdRequest(),
      adLoadCallback: AppOpenAdLoadCallback(onAdLoaded: (ad) {
        ad.show();
      }, onAdFailedToLoad: (error) {
        CustomLogger.debug("error while ad failed loading --->");
        CustomLogger.debug(error.responseInfo);
        CustomLogger.debug(error.code);
        CustomLogger.debug(error.message);
        CustomLogger.debug(error);
      }),
    );
  } catch (e) {
    CustomLogger.error("error from the add open -->");
    CustomLogger.error(e);
  }
}

class AdBannerWidget extends StatefulWidget {
  const AdBannerWidget({super.key});

  @override
  State<AdBannerWidget> createState() => _AdBannerWidgetState();
}

class _AdBannerWidgetState extends State<AdBannerWidget> {
  BannerAd? _bannerAd;
  String get getBannerAdUnitId => Platform.isAndroid
      ? StringConstants.androidBannerAdUnitID
      : StringConstants.iOSBannerAdUnitID;
  AdSize get getBannerAdSize =>
      AdSize(width: 320.r.toInt(), height: 50.r.toInt());
  bool _bannerReady = false;

  void loadBannerAd() {
    if (getBannerAdUnitId.isEmpty) {
      return;
    }

    _bannerAd = BannerAd(
      adUnitId: getBannerAdUnitId,
      request: const AdRequest(),
      size: AdSize.banner,
      listener: BannerAdListener(
          onAdLoaded: (ad) {
            CustomLogger.debug('$ad loaded.');
            setState(() {
              _bannerReady = true;
            });
          },
          onAdFailedToLoad: (ad, err) {
            CustomLogger.debug('BannerAd failed to load: $err');
            setState(() {
              _bannerReady = false;
            });
            ad.dispose();
          },
          onAdOpened: (ad) => CustomLogger.debug("Ad opened"),
          onAdClosed: (ad) => CustomLogger.debug("Ad closed")),
    );
    _bannerAd?.load();
  }

  @override
  void initState() {
    loadBannerAd();
    super.initState();
  }

  @override
  void dispose() {
    _bannerAd?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: getBannerAdSize.width.toDouble(),
      height: getBannerAdSize.height.toDouble(),
      child: _bannerReady && _bannerAd != null
          ? AdWidget(ad: _bannerAd!)
          : const SizedBox(),
    );
  }
}

class NativeBannerWidget extends StatefulWidget {
  const NativeBannerWidget({super.key});

  @override
  State<NativeBannerWidget> createState() => _NativeBannerWidgetState();
}

class _NativeBannerWidgetState extends State<NativeBannerWidget> {
  NativeAd? _nativeAd;
  String get getNativeAdUnitId => Platform.isAndroid
      ? StringConstants.androidNativeAdUnitID
      : StringConstants.iOSNativeAdUnitAdUnitID;
  bool _bannerReady = false;

  void loadNativeBannerAd() {
    if (getNativeAdUnitId.isEmpty) {
      return;
    }

    CustomLogger.debug("loading native ads");
    _nativeAd = NativeAd(
        adUnitId: getNativeAdUnitId,
        nativeAdOptions: NativeAdOptions(
          videoOptions: VideoOptions(),
          adChoicesPlacement: AdChoicesPlacement.topRightCorner,
          mediaAspectRatio: MediaAspectRatio.landscape,
        ),
        listener: NativeAdListener(
          onAdLoaded: (ad) {
            CustomLogger.debug('$NativeAd loaded.');
            setState(() {
              _bannerReady = true;
            });
          },
          onAdFailedToLoad: (ad, error) {
            CustomLogger.debug('$NativeAd failed to load: $error');
            setState(() {
              _bannerReady = false;
            });
            ad.dispose();
          },
        ),
        request: const AdRequest(),
        nativeTemplateStyle: NativeTemplateStyle(
            templateType: TemplateType.small,
            mainBackgroundColor: Colors.transparent,
            cornerRadius: 10.r,
            callToActionTextStyle: NativeTemplateTextStyle(
                backgroundColor: ColorConstants.primaryColor,
                style: NativeTemplateFontStyle.monospace,
                size: 16.r),
            primaryTextStyle: NativeTemplateTextStyle(
                textColor: ColorConstants.primaryColor,
                style: NativeTemplateFontStyle.italic,
                size: 16.r)));
    _nativeAd?.load();
  }

  @override
  void initState() {
    loadNativeBannerAd();
    super.initState();
  }

  @override
  void dispose() {
    _nativeAd?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return SizedBox(
        height: 110.r,
        width: double.maxFinite,
        child: _bannerReady && _nativeAd != null
            ? Center(child: AdWidget(ad: _nativeAd!))
            : Container(
                height: 110.r,
                width: double.maxFinite,
                decoration: BoxDecoration(
                    color: Colors.black12,
                    borderRadius: BorderRadius.circular(15.r))));
  }
}
