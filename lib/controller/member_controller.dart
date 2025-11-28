// Company: AppifyRetail.
// Author: Kiran
// Version: 1.0
// Date: 2024-11-18

// Description:
// The MemberController handles user-related tasks like updating profile information, managing authentication, and logging out.
// It also handles storing and retrieving member data, sending OTPs, and managing app settings.

// Modifications:

import 'dart:convert';
// import 'dart:ui';
import 'package:encrypt_shared_preferences/provider.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:jwt_decoder/jwt_decoder.dart';
import 'package:reactive_forms/reactive_forms.dart';
import '../constants/string_constants.dart';
import '../utils/custom_logger.dart';
import '../data/repositories/member_repo.dart';
import '../utils/mini_func.dart';
import "../helper/dependencies.dart" as dep;
import '../helper/google_analytics.dart';
import '../models/app_settings_model.dart';
import '../models/member_model.dart';
import '../models/snapshot_model.dart';
import '../utils/media_utils.dart';
import '../utils/routes.dart';
import 'main_page_controller.dart';

// Appify@123
class MemberController extends GetxController implements GetxService {
  final MemberRepository _memberRepository = MemberRepository();

  MemberModel? member;
  AppSettingsModel? appsettings;
  final EncryptedSharedPreferencesAsync prefs = Get.find();
  int userId = 0;

  final form = FormGroup({
    'profilePhoto': FormControl<dynamic>(),
    'firstName': FormControl<String>(
      validators: [
        Validators.required,
        Validators.pattern(r'^(?=\S)(?=\S.*\S).{3,}$'),
      ],
    ),
    'lastName': FormControl<String>(
      validators: [
        Validators.required,
        Validators.pattern(r'^(?=\S)(?=\S.*\S).{3,}$'),
      ],
    ),
    'emailID': FormControl<String>(
      validators: [Validators.required, Validators.email],
    ),
  });
  FormControl<dynamic> get profilePic =>
      form.control("profilePhoto") as FormControl<dynamic>;
  FormControl<String> get firstName =>
      form.control("firstName") as FormControl<String>;
  FormControl<String> get lastName =>
      form.control("lastName") as FormControl<String>;
  FormControl<String> get emailID =>
      form.control("emailID") as FormControl<String>;

  final TextEditingController firstNameController = TextEditingController();
  final TextEditingController lastNameController = TextEditingController();
  final TextEditingController emailController = TextEditingController();
  bool isValidProfile() =>
      profilePic.value != null && profilePic.value is String;

  void initializeForm() {
    // form.reset();
    if (member != null) {
      profilePic.value =
          member!.profilePhoto.isURL ? member!.profilePhoto : null;
      firstName.value = member!.firstName;
      lastName.value = member!.lastName;
      emailID.value = member!.emailId;
      firstNameController.text = firstName.value ?? '';
      lastNameController.text = lastName.value ?? '';
      emailController.text = emailID.value ?? '';
    }
  }

  Future<void> handleImage(
      {required bool isGallery, required BuildContext context}) async {
    Get.back();
    final file =
        await MediaUtils.pickMedia(isGallery: isGallery, context: context);
    if (file == null) return;

    CustomLogger.debug("profile pic : ${profilePic.value}");
    CustomLogger.debug("member pic : ${profilePic.value}");

    if (profilePic.value != null) {
      deleteBlob(img: profilePic.value, onError: () => {});
    }

    profilePic.value = file;
  }

  Future<void> updateFireToken(String token, bool isUpdate) async {
    try {
      final mem = member;
      mem!.token = token;
      final response = await _memberRepository.saveMember(
          member: mem, module: Routes.splashScreen);
      if (response.statusCode == 200 && isUpdate) {
        updateMemberData(mem);
      }
    } catch (e) {
      CustomLogger.error(e);
    }
  }

  Future<void> updateMemberData(MemberModel mem) async {
    member = mem;
    await prefs.setString(StringConstants.member, jsonEncode(mem.toJson()));
  }

//  Future<void> updateVendorData(MemberModel mem)async{
//       vendor = mem;
//       await prefs.setString( StringConstants.vendor , jsonEncode(mem.toJson()) );
//   }

  // Future<void> getSelectedTheme()async{
  //   try{
  //     final response = await _memberRepository.getselectedThemes();
  //     if(response.statusCode ==200){
  //         final theme = ThemeModel.fromJson( Map<String,dynamic>.from(response.data));
  //         ColorConstants.primaryColor = Color(int.parse(theme.primaryColor));
  //         ColorConstants.primaryLightColor = Color(int.parse(theme.primaryLightColor));
  //         ColorConstants.backgroundBoxColor = Color(int.parse(theme.backgroundBoxColor));
  //         ColorConstants.secondaryColor = Color(int.parse(theme.secondaryColor));
  //         ColorConstants.textColor = Color(int.parse(theme.textColor));
  //         ColorConstants.scaffoldBgColor = Color(int.parse(theme.scaffoldBgColor));
  //         ColorConstants.isDark = theme.isDark;
  //         if(theme.isDark){
  //           ColorConstants.greyBorder = const Color(0xFF535B64);
  //         }
  //     }
  //   }catch(e){
  //      print(e);
  //       customSnackBar(title: "Something went wrong", message: e.toString(), error: true);

