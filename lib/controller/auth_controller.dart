// Company: AppifyRetail.
// Author: Kiran
// Version: 1.0
// Date: 2024-11-10

// Description:
// This code manages user login, registration, and password reset using OTP verification.
// It also handles Firebase authentication and updates user details.

// Modifications:
 
import 'package:encrypt_shared_preferences/provider.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:get/get.dart';
import 'package:reactive_forms/reactive_forms.dart';
import '../constants/enum.dart';
import '../constants/num_constants.dart';
import '../constants/string_constants.dart';
import '../utils/custom_logger.dart';
import '../data/repositories/member_repo.dart';
import '../helper/google_analytics.dart';
import '../models/member_model.dart';
import '../utils/routes.dart';
import 'member_controller.dart';
import 'notification_controller.dart';

// import '../templates/base/pages/home/home_page.dart';
// import '../templates/base/pages/login/pages/new_login_page.dart';
// import '../templates/base/pages/login/pages/otp_page.dart';
// import '../templates/base/pages/login/pages/set_password_page.dart';
// import '../templates/base/pages/profile/edit_profile_page.dart';
// import '../templates/base/widgets/custom_snackbar.dart';



class AuthController extends GetxController implements GetxService {
  final MemberRepository _memberRepo = MemberRepository();
  final MemberController _memberController = Get.find();
  final auth = FirebaseAuth.instance;
  final EncryptedSharedPreferencesAsync prefs = Get.find();

  String emailOrNo = "";
  String password = "";
  String confirmPassword = "";
  RxString otp = "".obs;
  String actualOTP = "";
  DateTime otpTriggered = DateTime.now();

  var selectedValue = LoginType.password.obs;

  bool get isPwdLogin => selectedValue.value == LoginType.password;
  final RxBool _startLoading = false.obs;
  bool get startLoading => _startLoading.value;
  set setLoading(bool val) => _startLoading.value = val;

  final RxBool _skipLoading = false.obs;
  bool get skipLoad => _skipLoading.value;
  set skipLoading(bool val) => _skipLoading.value;
  void resetLoading() {
    _startLoading.value = false;
  }

  final RxBool _emailLoading = false.obs;
  bool get emailLoading => _emailLoading.value;

  final RxBool showTimer = true.obs;

  FormGroup otpForm({required OTPType otpType}) {
    return FormGroup({
      'agree': FormControl<bool>(
          value: !(otpType == OTPType.registration),
          validators: [Validators.requiredTrue]),
      'otp': FormControl(
          value: '',
          validators: [Validators.minLength(6), Validators.maxLength(6)])
    });
  }

  void resetState() {
    emailOrNo = "";
    password = "";
    confirmPassword = "";
    otp.value = "";
    _startLoading.value = false;
    _emailLoading.value = false;
  }

  Future<void> getMemberInfo({required Function onSuccess}) async {
    final response = await _memberRepo.verifyMember( null, emailOrNo);
    if (response.statusCode == 200) {
      final member =
          MemberModel.fromJson(Map<String, dynamic>.from(response.data));
      _memberController.updateMemberData(member);
      await _memberController.fetchAndSaveAuthToken();
      onSuccess();
      // Get.offAll(() => const HomePage());
    }
  }

  Future<void> generateOtp({required Function onSuccess , required Function onError}) async {
    _startLoading.value = true;
    final response = await _memberRepo.verifyMember(null, emailOrNo);
    if (response.statusCode == 200) {
      final member = MemberModel.fromJson(Map<String, dynamic>.from(response.data));        
      final isSent =  await _sendAppifyOTP(onError: onError);
        if (isSent) {
          onSuccess(  
              otpType : member.password.isEmpty ? OTPType.setNewPwd : OTPType.signIn ,  
              ifNewUser : false
          );
        }
    } else if (response.statusCode == 400) {
       final isSent = await _sendAppifyOTP( onError: onError);
        if (isSent) {
          onSuccess(otpType: OTPType.registration, ifNewUser: true);
        }
    }
  }

