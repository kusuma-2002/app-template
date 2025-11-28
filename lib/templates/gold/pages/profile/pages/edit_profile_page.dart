import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/svg.dart';
import 'package:get/get.dart';
import 'package:image_picker/image_picker.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:new_big_boss/templates/gold/get_started.dart';

import 'package:new_big_boss/templates/gold/pages/auth/new_pages/login_page.dart';
import 'package:new_big_boss/templates/gold/widgets/modal_sheets.dart';
import 'package:new_big_boss/utils/mini_func.dart';
import 'package:reactive_forms/reactive_forms.dart';
import 'package:new_big_boss/constants/color_constants.dart';
import 'package:new_big_boss/controller/member_controller.dart';
import 'package:new_big_boss/models/member_model.dart';
import 'package:new_big_boss/utils/custom_logger.dart';
import '../../../widgets/app_bar.dart';
import '../../../widgets/cutom_snackbar.dart';
import '../../../widgets/mini_widget.dart';
import '../../home/home_page.dart';
import 'dart:math' show cos, pi, sin;

class ProfileEditScreen extends StatefulWidget {
  final bool isNewUser;
  const ProfileEditScreen({Key? key, this.isNewUser = false}) : super(key: key);

  @override
  State<ProfileEditScreen> createState() => _ProfileEditScreenState();
}

class _ProfileEditScreenState extends State<ProfileEditScreen> {
  File? _image;
  final MemberController memberController = Get.find();
  late FormGroup form;

  bool isProfile = false; // Added edit mode state

  late TextEditingController firstNameController;
  late TextEditingController lastNameController;
  late TextEditingController emailController;
  late TextEditingController phoneController;

  @override
  void initState() {
    super.initState();

    firstNameController =
        TextEditingController(text: memberController.member?.firstName ?? "");
    lastNameController =
        TextEditingController(text: memberController.member?.lastName ?? "");
    emailController =
        TextEditingController(text: memberController.member?.emailId ?? "");
    phoneController =
        TextEditingController(text: memberController.member?.mobileNo ?? "");

    bool hasEmptyFields = _checkIfFieldsAreEmpty();
    isProfile = hasEmptyFields || widget.isNewUser;

    form = FormGroup({
      'profilePhoto': FormControl<dynamic>(
          value: memberController.member!.profilePhoto.isNotEmpty
              ? memberController.member!.profilePhoto
              : null),
      'firstName': FormControl<String>(
          value: memberController.member!.firstName,
          validators: [
            Validators.required,
            Validators.pattern(r'^(?=\S)(?=\S.*\S).{3,}$')
          ]),
      'lastName': FormControl<String>(
          value: memberController.member!.lastName,
          validators: [
            Validators.required,
            Validators.pattern(r'^(?=\S)(?=\S.*\S).{3,}$')
          ]),
      'emailID': FormControl<String>(
          value: memberController.member!.emailId,
          validators: [Validators.required, Validators.email]),
    });
  }

  bool _checkIfFieldsAreEmpty() {
    final firstName = memberController.member?.firstName ?? "";
    final lastName = memberController.member?.lastName ?? "";
    final emailId = memberController.member?.emailId ?? "";

    return firstName.trim().isEmpty ||
        lastName.trim().isEmpty ||
        emailId.trim().isEmpty;
  }

  bool isValidProfile() {
    final profilePic = form.control("profilePhoto");
    return profilePic.value != null && profilePic.value is String;
  }

  Future<void> _pickImage() async {
    final pickedFile =
        await ImagePicker().pickImage(source: ImageSource.gallery);

    if (pickedFile != null) {
      try {
        setState(() => _image = File(pickedFile.path));

        final fileBytes = await _image!.readAsBytes();

        final uploadedUrl = await getFileUpload(
            img: fileBytes, onError: (err) => overlaySnackBar(message: err));

        if (uploadedUrl != null) {
          final profilePic = form.control("profilePhoto");

          if (profilePic.value != null &&
              profilePic.value != memberController.member!.profilePhoto) {
            await deleteBlob(
                img: profilePic.value,
                onError: (err) => overlaySnackBar(message: err));
          }

          profilePic.value = uploadedUrl;
          profilePic.markAsDirty();
          setState(() {});
        }
      } catch (e) {
        CustomLogger.error("Image upload error: $e");
        overlaySnackBar(message: "Failed to upload image", error: true);
      }
    }
  }

