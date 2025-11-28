import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:reactive_forms/reactive_forms.dart';
import '../../../../../constants/color_constants.dart';
import '../../../../../controller/auth_controller.dart';
import '../../../widgets/cutom_snackbar.dart';
import '../../../widgets/mini_widget.dart';
import '../../../widgets/reactive_textfield.dart';
import '../../home/home_page.dart';
import 'forgot_password.dart';

class PasswordSignIn extends StatefulWidget {
  final bool loginReq;
  const PasswordSignIn({super.key, this.loginReq = false});

  @override
  State<PasswordSignIn> createState() => _PasswordSignInState();
}

class _PasswordSignInState extends State<PasswordSignIn> {
  final AuthController controller = Get.find<AuthController>();

  late final TextEditingController mobileController;
  late final TextEditingController pwdController;
  late final FormGroup form;

  @override
  void initState() {
    super.initState();
    mobileController = TextEditingController();
    pwdController = TextEditingController();

    form = FormGroup({
      'mobile': FormControl<String>(
        validators: [
          Validators.required,
          Validators.pattern(r'^\d{10}$'),
        ],
      ),
      'password': FormControl<String>(
        validators: [
          Validators.required,
          Validators.pattern(
              r'^(?=.*[A-Z])(?=.*[a-z])(?=.*\d)(?=.*[@$!%*?&#]).{8,16}$'),
        ],
      ),
    });
  }