  Future<String?> updateToken() async {
    String? fireToken;
    final MemberController memberController = Get.find();
    final NotificationController notificationController = Get.find();
    try {
      final fireMessage = FirebaseMessaging.instance;
      await fireMessage.requestPermission();
      fireToken = await fireMessage.getToken();
      if (fireToken != null && memberController.member != null) {
        await memberController.updateFireToken(fireToken, true);
        await notificationController.getNotificationCount(
            module: Routes.loginPage);
      }
    } catch (e) {
      CustomLogger.error(e);
    }

    return fireToken;
  }

  Future<void> handleSignIn(
      {required String mobileNo, required String password , required Function onSuccess , required Function onError }) async {
    final body = {
      "emailID": "",
      "mobileNo": mobileNo,
      "password": password,
      "parentID": NumConstants.vendorID,
    };

    final response = await _memberRepo.signIn(body);
    if (response.statusCode == 200) {
      final member =
          MemberModel.fromJson(Map<String, dynamic>.from(response.data));
      await _memberController.updateMemberData(member);
      await _memberController.fetchAndSaveAuthToken();
      prefs.remove(StringConstants.noMember);
      GoogleAnalayticsClass.updateGoogleAnalaytics(StringConstants.loginEvent,
          {"userID": _memberController.member?.userId});
      await updateToken();
      onSuccess();
      // Get.offAll(() => const HomePage());
      resetState();
    } else {
      onError(response.message);
    }
  }

  // Future<void> signUpWithGoogle()async{

  //   try{

  //     if( !ageeTC.value ){
  //       customSnackBar( title: "Accept Terms & conditions",
  //           message: "Please accept Terms and conditions to Register",
  //           error: true);
  //         return;

  //     }
  //      _emailLoading.value = true;
  //     GoogleSignIn googleSignIn = GoogleSignIn();
  //     if(await googleSignIn.isSignedIn()){
  //         await googleSignIn.disconnect();
  //         await FirebaseAuth.instance.signOut();
  //     }

  //     final GoogleSignInAccount? account = await googleSignIn.signIn();
  //     if(account != null){
  //        emailOrNo = account.email;
  //         if(await checkMember()){
  //             final GoogleSignInAuthentication gAuth = await account.authentication;
  //             final credential = GoogleAuthProvider.credential(
  //               accessToken: gAuth.accessToken,
  //               idToken: gAuth.idToken
  //             );
  //             await FirebaseAuth.instance.signInWithCredential(credential);
  //              _emailLoading.value = false;
  //             Get.to(() => const SetPasswordPage(isRegister: true));
  //         }else{
  //            customSnackBar(title: "Member Exists", message: "Member with ${account.email} exists", error: true);
  //            emailOrNo= "";
  //         }
  //     }
  //     _emailLoading.value = false;
  //   }catch(e){
  //     print(e);
  //     customSnackBar(title: "Something went wrong", message: e.toString(), error: true);
  //     _emailLoading.value = false;
  //     emailOrNo= "";
  //   }

  // }

  // Future<void> loginWithGoogle()async{
  //     _emailLoading.value = true;

  //   try{

  //     GoogleSignIn googleSignIn = GoogleSignIn();
  //     if(await googleSignIn.isSignedIn()){
  //         await googleSignIn.disconnect();
  //         await FirebaseAuth.instance.signOut();
  //     }

  //     final GoogleSignInAccount? account = await googleSignIn.signIn();
  //     if(account != null){
  //            emailOrNo = account.email;
  //         if(!(await checkMember())){
  //             final GoogleSignInAuthentication gAuth = await account.authentication;
  //             final credential = GoogleAuthProvider.credential(
  //               accessToken: gAuth.accessToken,
  //               idToken: gAuth.idToken
  //             );
  //             await FirebaseAuth.instance.signInWithCredential(credential);
  //             _emailLoading.value = false;
  //             Get.to(() => const SetPasswordPage(isRegister: false));
  //         }else{
  //            customSnackBar(title: "Member Doesn't Exists", message: "Member with ${account.email} doesn't exists", error: true);
  //            emailOrNo= "";
  //         }
  //     }
  //     _emailLoading.value = false;
  //   }catch(e){
  //     print(e);
  //     customSnackBar(title: "Something went wrong", message: e.toString(), error: true);
  //     _emailLoading.value = false;
  //   }

  // }