  //   }
  // }

  bool isTokenExpired(String? token) {
    if (token == null || token.isEmpty) {
      CustomLogger.debug("❌ Token is null or empty");
      return true; // Treat null/empty token as expired
    }

    try {
      bool hasExpired = JwtDecoder.isExpired(token);
      return hasExpired;
    } catch (e) {
      CustomLogger.debug("❌ Error decoding token: $e");
      return true; // Treat error as expired
    }
  }

  Future<SnapshotModel?> fetchAndSaveAuthToken() async {
    try {
      final snapshot = await _memberRepository.authToken();

      if (snapshot.data == null || snapshot.data.toString().isEmpty == true) {
        CustomLogger.debug("❌ Token is null, empty, or response is invalid.");
        return null;
      }

      String token = snapshot.data.toString().trim();
      CustomLogger.debug("🔍 Received Token from API: $token");

      if (token.isNotEmpty) {
        if (isTokenExpired(token)) {
          CustomLogger.debug("❌ Token has expired.");

          await prefs.setString(StringConstants.appifyToken, "");
          return null;
        }

        await prefs.setString(StringConstants.appifyToken, token);
        CustomLogger.debug("✅ Token saved successfully!");
      } else {
        CustomLogger.debug("❌ Token is empty, not saving.");
      }

      return snapshot;
    } catch (e, stackTrace) {
      CustomLogger.debug('❌ Error saving auth token: $e\n$stackTrace');
      return null;
    }
  }

  Future<void> logout(
      {bool isDelete = false, required Function onSucces}) async {
    try {
          final EncryptedSharedPreferencesAsync prefs = Get.find();

      GoogleAnalayticsClass.updateGoogleAnalaytics(StringConstants.logout, {});
      userId = 0;
      if (!isDelete) {
        await updateFireToken("", false);
      }
      // FirebaseMessaging.instance.deleteToken();
      final MainPageController homePageController = Get.find();
      // final OrderController orderController = Get.find<OrderController>();
      // orderController.searchController.clear();
      // orderController.resetSearch();

      if (homePageController.currentIndex != 0) {
        Future.delayed(const Duration(milliseconds: 500),
            () => homePageController.setCurrentIndex = 0);
      }

      await prefs.setString(StringConstants.member, "");
      await prefs.setStringList(StringConstants.cartItemsMap, []);
      await prefs.setStringList(StringConstants.cartProductList, []);
      await prefs.setString(StringConstants.member, "");
      await prefs.setString(StringConstants.appifyToken, "");
      //  final status =  await encryptPrefs.clear(allowList: {
      //       StringConstants.member,
      //       StringConstants.cartItemsMap,
      //       StringConstants.cartProductList,
      //       StringConstants.appifyToken,
      //   });

      // // final status1 = await prefs.remove(StringConstants.member);
      // // final status2 = await prefs.remove(StringConstants.noMember);
      // final status3 = await prefs.r  (condition: (key) => {
      //   print(key)
      //   return  key == StringConstants.cartProductList;
      // });
      // final status4 = await prefs.remove(StringConstants.cartItemsMap);
      // // final status5 = await prefs.remove(StringConstants.appifyToken);
      // // CustomLogger.debug( "✅ removed local data successfully! or $status1 or $status2 or $status3 or $status4 or $status5 ");
      // final x1 = await prefs.getString(StringConstants.member);
      // print(x1);

      // GoogleSignIn googleSignIn = GoogleSignIn();
      // prefs.setString(StringConstants.noMember, StringConstants.visited);
      // if (await googleSignIn.isSignedIn()) {
      //   await googleSignIn.disconnect();
      //   FirebaseAuth.instance.signOut();
      // }
      dep.resetAppState();
      onSucces();
    } catch (e) {
      CustomLogger.error(e);
    }
  }

  Future<void> deleteMember(
      {required Function onError, required Function onSuccess}) async {
    final response = await _memberRepository.deleteMember(member!.userId);
    CustomLogger.debug(
        "${response.data} -- ${response.statusCode} -- ${response.message} -- ${response.name} ");
    if (response.statusCode == 200) {
      await logout(isDelete: true, onSucces: onSuccess);
    } else {
      onError(response.message, error: true);
    }
  }

