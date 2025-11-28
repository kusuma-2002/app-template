// Company: AppifyRetail.
// Author: Kiran
// Version: 1.0
// Date: 2024-11-18

// Description:
// This screen initializes the Flutter app, sets up necessary dependencies, and handles network connection checks.
// It manages app lifecycle events and ensures the app runs smoothly, even with no internet connection, by showing appropriate pages.

// Modifications:

import 'dart:async';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:internet_connection_checker_plus/internet_connection_checker_plus.dart';
import 'package:new_big_boss/firebase_options.dart';
import 'package:new_big_boss/utils/routes.dart';
import 'constants/bool_constants.dart';
import 'constants/string_constants.dart';
import 'controller/network_controller.dart';
import 'controller/theme_controller.dart';
import 'utils/custom_logger.dart';
import 'helper/dependencies.dart';
import 'package:flutter_native_splash/flutter_native_splash.dart';
import 'utils/mini_func.dart';



void main() async {
  CustomLogger.debug("STARTED  --> ${DateTime.now()}");
  runZonedGuarded<Future<void>>(() async {
    WidgetsBinding widgetsBinding = WidgetsFlutterBinding.ensureInitialized();
    await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
    BoolConstants.showAds = appFlavor == StringConstants.adEnable ? true : false;
    CustomLogger.debug( "CHECK ADS ENALE STATUS : ${BoolConstants.showAds}  appflavor :$appFlavor  --->");
    FlutterNativeSplash.preserve(widgetsBinding: widgetsBinding);
    await SystemChrome.setPreferredOrientations([DeviceOrientation.portraitUp]);
    await ScreenUtil.ensureScreenSize();
    await initDependencies();
    final NetworkController networkController = Get.find();
    final ThemeController themeController = Get.find();
    await  themeController.initTheme();
    networkController.noIntFromBeg =
        !(await InternetConnection().hasInternetAccess);
    if (!networkController.noIntFromBeg) {
      await appInitializer();
    }

    // await themeController.updateTheme(dummyThemeResponse);
 
    runApp(const MyApp());
  }, (error, stack) {
    CustomLogger.info("<<< from firebase crashlytics>>");
    CustomLogger.error(error);
    CustomLogger.error(stack);
    CustomLogger.info("<<< from firebase crashlytics>>");
    // FirebaseCrashlytics.instance.recordError(error, stack);
  });
}

class MyApp extends StatefulWidget {
  const MyApp({super.key});

  @override
  State<MyApp> createState() => _MyAppState();
}

class _MyAppState extends State<MyApp> with WidgetsBindingObserver {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    // if (state == AppLifecycleState.resumed) {

    CustomLogger.debug(Get.currentRoute);
    if (Get.currentRoute == Routes.noInternetPage) {
      checkIntStatus();
    }
    // }
  }

  Future<void> checkIntStatus() async {
    try {
      final NetworkController networkController = Get.find();
      final hasIntAccess = await InternetConnection().hasInternetAccess;

      CustomLogger.debug(Get.currentRoute);
      if (hasIntAccess) {
        networkController.activeConnectionFn();
      }
    } catch (e) {
      CustomLogger.error(e);
    }
  }

  // @override
  // Widget build(BuildContext context) {
  //   final NetworkController networkController = Get.find();

  //   SystemChrome.setSystemUIOverlayStyle(const SystemUiOverlayStyle(
  //       statusBarColor: Colors.transparent,
  //       statusBarIconBrightness: Brightness.dark));
  //   return ScreenUtilInit(
  //     designSize: const Size(360, 800),
  //     minTextAdapt: true,
  //     splitScreenMode: true,
  //     builder: (_, child) {
  //       FlutterNativeSplash.remove();
  //       return GetMaterialApp(
  //         initialRoute: networkController.noIntFromBeg
  //             ? Routes.noInternetPage
  //             : Routes.splashPage,
  //         builder: (context, child) {
  //           CustomLogger.info("checking context initalized ---->");
  //           ScreenUtil.init(context);
  //           return MediaQuery(
  //               data: MediaQuery.of(context)
  //                   .copyWith(textScaler: const TextScaler.linear(1)),
  //               child: child!);
  //         },
  //         title: StringConstants.appName,
  //         debugShowCheckedModeBanner: false,
  //         themeMode: ThemeMode.system,
  //         // theme: ThemeData(
  //         //     useMaterial3: false,
  //         //     appBarTheme: AppBarTheme(
  //         //         systemOverlayStyle: SystemUiOverlayStyle.dark,
  //         //         backgroundColor: Colors.transparent,
  //         //         elevation: 0,
  //         //         iconTheme: IconThemeData(
  //         //             color: ColorConstants.isDark
  //         //                 ? ColorConstants.primaryColor
  //         //                 : Colors.black)),
  //         //     scaffoldBackgroundColor: Colors.transparent,
  //         //     textTheme: GoogleFonts.blinkerTextTheme(
  //         //         Theme.of(context).textTheme.apply(
  //         //               bodyColor: ColorConstants.isDark
  //         //                   ? ColorConstants.primaryColor
  //         //                   : null,
  //         //             ))),
  //         getPages: routesList,
  //         theme: UAppTheme.lightTheme,
  //         darkTheme: UAppTheme.darkTheme,
  //         home: pageInitalization(),
  //       );
  //     },
  //   );
  // }

    @override
  Widget build(BuildContext context) {
        final NetworkController networkController = Get.find();
        final ThemeController themeController = Get.find();
        print(">>>>> selected template is :::: ${themeController.globalTemplate}");

    SystemChrome.setSystemUIOverlayStyle(const SystemUiOverlayStyle(
        statusBarColor: Colors.transparent,
        statusBarIconBrightness: Brightness.dark));
    return ScreenUtilInit(
      designSize: const Size(360, 800),
      minTextAdapt: true,
      splitScreenMode: true,
      builder: (_, child) {
        FlutterNativeSplash.remove();
        return GetMaterialApp(
          debugShowCheckedModeBanner: false,
          initialRoute: networkController.noIntFromBeg ? Routes.noInternetPage : Routes.splashPage,
          title: StringConstants.appName,
           builder: (context, child) {
              CustomLogger.info("checking context initalized ---->");
              ScreenUtil.init(context);
              return MediaQuery(
                  data: MediaQuery.of(context)
                      .copyWith(textScaler: const TextScaler.linear(1)),
                  child: child!);
            },
          theme:  themeController.getLightTheme(),
          darkTheme:  themeController.getDarkTheme(),
          themeMode: ThemeMode.system,
          getPages: themeController.getTemplateRoutes(),
          home: pageInitalization(),
        );
    
      },
    );
  }



}