  // Future<void> registerEmailUser()async{
  //     _startLoading.value = true;
  //       final member = MemberModel(
  //             userId: 0,
  //             emailId:  FirebaseAuth.instance.currentUser!.email!,
  //             mobileNo: FirebaseAuth.instance.currentUser!.phoneNumber ?? "",
  //             password:  password,
  //             firstName: FirebaseAuth.instance.currentUser!.displayName ?? "",
  //             lastName: "",
  //             memberType: NumConstants.memberType,
  //             otp: "",
  //             isOtpSent: true,
  //             otpSentDate: DateTime.now().toIso8601String(),
  //             isResendOtp: false,
  //             isOtpVerified: true,
  //             isEmailVerified: true,
  //             isActive: true,
  //             createdOn: DateTime.now().toIso8601String(),
  //             profilePhoto: "",
  //             token: "",
  //             parentId: NumConstants.vendorID,
  //             isRegisteredByMobile : false
  //           );

  //        final response =  await _memberRepo.saveMember(member);
  //        if(response.statusCode == 200){
  //           final member =  MemberModel.fromJson(Map<String,dynamic>.from(response.data));
  //           _memberController.updateMemberData(member);
  //           resetState();
  //           Get.offAll(() =>  const EditProfilePage(isNewUser: true));
  //        }else{
  //          _startLoading.value = false;
  //          customSnackBar(title: response.name, message: response.message, error: true);
  //        }
  // }

  // Future<void> setEmailPassWord()async{
  //     _startLoading.value = true;
  //     print(FirebaseAuth.instance.currentUser!.email);
  //     final response = await _memberRepo.verifyMember( FirebaseAuth.instance.currentUser!.email ,null );

  //     if(response.statusCode == 200 ){

  //       final member = MemberModel.fromJson(Map<String, dynamic>.from(response.data));
  //       final updatePassword = await _memberRepo.updatePassword({
  //         "userID" : member.userId,
  //         "password" : password
  //       });

  //       print({
  //         "userID" : member.userId,
  //         "password" : password
  //       });

  //        if(updatePassword.statusCode == 200){
  //            GoogleSignIn googleSignIn = GoogleSignIn();
  //           if( await googleSignIn.isSignedIn()){
  //               await googleSignIn.disconnect();
  //             }
  //              resetState();
  //           Get.offAll(() => const LoginPage());
  //           customSnackBar(title: updatePassword.name, message: updatePassword.message, error: false);
  //        }else{
  //          _startLoading.value = false;
  //          customSnackBar(title: response.name, message: response.message, error: true);
  //        }

  //     }else{
  //       customSnackBar(title: response.name, message: response.message, error: true);
  //     }

  // }

  // returns false if user exists .
  Future<bool> checkMember({required String module}) async {
    bool isNew = true;

    final response = await _memberRepo.verifyMember(null, emailOrNo);
    if (response.statusCode == 200) {
      final member =
          MemberModel.fromJson(Map<String, dynamic>.from(response.data));
      if (member.isActive) {
        isNew = false;
      }
    }
    return isNew;
  }

  Future<void> handleForgotPwd({required Function onSuccess , required Function onError}) async {
    _startLoading.value = true;
    if (!(await checkMember(module: Routes.forgotPasswordPage))) {
       final isSent = await _sendAppifyOTP(onError: onError);
        if (isSent) {
          onSuccess(otpType: OTPType.forgotPwd);
        }
    } else {
      _startLoading.value = false;
      onError("Member with similar Mobile No. Doesn't Exist!");
      return;
    }
  }

  final String _verificationID = "";
  int? _forceResendToken;

  Future<bool> _sendAppifyOTP({required Function onError}) async {
    try {
      actualOTP = "";
      final response = await _memberRepo.getMemberOTP(emailOrNo);
      if (response.statusCode == 200) {
        actualOTP = response.data as String;
        otpTriggered = DateTime.now();
        showTimer.value = true;
        // if (isResend) {
        //   overlaySnackBar(message: "We sent a new otp to $emailOrNo");
        // } else {
        //   Get.to(() => OTPPage(
        //         otpType: otpType,
        //         ifNewUser: ifNewUser,
        //       ));
        // }
        _startLoading.value = false;
        return true;
      } else {
        onError(response.message);
       _startLoading.value = false;
        return false;
      }
    } catch (e) {
      CustomLogger.error(e);
      onError( e.toString());
    }
    _startLoading.value = false;
      return false;
  }