  void _removeImage() {
    final profilePic = form.control("profilePhoto");

    showActionConfirmation(
        title: 'Profile Image',
        context: context,
        onTap: () async {
          bool isDeleted = true;
          if (profilePic.value != memberController.member!.profilePhoto) {
            isDeleted = await deleteBlob(
                img: profilePic.value,
                onError: (err) => overlaySnackBar(message: err));
          }
          if (isDeleted) {
            setState(() {
              _image = null;
              profilePic.value = null;
              profilePic.markAsDirty();
            });
          }
        });
  }

  Future<bool> exitCheck() async {
    return !form.dirty
        ? Future.delayed(Duration.zero, () => true)
        : showPageExitDialog(
            context: context,
            onTap: () {
              memberController.resetState();

              final profilePic = form.control("profilePhoto");
              CustomLogger.debug("profile pic : ${profilePic.value} ");
              CustomLogger.debug(
                  "current pic : ${memberController.member!.profilePhoto} ");

              if (isValidProfile() &&
                  profilePic.value != memberController.member!.profilePhoto) {
                CustomLogger.debug("running inside");
                deleteBlob(
                    img: profilePic.value,
                    onError: (err) => overlaySnackBar(message: err));
              }

              // Reset controllers to original values
              _resetControllersToOriginalValues();

              // Reset form to original values
              _resetFormToOriginalValues();

              Get.back();
            });
  }