  @override
  void dispose() {
    mobileController.dispose();
    pwdController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final mobileNo = form.control('mobile');
    final pwd = form.control('password');

    return Container(
      color: Theme.of(context).brightness == Brightness.light
          ? ColorConstantsThemeT2.loginColor
          : ColorConstantsdarkThemeT2.backgroundBoxColor,
      child: Column(
        children: [
          Expanded(
            child: Align(
              alignment: Alignment.topCenter,
              child: ReactiveForm(
                formGroup: form,
                child: SingleChildScrollView(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Padding(
                        padding: EdgeInsets.symmetric(
                          horizontal: 20.r,
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            ReactiveCustomTextField(
                              label: 'Mobile number',
                              controller: mobileController,
                              formControl: mobileNo,
                              isReq: true,
                              isNumber: true,
                              hintText: "Enter your mobile number",
                              onChange: (v) {
                               
                                final currentPosition = mobileController.selection.baseOffset;
                                
                              
                                int invalidCharsBeforeCursor = 0;
                                for (int i = 0; i < currentPosition && i < v.length; i++) {
                                  if (!RegExp(r'\d').hasMatch(v[i])) {
                                    invalidCharsBeforeCursor++;
                                  }
                                }
                                
                               
                                final filteredText = v.replaceAll(RegExp(r'\D'), '');
                                
                                String newText;
                                int newCursorPosition;
                                
                                if (filteredText.length > 10) {
                                
                                  final validCursorPosition = currentPosition - invalidCharsBeforeCursor;
                                  final beforeCursor = filteredText.substring(0, validCursorPosition.clamp(0, filteredText.length));
                                  final afterCursor = filteredText.substring(validCursorPosition.clamp(0, filteredText.length));
                                  
                                 
                                  if (beforeCursor.length >= 10) {
                                    newText = beforeCursor.substring(0, 10);
                                    newCursorPosition = 10;
                                  } else {
                                    final remainingLength = 10 - beforeCursor.length;
                                    final afterCursorTrimmed = afterCursor.length > remainingLength 
                                        ? afterCursor.substring(0, remainingLength)
                                        : afterCursor;
                                    newText = beforeCursor + afterCursorTrimmed;
                                    newCursorPosition = beforeCursor.length;
                                  }
                                } else {
                                  newText = filteredText;
                                  newCursorPosition = (currentPosition - invalidCharsBeforeCursor)
                                      .clamp(0, newText.length);
                                }
                                 
                                // Update only if text actually changed
                                if (newText != mobileController.text) {
                                  mobileController.value = TextEditingValue(
                                    text: newText,
                                    selection: TextSelection.collapsed(offset: newCursorPosition),
                                  );
                                  mobileNo.value = newText;
                                }
                              },
                            ),

                            ReactiveCustomTextField(
                              label: 'Password',
                              formControl: pwd,
                              isReq: true,
                              hintText: "Enter your password",
                              hideText: true,
                              maxLines: 1,
                              controller: pwdController,
                              onChange: (v) {
                                // Store current cursor position
                                final currentPosition = pwdController.selection.baseOffset;
                                
                                // Count how many spaces are before cursor position
                                int spacesBeforeCursor = 0;
                                for (int i = 0; i < currentPosition && i < v.length; i++) {
                                  if (v[i] == ' ') {
                                    spacesBeforeCursor++;
                                  }
                                }
                                
                                // Filter text to remove spaces
                                final filteredText = v.replaceAll(RegExp(r'\s'), '');
                                
                                String newText;
                                int newCursorPosition;
                                
                                if (filteredText.length > 16) {
                                  // If exceeds limit, keep characters up to cursor position and truncate from end
                                  final validCursorPosition = currentPosition - spacesBeforeCursor;
                                  final beforeCursor = filteredText.substring(0, validCursorPosition.clamp(0, filteredText.length));
                                  final afterCursor = filteredText.substring(validCursorPosition.clamp(0, filteredText.length));
                                  
                                  // Take up to 16 characters, prioritizing text before cursor
                                  if (beforeCursor.length >= 16) {
                                    newText = beforeCursor.substring(0, 16);
                                    newCursorPosition = 16;
                                  } else {
                                    final remainingLength = 16 - beforeCursor.length;
                                    final afterCursorTrimmed = afterCursor.length > remainingLength 
                                        ? afterCursor.substring(0, remainingLength)
                                        : afterCursor;
                                    newText = beforeCursor + afterCursorTrimmed;
                                    newCursorPosition = beforeCursor.length;
                                  }
                                } else {
                                  newText = filteredText;
                                  newCursorPosition = (currentPosition - spacesBeforeCursor)
                                      .clamp(0, newText.length);
                                }

                                // Update only if text actually changed
                                if (newText != pwdController.text) {
                                  pwdController.value = TextEditingValue(
                                    text: newText,
                                    selection: TextSelection.collapsed(offset: newCursorPosition),
                                  );
                                  pwd.value = newText;
                                }
                              },
                            ),

                            Align(
                              alignment: Alignment.topRight,
                              child: TextButton(
                                onPressed: () =>
                                    Get.to(() => const ForgotPasswordPage()),
                                child: Text(
                                  "Forgot password",
                                  style: Theme.of(context)
                                      .textTheme
                                      .bodyMedium
                                      ?.copyWith(
                                        fontWeight: FontWeight.w500,
                                        fontSize: 12.r,
                                        color: Theme.of(context).brightness ==
                                                Brightness.light
                                            ? ColorConstantsThemeT2.textColor
                                            : ColorConstantsdarkThemeT2
                                                .textColor,
                                        decorationColor: Theme.of(context)
                                                    .brightness ==
                                                Brightness.light
                                            ? ColorConstantsThemeT2.textColor
                                            : ColorConstantsdarkThemeT2
                                                .textColor,
                                        decoration: TextDecoration.underline,
                                      ),
                                ),
                              ),
                            ),
                            SizedBox(height: 20.r),
                            Obx(
                              () => controller.startLoading
                                  ? customLoading()
                                  : ReactiveFormConsumer(
                                      builder: (context, form, child) {
                                        return customElevatedButton(
                                          isRounded: true,
                                          textColor:
                                              Theme.of(context).brightness ==
                                                      Brightness.light
                                                  ? ColorConstantsThemeT2
                                                      .buttontextcolor
                                                  : ColorConstantsdarkThemeT2
                                                      .buttontextcolor,
                                          backColor:
                                              Theme.of(context).brightness ==
                                                      Brightness.light
                                                  ? ColorConstantsThemeT2
                                                      .primaryColor
                                                      .withOpacity(
                                                          form.valid ? 1 : 0.3)
                                                  : ColorConstantsdarkThemeT2
                                                      .primaryColor
                                                      .withOpacity(
                                                          form.valid ? 1 : 0.3),
                                          text: "Sign in",
                                          isTextBold: true,
                                          onTap: () async {
                                            if (form.valid) {
                                              overlayLoading(
                                                controller.handleSignIn(
                                                  mobileNo: mobileNo.value,
                                                  password: pwd.value,
                                                  onSuccess: () => Get.offAll(
                                                      () => HomePage()),
                                                  onError: (msg) =>
                                                      overlaySnackBar(
                                                    message: msg,
                                                    error: true,
                                                  ),
                                                ),
                                              );
                                            }
                                          },
                                        );
                                      },
                                    ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}