  // Future<void> _sendOTP(OTPType otpType, bool ifNewUser) async {
  //   try {
  //     // _startLoading.value = true;
  //     await auth.verifyPhoneNumber(
  //       phoneNumber: '+91 $emailOrNo',
  //       verificationCompleted: (PhoneAuthCredential credential) async {
  //         await Get.to(() => OTPPage(
  //               otpType: otpType,
  //               ifNewUser: ifNewUser,
  //             ));
  //         _startLoading.value = false;
  //       },
  //       verificationFailed: (FirebaseAuthException e) {
  //         _startLoading.value = false;

  //         CustomLogger.error(e);

  //         overlaySnackBar(message: e.message ?? e.toString(), error: true);
  //       },
  //       codeSent: (String verificationId, int? resendToken) async {
  //         _verificationID = verificationId;
  //         _forceResendToken = resendToken;
  //         await Get.to(() => OTPPage(
  //               otpType: otpType,
  //               ifNewUser: ifNewUser,
  //             ));
  //         _startLoading.value = false;
  //       },
  //       timeout: const Duration(minutes: 1, seconds: 59),
  //       codeAutoRetrievalTimeout: (String verificationId) {},
  //     );
  //   } on FirebaseException catch (e) {
  //     CustomLogger.error(e);
  //     _startLoading.value = false;
  //     // customSnackBar(
  //     //     title: "Authentication Failed",
  //     //     message: e.message ?? e.code,
  //     //     error: true);

  //     overlaySnackBar(message: e.message ?? e.code, error: true);
  //   } catch (e) {
  //     CustomLogger.error(e);
  //     _startLoading.value = false;
  //     // customSnackBar(
  //     //     title: "Authentication Failed", message: e.toString(), error: true);
  //     overlaySnackBar(message: e.toString(), error: true);
  //   }
  // }

  bool verifyAppifyOTP({ required Function onError }) {
      _startLoading.value = false;

    if (otp.value.length != 6) {
       onError("Invalid OTP");
       return false;
    }

    if (DateTime.now().difference(otpTriggered).inSeconds > 60 * 15) {
      onError( "OTP has been expired");
      return false;
    }

    if (otp.value == actualOTP) {
      return true;
    } else {
      return onError("Invalid OTP");
    }
  }

  // Future<void> verifyOTP(OTPType otpType) async {
  //   if (otp.value.length != 6) {
  //     return overlaySnackBar(message: "Invalid OTP", error: true);
  //   }
  //   try {
  //     _startLoading.value = true;
  //     await auth.signInWithCredential(PhoneAuthProvider.credential(
  //         verificationId: _verificationID, smsCode: otp.value));
  //     if (otpType == OTPType.signIn) {
  //       await getMemberInfo();
  //       _startLoading.value = false;
  //       return;
  //     }
  //     Get.off(() => SetPasswordPage(
  //           otpType: otpType,
  //         ));
  //     _startLoading.value = false;
  //   } catch (e) {
  //     _startLoading.value = false;

  //     CustomLogger.error(e);

  //     overlaySnackBar(message: "Invalid OTP", error: true);
  //   }
  // }

  Future<void> resendOTPFn({required Function onError , required Function onSuccess}) async {
     _startLoading.value = true;
     final isSent = await  _sendAppifyOTP(onError: onError);
     if(isSent){
      onSuccess("We sent a new otp to $emailOrNo");
     }
  }

  // Future<void> reSendOTP(OTPType otpType) async {
  //   _startLoading.value = true;
  //   await auth.verifyPhoneNumber(
  //     phoneNumber: '+91 $emailOrNo',
  //     forceResendingToken: _forceResendToken,
  //     verificationCompleted: (PhoneAuthCredential credential) {
  //       _startLoading.value = false;
  //       Get.off(() => SetPasswordPage(
  //             otpType: otpType,
  //           ));
  //     },
  //     verificationFailed: (FirebaseAuthException e) {
  //       _startLoading.value = false;
  //       // customSnackBar(
  //       //     title: "Authentication Failed",
  //       //     message: e.message ?? e.toString(),
  //       //     error: true);
  //       overlaySnackBar(message: e.message ?? e.toString(), error: true);
  //     },
  //     codeSent: (String verificationId, int? resendToken) {
  //       _verificationID = verificationId;
  //       _forceResendToken = resendToken;
  //       _startLoading.value = false;
  //       showTimer.value = true;
  //       // customSnackBar(
  //       //     title: "OTP Sent",
  //       //     message: "We sent a new otp to $emailOrNo",
  //       //     error: false);
  //       overlaySnackBar(
  //         message: "We sent a new otp to $emailOrNo",
  //       );
  //     },
  //     timeout: const Duration(minutes: 1, seconds: 59),
  //     codeAutoRetrievalTimeout: (String verificationId) {},
  //   );
  // }