  @override
  Widget build(BuildContext context) {
    final profilePic = form.control("profilePhoto");
    final firstName = form.control("firstName");
    final lastName = form.control("lastName");
    final emailID = form.control("emailID");
    String truncateText(String text, int maxLength) {
      return text.length > maxLength
          ? text.substring(0, maxLength) + '...'
          : text;
    }

    bool hasProfilePicture = isValidProfile();
    final isDarkMode = Theme.of(context).brightness == Brightness.dark;

    return WillPopScope(
      onWillPop: exitCheck,
      child: Scaffold(
        backgroundColor: isDarkMode
            ? ColorConstantsdarkThemeT4.backgroundColor
            : ColorConstantsThemeT4.backgroundColor,
        appBar: AppBar(
          surfaceTintColor: Colors.transparent,
          elevation: 0,
          scrolledUnderElevation: 0,
          leading: widget.isNewUser
              ? null
              : IconButton(
                  icon: Icon(Icons.arrow_back_ios,
                      color: Theme.of(context).brightness == Brightness.light
                          ? ColorConstantsThemeT4.backgroundColor
                          : ColorConstantsdarkThemeT4.backgroundColor),
                  onPressed: () async {
                    if (isProfile && !widget.isNewUser) {
                      if (form.dirty) {
                        final shouldExit = await showPageExitDialog(
                            context: context,
                            onTap: () {
                              _resetControllersToOriginalValues();
                              _resetFormToOriginalValues();

                              // Clean up any unsaved profile image
                              final profilePic = form.control("profilePhoto");
                              if (isValidProfile() &&
                                  profilePic.value !=
                                      memberController.member!.profilePhoto) {
                                deleteBlob(
                                    img: profilePic.value,
                                    onError: (err) =>
                                        overlaySnackBar(message: err));
                              }

                              setState(() {
                                isProfile = false;
                                _image = null; // Reset the selected image
                              });

                              Navigator.of(context)
                                  .pop(true); // Close dialog and return true
                            });

                        if (shouldExit == true) {
                          // Dialog was confirmed, state is already reset above
                          return;
                        }
                      } else {
                        // No changes, just exit edit mode
                        setState(() {
                          isProfile = false;
                          _image = null;
                        });
                      }
                    } else {
                      // Normal back navigation
                      if (form.dirty) {
                        await exitCheck();
                      } else {
                        Navigator.pop(context);
                      }
                    }
                  },
                ),
          centerTitle: true,
          backgroundColor: Theme.of(context).brightness==Brightness.light?ColorConstantsThemeT4.primaryColorBottom:ColorConstantsdarkThemeT4.primaryColorBottom,
          title: Text(
            widget.isNewUser ? 'Profile' : 'Edit Profile',
            style: TextStyle(
              color: Theme.of(context).brightness == Brightness.light
                  ? ColorConstantsThemeT4.backgroundColor
                  : ColorConstantsdarkThemeT4.backgroundColor,
              fontSize: 18.sp,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
        body: ReactiveForm(
          formGroup: form,
          child: SingleChildScrollView(
            padding: EdgeInsets.only(bottom: 50.h),
            child: Column(
              children: [
                Stack(
                  children: [
                    Container(
                      width: double.infinity,
                      height: 200.h,
                      color: Theme.of(context).brightness == Brightness.light
                          ? Colors.white
                          : ColorConstantsdarkThemeT4.backgroundColor,
                    ),

                    Positioned(
                      left: 0,
                      child: ClipPath(
                        clipper: DiagonalClipper(),
                        child: Container(
                          width: MediaQuery.of(context).size.width,
                          height: 200.h,
                          color: Theme.of(context).brightness==Brightness.light?ColorConstantsThemeT4.primaryColorTop:ColorConstantsdarkThemeT4.primaryColorTop,
                        ),
                      ),
                    ),

                    // Profile Content
                    Container(
                      width: double.infinity,
                      padding: EdgeInsets.symmetric(vertical: 40.h),
                      child: Column(
                        children: [
                          ReactiveValueListenableBuilder(
                            formControl: profilePic,
                            builder: (context, control, _) {
                              return Stack(
                                children: [
                                  Container(
                                    height: 120.w,
                                    width: 120.w,
                                    child: CustomPaint(
                                      painter: HexagonPainter(
                                        borderColor: Theme.of(context).brightness==Brightness.light?ColorConstantsThemeT4.primaryColorBottom:ColorConstantsdarkThemeT4.primaryColorBottom,
                                        strokeWidth: 3.0,
                                      ),
                                      child: Container(
                                        margin: EdgeInsets.all(6.w),
                                        child: ClipPath(
                                          clipper: HexagonClipper(),
                                          child: Container(
                                            width: double.infinity,
                                            height: double.infinity,
                                            decoration: BoxDecoration(
                                              color: const Color(0xFFE8E8E8),
                                            ),
                                            child: hasProfilePicture
                                                ? CachedNetworkImage(
                                                    imageUrl: profilePic.value,
                                                    fit: BoxFit.cover,
                                                    placeholder:
                                                        (context, url) =>
                                                            Container(
                                                      color: const Color(
                                                          0xFFE8E8E8),
                                                      child: Center(
                                                        child:
                                                            customLoading()
                                                      ),
                                                    ),
                                                    errorWidget:
                                                        (context, url, error) =>
                                                            Container(
                                                      color: const Color(
                                                          0xFFE8E8E8),
                                                      child: Center(
                                                        child: Text(
                                                          "${firstNameController.text.isNotEmpty ? firstNameController.text[0].toUpperCase() : ''}${lastNameController.text.isNotEmpty ? lastNameController.text[0].toUpperCase() : ''}",
                                                          style: TextStyle(
                                                            fontFamily:
                                                                "Montserrat",
                                                            color: const Color(
                                                                0xFF999999),
                                                            fontWeight:
                                                                FontWeight.w400,
                                                            fontSize: 30.sp,
                                                          ),
                                                        ),
                                                      ),
                                                    ),
                                                  )
                                                : Center(
                                                    child: Text(
                                                      "${firstNameController.text.isNotEmpty ? firstNameController.text[0].toUpperCase() : ''}${lastNameController.text.isNotEmpty ? lastNameController.text[0].toUpperCase() : ''}",
                                                      style: TextStyle(
                                                        color: const Color(
                                                            0xFF999999),
                                                        fontWeight:
                                                            FontWeight.w400,
                                                        fontSize: 30.sp,
                                                      ),
                                                    ),
                                                  ),
                                          ),
                                        ),
                                      ),
                                    ),
                                  ),

                                  // Edit/Delete Icon - Only show in edit mode
                                  if (isProfile)
                                    Positioned(
                                      right: 20,
                                      top: 0,
                                      child: GestureDetector(
                                        onTap: hasProfilePicture
                                            ? _removeImage
                                            : _pickImage,
                                        child: Container(
                                          height: 28.w,
                                          width: 28.w,
                                          decoration: BoxDecoration(
                                            shape: BoxShape.rectangle,
                                            borderRadius:
                                                BorderRadius.circular(8.r),
                                            color: Colors.white,
                                            border: Border.all(
                                              color: Colors.white,
                                              width: 2.w,
                                            ),
                                          ),
                                          child: Center(
                                            child: Builder(
                                              builder: (context) {
                                                try {
                                                  return SvgPicture.asset(
                                                    hasProfilePicture
                                                        ? "lib/assets/icons/gold/delete.svg"
                                                        : "lib/assets/icons/gold/edit.svg",
                                                    color: hasProfilePicture
                                                        ? Colors.red
                                                        : Colors.black,
                                                    width: 16.w,
                                                    height: 16.w,
                                                    fit: BoxFit.contain,
                                                  );
                                                } catch (e) {
                                                  print("SVG Error: $e");
                                                  print(
                                                      "Trying to load: ${hasProfilePicture ? 'delete.svg' : 'edit.svg'}");
                                                  // Fallback to Material Icons
                                                  return Icon(
                                                    hasProfilePicture
                                                        ? Icons.delete_outline
                                                        : Icons.edit_outlined,
                                                    size: 16.w,
                                                    color: hasProfilePicture
                                                        ? Colors.red
                                                        : Colors.black,
                                                  );
                                                }
                                              },
                                            ),
                                          ),
                                        ),
                                      ),
                                    ),
                                ],
                              );
                            },
                          ),

                          SizedBox(height: 20.h),

                          // Helper method - Add this at the top of your _ProfileEditScreenState class

// Replace your existing name display Container with this:
                          Builder(
                            builder: (context) {
                              final displayText =
                                  '${firstNameController.text} ${lastNameController.text}'
                                      .trim();
                              final shouldAddPadding = displayText.length >= 20;

                              return Padding(
                                padding: EdgeInsets.symmetric(
                                  horizontal: shouldAddPadding ? 60.w : 0.0,
                                ),
                                child: Text(
                                  displayText,
                                  overflow: TextOverflow.ellipsis,
                                  maxLines: shouldAddPadding ? 4 : 2,
                                  textAlign: TextAlign.center,
                                  style: TextStyle(
                                    color: Theme.of(context).brightness==Brightness.light?ColorConstantsThemeT4.primaryColorBottom:ColorConstantsdarkThemeT4.primaryColorBottom,
                                    fontFamily: "Montserrat",
                                    fontSize: 20.sp,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                              );
                            },
                          ),

                          SizedBox(height: 2.h),

                          Text(
                            '+91 ${phoneController.text}',
                            style: TextStyle(
                              color: Theme.of(context).brightness ==
                                      Brightness.light
                                  ? ColorConstantsThemeT4.textPrimary
                                  : ColorConstantsdarkThemeT4.textPrimary,
                              fontSize: 14.sp,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                Padding(
                  padding: EdgeInsets.all(16.w),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _buildFieldLabel("First name"),
                      SizedBox(height: 8.h),
                      ReactiveTextField(
                        readOnly: !isProfile,
                        formControlName: 'firstName',
                        onChanged: (control) {
                          if (!isProfile) return;
                          int cursorPosition =
                              firstNameController.selection.baseOffset;
                          firstNameController.text = (control.value as String)
                              .replaceAll(RegExp(r'[^a-zA-Z\s]'), '')
                              .replaceAll(RegExp(r'\s+'), ' ');

                          if (firstNameController.text.length > 50) {
                            firstNameController.text = (control.value as String)
                                .substring(
                                    0, (control.value as String).length - 1);
                          }

                          if (cursorPosition >
                              firstNameController.text.length) {
                            cursorPosition = firstNameController.text.length;
                          }

                          firstNameController.selection =
                              TextSelection.fromPosition(
                            TextPosition(offset: cursorPosition),
                          );

                          firstName.value = firstNameController.text;
                          setState(() {}); // Update the name display
                        },
                        controller: firstNameController,
                        validationMessages: isProfile
                            ? {
                                ValidationMessage.required: (_) =>
                                    "Enter first name",
                                ValidationMessage.pattern: (_) =>
                                    "Enter at least 3 characters",
                              }
                            : {},
                        decoration:
                            _buildInputDecoration('Enter your first name'),
                      ),
                      SizedBox(height: 20.h),
                      _buildFieldLabel("Last name"),
                      SizedBox(height: 8.h),
                      ReactiveTextField(
                        readOnly: !isProfile,
                        formControlName: 'lastName',
                        onChanged: (control) {
                          if (!isProfile) return;
                          int cursorPosition =
                              lastNameController.selection.baseOffset;
                          lastNameController.text = (control.value as String)
                              .replaceAll(RegExp(r'[^a-zA-Z\s]'), '')
                              .replaceAll(RegExp(r'\s+'), ' ');

                          if (lastNameController.text.length > 50) {
                            lastNameController.text = (control.value as String)
                                .substring(
                                    0, (control.value as String).length - 1);
                          }

                          if (cursorPosition > lastNameController.text.length) {
                            cursorPosition = lastNameController.text.length;
                          }

                          lastNameController.selection =
                              TextSelection.fromPosition(
                            TextPosition(offset: cursorPosition),
                          );

                          lastName.value = lastNameController.text;
                          setState(() {});
                        },
                        controller: lastNameController,
                        validationMessages: isProfile
                            ? {
                                ValidationMessage.required: (_) =>
                                    "Enter last name",
                                ValidationMessage.pattern: (_) =>
                                    "Enter at least 3 characters",
                              }
                            : {},
                        decoration:
                            _buildInputDecoration('Enter your last name'),
                      ),
                      SizedBox(height: 20.h),
                      _buildFieldLabel("Email Id"),
                      SizedBox(height: 8.h),
                      ReactiveTextField(
                        readOnly:
                            !isProfile, // Make field read-only based on edit mode
                        formControlName: 'emailID',
                        onChanged: (control) {
                          if (!isProfile)
                            return; // Only allow changes in edit mode
                          int cursorPosition =
                              emailController.selection.baseOffset;
                          emailController.text = (control.value as String)
                              .trim()
                              .replaceAll(RegExp(r'/\s+/g'), '');

                          if (cursorPosition > emailController.text.length) {
                            cursorPosition = emailController.text.length;
                          }

                          emailController.selection =
                              TextSelection.fromPosition(
                            TextPosition(offset: cursorPosition),
                          );

                          emailID.value = emailController.text;
                        },
                        controller: emailController,
                        validationMessages: isProfile
                            ? {
                                ValidationMessage.email: (_) =>
                                    "Enter valid Email ID",
                                ValidationMessage.required: (_) =>
                                    "Enter valid Email ID",
                              }
                            : {},
                        decoration: _buildInputDecoration('Enter your email'),
                      ),
                      SizedBox(height: 40.h),
                      ReactiveFormConsumer(
                          builder: (context, formGroup, child) {
                        final isValid = formGroup.valid && formGroup.dirty;

                        return Column(
                          children: [
                            // Edit/Save Button
                            Container(
                              width: double.infinity,
                              child: customElevatedButton(
                                useGradient: true, // Always show gradient
                                isDisabled: isProfile
                                    ? !isValid
                                    : false, // Disable save button when in edit mode and form is invalid
                                onTap: isProfile
                                    ? (isValid
                                        ? () {
                                            if (formGroup.invalid) {
                                              formGroup.controls
                                                  .forEach((key, control) {
                                                control.markAsDirty();
                                                control.markAsTouched();
                                                control
                                                    .updateValueAndValidity();
                                              });
                                              return;
                                            }

                                            if (!formGroup.dirty) {
                                              return;
                                            }

                                            final member = MemberModel.fromJson(
                                                memberController.member!
                                                    .toJson());

                                            member.firstName =
                                                firstName.value.trim();
                                            member.lastName =
                                                lastName.value.trim();
                                            member.emailId =
                                                emailID.value.trim();
                                            member.profilePhoto =
                                                profilePic.value ?? "";

                                            overlayLoading(memberController
                                                .editMemberProfile(
                                                    savedMember: member,
                                                    onError: (msg) =>
                                                        overlaySnackBar(
                                                            message: msg,
                                                            error: true),
                                                    onSuccess: widget.isNewUser
                                                        ? () => Get.offAll(
                                                            () => HomePage())
                                                        : () {
                                                            Get.back();
                                                          }));

                                            setState(() {
                                              isProfile = false;
                                            });
                                          }
                                        : () {})
                                    : () {
                                        setState(() {
                                          isProfile = true;
                                        });
                                      },
                                text: isProfile ? "Save" : "Edit Profile",
                              ),
                            ),

                            SizedBox(height: 15.h),

                            if (!isProfile && !widget.isNewUser)
                              Divider(
                                color: Theme.of(context).brightness ==
                                        Brightness.light
                                    ? Colors.grey[300]
                                    : Colors.grey[600],
                              ),

                            SizedBox(height: 15.h),

                            if (!widget.isNewUser && !isProfile)
                              Container(
                                width: double.infinity,
                                child: ElevatedButton(
                                  onPressed: () {
                                    showActionConfirmation(
                                        mainTitle:
                                            "Are you sure you want to delete your account?",
                                        onTap: () {
                                          final MemberController controller =
                                              Get.find();
                                          controller.deleteMember(
                                              onError: (err) => overlaySnackBar(
                                                  message: err, error: true),
                                              onSuccess: () => Get.offAll(
                                                  () => GetStarted()));
                                        },
                                        context: context);
                                  },
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: const Color(0xFFFFE8E6),
                                    foregroundColor: const Color(0xFFC50000),
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(8.r),
                                    ),
                                    padding: EdgeInsets.symmetric(vertical: 16),
                                  ),
                                  child: Text(
                                    'Delete account',
                                    style: TextStyle(
                                      fontSize: 16.sp,
                                      fontFamily: "Montserrat",
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                ),
                              ),

                            if (widget.isNewUser)
                              Container(
                                width: double.infinity,
                                height: 42,
                                child: customOutlineButton(
                                  isRounded: true,
                                  text: "Skip Now",
                                  outlineColor:Theme.of(context).brightness==Brightness.light? ColorConstantsThemeT4.primaryColorBottom:ColorConstantsdarkThemeT4.primaryColorBottom,
                                  onTap: () => Get.offAll(() => HomePage()),
                                ),
                              ),
                          ],
                        );
                      }),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildFieldLabel(String label) {
    return Row(
      children: [
        Text(
          label,
          style: TextStyle(
              fontSize: 14.sp,
              fontWeight: FontWeight.w500,
              color: Theme.of(context).brightness == Brightness.light
                  ? Colors.black87
                  : Colors.white,
              fontFamily: "Montserrat"),
        ),
        const Text(
          " *",
          style: TextStyle(
            color: Colors.red,
            fontWeight: FontWeight.bold,
          ),
        ),
      ],
    );
  }

  InputDecoration _buildInputDecoration(String hint) {
    return InputDecoration(
      hintText: hint,
      hintStyle: TextStyle(
        color: Colors.grey[400],
        fontSize: 14.sp,
      ),
      contentPadding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 16.h),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12.r),
        borderSide: BorderSide(
            color: isProfile
                ? Colors.grey[300]!
                : Colors.grey[300]!.withOpacity(0.6),
            width: 1.w),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12.r),
        borderSide: BorderSide(
            color: isProfile
                ? Colors.grey[300]!
                : Colors.grey[300]!.withOpacity(0.6),
            width: 1.w),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12.r),
        borderSide: BorderSide(
            color: isProfile
                ?  ColorConstantsThemeT4.primaryColorBottom
                : Colors.grey[300]!.withOpacity(0.6),
            width: 2.w),
      ),
      errorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12.r),
        borderSide: BorderSide(color: Colors.red, width: 1.w),
      ),
      focusedErrorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12.r),
        borderSide: BorderSide(color: Colors.red, width: 2.w),
      ),
    );
  }

  void _resetControllersToOriginalValues() {
    firstNameController.text = memberController.member?.firstName ?? "";
    lastNameController.text = memberController.member?.lastName ?? "";
    emailController.text = memberController.member?.emailId ?? "";
    phoneController.text = memberController.member?.mobileNo ?? "";
  }

// Add this helper method to reset form
  void _resetFormToOriginalValues() {
    final firstName = form.control("firstName");
    final lastName = form.control("lastName");
    final emailID = form.control("emailID");
    final profilePic = form.control("profilePhoto");

    firstName.value = memberController.member?.firstName ?? "";
    lastName.value = memberController.member?.lastName ?? "";
    emailID.value = memberController.member?.emailId ?? "";
    profilePic.value = memberController.member?.profilePhoto.isNotEmpty == true
        ? memberController.member!.profilePhoto
        : null;

    // Mark form as pristine
    form.markAsPristine();
  }
}

class DiagonalClipper extends CustomClipper<Path> {
  @override
  Path getClip(Size size) {
    final path = Path();
    path.moveTo(size.width, 0);
    path.lineTo(0, size.height);
    path.lineTo(0, 0);
    path.close();
    return path;
  }

  @override
  bool shouldReclip(CustomClipper<Path> oldClipper) => false;
}

class HexagonPainter extends CustomPainter {
  final Color borderColor;
  final Color? fillColor;
  final double strokeWidth;

  HexagonPainter({
    this.borderColor = const Color(0xFFF0E089),
    this.fillColor,
    this.strokeWidth = 3.0,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint();

    if (fillColor != null) {
      paint.color = fillColor!;
      paint.style = PaintingStyle.fill;
      canvas.drawPath(_createHexagonPath(size), paint);
    }

    paint.color = borderColor;
    paint.style = PaintingStyle.stroke;
    paint.strokeWidth = strokeWidth;
    canvas.drawPath(_createHexagonPath(size), paint);
  }

  Path _createHexagonPath(Size size) {
    final path = Path();
    final centerX = size.width / 2;
    final centerY = size.height / 2;
    final radius = (size.width / 2) - (strokeWidth / 2);

    for (int i = 0; i < 6; i++) {
      final angle = (i * 60 - 90) * (3.14159 / 180);
      final x = centerX + radius * cos(angle);
      final y = centerY + radius * sin(angle);

      if (i == 0) {
        path.moveTo(x, y);
      } else {
        path.lineTo(x, y);
      }
    }

    path.close();
    return path;
  }

  @override
  bool shouldRepaint(CustomPainter oldDelegate) => false;
}

class HexagonClipper extends CustomClipper<Path> {
  @override
  Path getClip(Size size) {
    final path = Path();
    final centerX = size.width / 2;
    final centerY = size.height / 2;
    final radius = size.width / 2;

    for (int i = 0; i < 6; i++) {
      final angle = (i * 60 - 90) * (3.14159 / 180);
      final x = centerX + radius * cos(angle);
      final y = centerY + radius * sin(angle);

      if (i == 0) {
        path.moveTo(x, y);
      } else {
        path.lineTo(x, y);
      }
    }

    path.close();
    return path;
  }

  @override
  bool shouldReclip(CustomClipper<Path> oldClipper) => false;
}