  Future<void> getMember(
      {required int userId, required Function onError}) async {
    final response = await _memberRepository.getMember(userId);
    if (response.statusCode == 200) {
      await updateMemberData(
          MemberModel.fromJson(Map<String, dynamic>.from(response.data)));
    } else {
      onError(response.message);
    }
  }

  Future<void> editMemberProfile(
      {required MemberModel savedMember,
      required Function onSuccess,
      required Function onError}) async {
    try {
      final response = await _memberRepository.saveMember(
          member: savedMember, module: Routes.editProfilePage);
      if (response.statusCode == 200) {
        final memData =
            MemberModel.fromJson(Map<String, dynamic>.from(response.data));
        updateMemberData(memData);
        update();
        onSuccess();
        // Future.delayed(
        //     const Duration(milliseconds: 500),
        //     isNewUser
        //         ? () => Get.offAll(() => const HomePage())
        //         : () => Get.back());
      } else {
        onError(response.message);
      }
    } catch (e) {
      CustomLogger.error(e);
    }
  }

  RxString mobileNo = "".obs;

  final auth = FirebaseAuth.instance;

  // Future<void> sendOTP(String number) async {
  //   try {
  //     await auth.verifyPhoneNumber(
  //       phoneNumber: '+91 $number',
  //       verificationCompleted: (PhoneAuthCredential credential) {},
  //       verificationFailed: (FirebaseAuthException e) {
  //         // customSnackBar(
  //         //     title: "Authentication Failed",
  //         //     message: e.message ?? e.toString(),
  //         //     error: true);
  //         overlaySnackBar(message: e.message ?? e.toString(), error: true);
  //       },
  //       codeSent: (String verificationId, int? resendToken) {
  //         _verificationID = verificationId;
  //         _forceResendToken = resendToken;
  //         mobileNo.value = number;
  //         // customSnackBar(
  //         //     title: "OPT sent",
  //         //     message: "we sent an OTP to $number",
  //         //     error: false);
  //         overlaySnackBar(message: "we sent an OTP to $number");
  //       },
  //       timeout: const Duration(minutes: 1, seconds: 59),
  //       codeAutoRetrievalTimeout: (String verificationId) {},
  //     );
  //   } on FirebaseException catch (e) {
  //     // customSnackBar(
  //     //     title: "Authentication Failed",
  //     //     message: e.message ?? e.code,
  //     //     error: true);
  //     overlaySnackBar(message: e.message ?? e.code, error: true);
  //   } catch (e) {
  //     // customSnackBar(
  //     //     title: "Authentication Failed", message: e.toString(), error: true);
  //     overlaySnackBar(message: e.toString(), error: true);
  //   }
  // }

//  Future<void> verifyOTP(String otp ) async {
//       try{
//         await auth.signInWithCredential( PhoneAuthProvider.credential(verificationId: _verificationID, smsCode: otp));
//         member!.mobileNo = mobileNo.value;
//         member!.isOtpVerified = true;
//         final response = await _memberRepository.saveMember( member!);
//         if(response.statusCode == 200){
//             final memData = MemberModel.fromJson(Map<String,dynamic>.from(response.data));
//             updateMemberData(memData);
//             mobileNo.value = "";
//             update();
//         }else{
//           customSnackBar(title: response.name, message: response.message, error: true);
//         }
//       } catch (e) {

//       print(e);
//         customSnackBar( title : "Invalid OTP", message : "please enter a valid OTP",  error : true);

//       }
//   }

//  Future<void> addEmailAddress()async{

//     try{

//       GoogleSignIn googleSignIn = GoogleSignIn();
//       if(await googleSignIn.isSignedIn()){
//           await googleSignIn.disconnect();
//           await FirebaseAuth.instance.signOut();
//       }

//       final GoogleSignInAccount? account = await googleSignIn.signIn();
//       if(account != null){
//           final GoogleSignInAuthentication gAuth = await account.authentication;
//           final credential = GoogleAuthProvider.credential(
//             accessToken: gAuth.accessToken,
//             idToken: gAuth.idToken
//           );
//         await FirebaseAuth.instance.signInWithCredential(credential);
//         member!.emailId = account.email;
//         member!.isEmailVerified =true;
//         final response = await _memberRepository.saveMember(member!);
//         if(response.statusCode == 200){
//             final memData = MemberModel.fromJson(Map<String,dynamic>.from(response.data));
//             updateMemberData(memData);
//             update();
//         }else{
//           customSnackBar(title: response.name, message: response.message, error: true);
//         }
//       }
//     }catch(e){
//       print(e);
//       customSnackBar(title: "Something went wrong", message: e.toString(), error: true);
//     }

//   }

  void resetState() {
    mobileNo.value = "";
    profilePic.value = null;
    form.reset();
    userId = 0;
    firstNameController.clear();
    lastNameController.clear();
    emailController.clear();
  }

  void resetController() {
    resetState();
    member = null;
    // member = null;
  }
}