  Future<void> registerPhoneUser({
      bool isSkip = false, 
      required Function onSuccess,
      required Function onError
      }) async {
    if (isSkip) {
      _skipLoading.value = true;
    } else {
      _startLoading.value = true;
    }
    try {
      final token = await updateToken();
      final member = MemberModel(
          userId: 0,
          emailId: "",
          mobileNo: emailOrNo,
          password: password,
          firstName: "",
          lastName: "",
          memberType: NumConstants.memberType,
          otp: otp.value,
          isOtpSent: true,
          otpSentDate: DateTime.now().toIso8601String(),
          isResendOtp: false,
          isOtpVerified: true,
          isEmailVerified: false,
          isActive: true,
          createdOn: DateTime.now().toIso8601String(),
          profilePhoto: "",
          token: token ?? "",
          parentId: NumConstants.vendorID,
          isRegisteredByMobile: true);

      final response = await _memberRepo.saveMember(
          member: member, module: Routes.passwordPage);

      if (response.statusCode == 200) {
        final member =
            MemberModel.fromJson(Map<String, dynamic>.from(response.data));
        _memberController.updateMemberData(member);
        await _memberController.fetchAndSaveAuthToken();
        if (isSkip) {
          _skipLoading.value = false;
        } else {
          _startLoading.value = false;
        }
        prefs.remove(StringConstants.noMember);

        GoogleAnalayticsClass.updateGoogleAnalaytics(
            StringConstants.mobileRegistration,
            {"userID": _memberController.member?.userId});
           onSuccess();
        // if (otpType == OTPType.registration) {
        //   Get.offAll(() => const EditProfilePage(isNewUser: true));
        // } else {
        //   Get.offAll(() => const HomePage());
        // }
      } else {
        if (isSkip) {
          _skipLoading.value = false;
        } else {
          _startLoading.value = false;
        }
        onError(response.message);
      }
    } catch (e) {
      CustomLogger.error(e);
      _startLoading.value = false;
    }
  }

  Future<void> handleRegister({required Function onError , required Function onSuccess}) async {
    _startLoading.value = true;
    if (await checkMember(module: Routes.signupPage)) {
       final isSent = await _sendAppifyOTP(onError: onError);
       if(isSent){
        onSuccess(otpType: OTPType.registration);
       }
    } else {
      _startLoading.value = false;
      onError( "MEMBER WITH SIMILAR MOBILE NO. EXISTS!");
      return;
    }
  }

  Future<void> setMobilePassword({required OTPType otpType ,required Function onError , required Function onSuccess}) async {
    _startLoading.value = true;
    final response = await _memberRepo.verifyMember(null, emailOrNo);
    if (response.statusCode == 200) {
      final member =MemberModel.fromJson(Map<String, dynamic>.from(response.data));
      final updatePassword = await _memberRepo.updatePassword({"userID": member.userId, "password": password});
      CustomLogger.debug({"userID": member.userId, "password": password});
      if (updatePassword.statusCode == 200) {
        if (otpType == OTPType.setNewPwd) {
          member.password = password;
          _memberController.updateMemberData(member);
          await _memberController.fetchAndSaveAuthToken();
          onSuccess();
          resetState();
          return;
        }
        onSuccess(updatePassword.message);
        GoogleAnalayticsClass.updateGoogleAnalaytics(StringConstants.forgotPassword, {"userID": member.userId});
        resetState();
      } else {
        _startLoading.value = false;
        onError(response.message);
      }
    } else {
      onError(response.message);
    }
  }
}
