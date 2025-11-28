import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/svg.dart';
import 'package:get/get.dart';
import 'package:image_picker/image_picker.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:new_big_boss/templates/luxe/background_screen.dart';
import 'package:new_big_boss/templates/luxe/widgets/modal_sheets.dart';
import 'package:new_big_boss/utils/mini_func.dart';
import 'package:reactive_forms/reactive_forms.dart';
import 'package:new_big_boss/constants/color_constants.dart';
import 'package:new_big_boss/controller/member_controller.dart';
import 'package:new_big_boss/models/member_model.dart';
import '../../../../../utils/custom_logger.dart';
import '../../../widgets/custom_snackbar.dart';
import 'package:new_big_boss/templates/luxe/widgets/modal_sheets.dart'
    as modalSheets;
import '../../../widgets/mini_widget.dart';
import '../../home/home_page.dart';

class EditProfilePage extends StatefulWidget {
  final bool isNewUser;
  const EditProfilePage({Key? key, this.isNewUser = false}) : super(key: key);

  @override
  State<EditProfilePage> createState() => _ProfileEditScreenState();
}

class _ProfileEditScreenState extends State<EditProfilePage> {
  File? _image;
  final MemberController memberController = Get.find();
  late FormGroup form;

  bool isProfile = false;

  late TextEditingController firstNameController;
  late TextEditingController lastNameController;
  late TextEditingController emailController;
  late TextEditingController phoneController;

  // Store original values for reset
  late String originalFirstName;
  late String originalLastName;
  late String originalEmail;
  late String originalProfilePhoto;

  @override
  void initState() {
    super.initState();

    // Store original values
    originalFirstName = memberController.member?.firstName ?? "";
    originalLastName = memberController.member?.lastName ?? "";
    originalEmail = memberController.member?.emailId ?? "";
    originalProfilePhoto = memberController.member?.profilePhoto ?? "";

    firstNameController = TextEditingController(text: originalFirstName);
    lastNameController = TextEditingController(text: originalLastName);
    emailController = TextEditingController(text: originalEmail);
    phoneController =
        TextEditingController(text: memberController.member?.mobileNo ?? "");

    // Check if fields are empty and set isProfile accordingly
    bool hasEmptyFields = _checkIfFieldsAreEmpty();
    isProfile = hasEmptyFields;

    form = FormGroup({
      'profilePhoto': FormControl<dynamic>(
          value: originalProfilePhoto.isNotEmpty ? originalProfilePhoto : null),
      'firstName': FormControl<String>(value: originalFirstName, validators: [
        Validators.required,
        Validators.pattern(r'^(?=\S)(?=\S.*\S).{3,}$')
      ]),
      'lastName': FormControl<String>(value: originalLastName, validators: [
        Validators.required,
        Validators.pattern(r'^(?=\S)(?=\S.*\S).{3,}$')
      ]),
      'emailID': FormControl<String>(
          value: originalEmail,
          validators: [Validators.required, Validators.email]),
    });
  }

  // Method to check if essential fields are empty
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

  // Method to reset form to original values
  void _resetFormToOriginalValues() {
    // Reset form controls
    form.control('firstName').value = originalFirstName;
    form.control('lastName').value = originalLastName;
    form.control('emailID').value = originalEmail;
    form.control('profilePhoto').value =
        originalProfilePhoto.isNotEmpty ? originalProfilePhoto : null;

    // Reset text controllers
    firstNameController.text = originalFirstName;
    lastNameController.text = originalLastName;
    emailController.text = originalEmail;

    // Reset form state
    form.markAsPristine();
    form.markAsUntouched();

    // Reset image
    _image = null;

    // Clean up any temporary uploaded images if user uploaded but didn't save
    final profilePic = form.control("profilePhoto");
    if (profilePic.value != null &&
        profilePic.value != originalProfilePhoto &&
        profilePic.value is String &&
        (profilePic.value as String).isNotEmpty) {
      deleteBlob(
        img: profilePic.value,
        onError: (err) => overlaySnackBar(message: err),
      );
    }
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

          // Clean up previous temporary image if exists
          if (profilePic.value != null &&
              profilePic.value != originalProfilePhoto) {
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

    showConfirmation(onTap: () async {
      bool isDeleted = true;

      // Only delete from server if it's not the original image
      if (profilePic.value != originalProfilePhoto) {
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
        : modalSheets.showPageExitBottomSheet(
            context: context,
            onTap: () {
              memberController.resetState();

              final profilePic = form.control("profilePhoto");
              CustomLogger.debug("profile pic : ${profilePic.value} ");
              CustomLogger.debug("original pic : $originalProfilePhoto");

              if (isValidProfile() &&
                  profilePic.value != originalProfilePhoto) {
                CustomLogger.debug("running inside");
                deleteBlob(
                  img: profilePic.value,
                  onError: (err) => overlaySnackBar(message: err),
                );
              }

              Get.back();
            },
          );
  }

  InputDecoration getInputDecoration(String label) => InputDecoration(
        labelText: label,
        labelStyle: TextStyle(
          color: Theme.of(context).brightness == Brightness.light
              ? ColorConstantsThemeT3.subtextColor
              : ColorConstantsdarkThemeT3.subtextColor,
        ),
        floatingLabelStyle: TextStyle(
          color: Theme.of(context).brightness == Brightness.light
              ? ColorConstantsThemeT3.primaryColor
              : ColorConstantsdarkThemeT3.primaryColor,
        ),
        enabledBorder: UnderlineInputBorder(
          borderSide: BorderSide(
            color: isProfile
                ? (Theme.of(context).brightness == Brightness.light
                    ? ColorConstantsThemeT3.disabledColor.withOpacity(0.4)
                    : ColorConstantsdarkThemeT3.subtextColor)
                : (Theme.of(context).brightness == Brightness.light
                    ? ColorConstantsThemeT3.disabledColor.withOpacity(0.4)
                    : ColorConstantsdarkThemeT3.subtextColor),
          ),
        ),
        focusedBorder: UnderlineInputBorder(
          borderSide: BorderSide(
            color: isProfile
                ? (Theme.of(context).brightness == Brightness.light
                    ? ColorConstantsThemeT3.disabledColor.withOpacity(0.4)
                    : ColorConstantsdarkThemeT3.subtextColor)
                : (Theme.of(context).brightness == Brightness.light
                    ? ColorConstantsThemeT3.disabledColor.withOpacity(0.4)
                    : ColorConstantsdarkThemeT3.subtextColor),
          ),
        ),
        errorBorder: isProfile
            ? const UnderlineInputBorder(
                borderSide: BorderSide(
                  color: Colors.red,
                  width: 1.0,
                ),
              )
            : UnderlineInputBorder(
                borderSide: BorderSide(
                  color: Theme.of(context).brightness == Brightness.light
                      ? ColorConstantsThemeT3.subtextColor
                      : ColorConstantsdarkThemeT3.subtextColor,
                ),
              ),
        focusedErrorBorder: isProfile
            ? const UnderlineInputBorder(
                borderSide: BorderSide(
                  color: Colors.red,
                  width: 2.0,
                ),
              )
            : UnderlineInputBorder(
                borderSide: BorderSide(
                  color: Theme.of(context).brightness == Brightness.light
                      ? ColorConstantsThemeT3.subtextColor
                      : ColorConstantsdarkThemeT3.subtextColor,
                ),
              ),
      );

  @override
  Widget build(BuildContext context) {
    final profilePic = form.control("profilePhoto");
    final firstName = form.control("firstName");
    final lastName = form.control("lastName");
    final emailID = form.control("emailID");
    final FocusNode nameFocusNode = FocusNode();

    bool hasProfilePicture = isValidProfile();

    return Backgroundscreen(
      page: SafeArea(
        child: Scaffold(
          backgroundColor: Theme.of(context).brightness == Brightness.light
              ? ColorConstantsThemeT3.backgroundBoxColor
              : ColorConstantsdarkThemeT3.primartdarkColor,
          body: ReactiveForm(
            formGroup: form,
            child: Stack(
              clipBehavior: Clip.none,
              children: [
                Container(
                  height: 100.h,
                  decoration: BoxDecoration(
                    color: Theme.of(context).brightness == Brightness.light
                        ? ColorConstantsThemeT3.primaryColor
                        : ColorConstantsdarkThemeT3.backgroundBoxColor,
                    borderRadius: const BorderRadius.only(
                      bottomLeft: Radius.circular(30),
                      bottomRight: Radius.circular(30),
                    ),
                  ),
                ),

                Positioned(
                  top: 100.h,
                  left: 0,
                  right: 0,
                  bottom: 0,
                  child: SingleChildScrollView(
                    padding: EdgeInsets.only(
                        top: 60.h, left: 20.w, right: 20.h, bottom: 20.h),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        SizedBox(height: 8.h),
                        ReactiveTextField(
                          readOnly: !isProfile,
                          decoration: getInputDecoration("Name"),
                          formControlName: 'firstName',
                          style: TextStyle(
                            fontFamily: "Lato",
                            fontSize: 16.sp,
                            color:
                                Theme.of(context).brightness == Brightness.light
                                    ? ColorConstantsThemeT3.textColor
                                    : ColorConstantsdarkThemeT3.textColor,
                          ),
                          onChanged: (control) {
                            if (!isProfile) return;
                            int cursorPosition =
                                firstNameController.selection.baseOffset;
                            firstNameController.text = (control.value as String)
                                .replaceAll(RegExp(r'[^a-zA-Z\s]'), '')
                                .replaceAll(RegExp(r'\s+'), ' ');

                            if (firstNameController.text.length > 50) {
                              firstNameController.text =
                                  (control.value as String).substring(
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
                        ),
                        SizedBox(height: 15.h),
                        ReactiveTextField(
                          decoration: getInputDecoration("Last name"),
                          readOnly: !isProfile,
                          formControlName: 'lastName',
                          style: TextStyle(
                            fontFamily: "Lato",
                            fontSize: 16.sp,
                            color:
                                Theme.of(context).brightness == Brightness.light
                                    ? ColorConstantsThemeT3.textColor
                                    : ColorConstantsdarkThemeT3.textColor,
                          ),
                          onChanged: (control) {
                            if (!isProfile) return;
                            int cursorPosition =
                                lastNameController.selection.baseOffset;
                            lastNameController.text = (control.value as String)
                                .replaceAll(RegExp(r'[^a-zA-Z\s]'), '')
                                .replaceAll(RegExp(r'\s+'), ' ');

                            if (lastNameController.text.length > 50) {
                              lastNameController.text =
                                  (control.value as String).substring(
                                      0, (control.value as String).length - 1);
                            }

                            if (cursorPosition >
                                lastNameController.text.length) {
                              cursorPosition = lastNameController.text.length;
                            }

                            lastNameController.selection =
                                TextSelection.fromPosition(
                              TextPosition(offset: cursorPosition),
                            );

                            lastName.value = lastNameController.text;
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
                        ),
                        SizedBox(height: 15.h),
                        ReactiveTextField(
                          decoration: getInputDecoration("Email ID"),
                          readOnly: !isProfile,
                          formControlName: 'emailID',
                          style: TextStyle(
                            fontFamily: "Lato",
                            fontSize: 16.sp,
                            color:
                                Theme.of(context).brightness == Brightness.light
                                    ? ColorConstantsThemeT3.textColor
                                    : ColorConstantsdarkThemeT3.textColor,
                          ),
                          onChanged: (control) {
                            if (!isProfile) return;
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
                          // Only show validation messages when in save mode
                          validationMessages: isProfile
                              ? {
                                  ValidationMessage.email: (_) =>
                                      "Enter valid Email ID",
                                  ValidationMessage.required: (_) =>
                                      "Enter valid Email ID",
                                }
                              : {},
                        ),
                        SizedBox(height: 15.h),
                        TextField(
                          decoration: getInputDecoration("Mobile number"),
                          style: TextStyle(
                            fontFamily: "Lato",
                            fontSize: 16.sp,
                            color:
                                Theme.of(context).brightness == Brightness.light
                                    ? ColorConstantsThemeT3.textColor
                                    : ColorConstantsdarkThemeT3.textColor,
                          ),
                          controller: phoneController,
                          readOnly:
                              memberController.member!.isRegisteredByMobile,
                          onTap: () {
                            if (!(memberController
                                .member!.isRegisteredByMobile)) {
                              showChangeMobileNo(context);
                            }
                          },
                        ),
                        SizedBox(height: 25.h),
                        ReactiveFormConsumer(
                            builder: (context, formGroup, child) {
                          final isValid = formGroup.valid && formGroup.dirty;
                          return Column(
                            children: [
                              customElevatedButton(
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

                                              final member =
                                                  MemberModel.fromJson(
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

                                              // FIXED: Switch to edit mode IMMEDIATELY when save is clicked
                                              setState(() {
                                                isProfile = false;
                                              });

                                              overlayLoading(memberController
                                                  .editMemberProfile(
                                                      savedMember: member,
                                                      onError: (msg) =>
                                                          overlaySnackBar(
                                                              message: msg,
                                                              error: true),
                                                      onSuccess: widget
                                                              .isNewUser
                                                          ? () => Get.offAll(
                                                              () => HomePage())
                                                          : () {
                                                              // Update original values after successful save
                                                              originalFirstName =
                                                                  member
                                                                      .firstName;
                                                              originalLastName =
                                                                  member
                                                                      .lastName;
                                                              originalEmail =
                                                                  member
                                                                      .emailId;
                                                              originalProfilePhoto =
                                                                  member
                                                                      .profilePhoto;

                                                              Get.back();
                                                            }));
                                            }
                                          : () {})
                                      : () {
                                          setState(() {
                                            isProfile = true;
                                          });
                                        },
                                  backColor: Theme.of(context).brightness ==
                                          Brightness.light
                                      ? ColorConstantsThemeT3.primaryColor
                                          .withOpacity(isProfile
                                              ? (isValid ? 1 : 0.5)
                                              : 1)
                                      : ColorConstantsdarkThemeT3.primaryColor
                                          .withOpacity(isProfile
                                              ? (isValid ? 1 : 0.5)
                                              : 1),
                                  text: isProfile ? "Save" : "Edit",
                                  textColor: Theme.of(context).brightness ==
                                          Brightness.light
                                      ? ColorConstantsdarkThemeT3.textColor
                                      : ColorConstantsThemeT3.textColor),
                              SizedBox(height: 15.h),
                              Visibility(
                                visible: !isProfile,
                                child: Divider(
                                  color: Theme.of(context).brightness ==
                                          Brightness.light
                                      ? ColorConstantsThemeT3.dividerColor
                                      : ColorConstantsdarkThemeT3.textColor,
                                ),
                              ),
                              SizedBox(height: 15.h),
                              if (!widget.isNewUser)
                                Visibility(
                                    visible: !isProfile,
                                    child: SizedBox(
                                      height: 47.h,
                                      width: 320.w,
                                      child: ElevatedButton(
                                        onPressed: () {
                                          if (!widget.isNewUser) {
                                            showNewDeleteAccount(context);
                                          } else {
                                            Get.back();
                                          }
                                        },
                                        style: ButtonStyle(
                                          backgroundColor:
                                              WidgetStateProperty.all(
                                                  Theme.of(context)
                                                              .brightness ==
                                                          Brightness.light
                                                      ? const Color(0xFFFFE8E6)
                                                      : const Color(0xFFFFBEBA)
                                                          .withOpacity(0.2)),
                                          foregroundColor:
                                              WidgetStateProperty.all(
                                            Theme.of(context).brightness ==
                                                    Brightness.light
                                                ? ColorConstantsThemeT3
                                                    .deleteIconColor
                                                : ColorConstantsdarkThemeT3
                                                    .deleteIconColor,
                                          ),
                                          side: WidgetStateProperty.all(
                                            Theme.of(context).brightness ==
                                                    Brightness.dark
                                                ? BorderSide(
                                                    color:
                                                        ColorConstantsdarkThemeT3
                                                            .deleteIconColor,
                                                    width: 1.h)
                                                : BorderSide.none,
                                          ),
                                          elevation: WidgetStateProperty.all(
                                              0), // This removes the shadow
                                          shape: WidgetStateProperty.all(
                                            RoundedRectangleBorder(
                                              borderRadius:
                                                  BorderRadius.circular(8),
                                            ),
                                          ),
                                          padding: WidgetStateProperty.all(
                                            const EdgeInsets.symmetric(
                                                horizontal: 24, vertical: 12),
                                          ),
                                        ),
                                        child: Text(
                                          "Delete account",
                                          style: TextStyle(
                                            fontSize: 14.sp,
                                            fontWeight: FontWeight.w800,
                                            color:
                                                Theme.of(context).brightness ==
                                                        Brightness.light
                                                    ? ColorConstantsThemeT3
                                                        .deleteIconColor
                                                    : ColorConstantsdarkThemeT3
                                                        .deleteIconColor,
                                          ),
                                        ),
                                      ),
                                    )),
                              if (widget.isNewUser)
                                SizedBox(
                                  height: 42.h,
                                  width: 320.w,
                                  child: customOutlineButton(
                                      isRounded: true,
                                      text: "Skip Now",
                                      outlineColor: Theme.of(context)
                                                  .brightness ==
                                              Brightness.light
                                          ? ColorConstantsThemeT3.primaryColor
                                          : ColorConstantsdarkThemeT3
                                              .primaryColor,
                                      onTap: () =>
                                          Get.offAll(() => HomePage())),
                                ),
                            ],
                          );
                        }),
                      ],
                    ),
                  ),
                ),

                // Header content
                Column(
                  children: [
                    Padding(
                      padding: EdgeInsets.only(top: 8.h),
                      child: Row(
                        children: [
                          if (!widget.isNewUser)
                            IconButton(
                              onPressed: () {
                                setState(() {
                                  if (isProfile) {
                                    // Reset form to original values and switch back to edit mode
                                    _resetFormToOriginalValues();
                                    isProfile = false;
                                  } else {
                                    Get.back();
                                  }
                                });
                              },
                              icon: Padding(
                                padding: EdgeInsets.only(left: 12.w),
                                child: SvgPicture.asset(
                                  height: 15.h,
                                  width: 15.w,
                                  "lib/assets/icons/luxe/arrow_back.svg",
                                  color: Theme.of(context).brightness ==
                                          Brightness.light
                                      ? ColorConstantsThemeT3.backgroundBoxColor
                                      : ColorConstantsdarkThemeT3.textColor,
                                ),
                              ),
                            ),
                          SizedBox(width: 90.w),
                          if (!widget.isNewUser)
                            Text(
                              "Edit profile",
                              style: TextStyle(
                                fontFamily: "Lato",
                                color: Theme.of(context).brightness ==
                                        Brightness.light
                                    ? ColorConstantsThemeT3.backgroundBoxColor
                                    : ColorConstantsdarkThemeT3.textColor,
                                fontSize: 18.sp,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          SizedBox(width: 20.w),
                          if (widget.isNewUser)
                            Padding(
                              padding: EdgeInsets.only(left: 40.w),
                              child: Text(
                                "Profile",
                                style: TextStyle(
                                  fontFamily: "Lato",
                                  color: Theme.of(context).brightness ==
                                          Brightness.light
                                      ? ColorConstantsThemeT3.backgroundBoxColor
                                      : ColorConstantsdarkThemeT3.textColor,
                                  fontSize: 18.sp,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                        ],
                      ),
                    ),
                  ],
                ),

                Positioned(
                  top: 50.h,
                  left: 0,
                  right: 0,
                  child: Center(
                    child: Stack(
                      clipBehavior: Clip.none,
                      children: [
                        Container(
                          height: 114.h,
                          width: 120.w,
                          decoration: BoxDecoration(
                            shape: BoxShape.rectangle,
                            borderRadius: BorderRadius.circular(70.r),
                            color: Theme.of(context).brightness ==
                                    Brightness.light
                                ? ColorConstantsThemeT3.primaryColor
                                : ColorConstantsdarkThemeT3.backgroundBoxColor,
                          ),
                        ),
                        Positioned(
                          top: 16.h,
                          left: 10.w,
                          child: ReactiveValueListenableBuilder(
                            formControl: profilePic,
                            builder: (context, control, _) {
                              return Container(
                                width: 100.w,
                                height: 88.h,
                                decoration: BoxDecoration(
                                  shape: BoxShape.circle,
                                  gradient: Theme.of(context).brightness ==
                                          Brightness.light
                                      ? ColorConstantsThemeT3.loginGradient
                                      : ColorConstantsdarkThemeT3
                                          .primaryGradient,
                                  // const LinearGradient(
                                  //   begin: Alignment.topCenter,
                                  //   end: Alignment.bottomCenter,
                                  //   colors: [
                                  //     Color(0xFF65EBB7),
                                  //     Color(0xFF0079A6)
                                  //   ],
                                  // ),
                                  border: Border.all(
                                      color: ColorConstantsThemeT3
                                          .backgroundBoxColor,
                                      width: 3),
                                ),
                                child: hasProfilePicture
                                    ? CircleAvatar(
                                        radius: 33.r,
                                        backgroundColor: Theme.of(context)
                                                    .brightness ==
                                                Brightness.light
                                            ? ColorConstantsThemeT3.primaryColor
                                            : ColorConstantsdarkThemeT3
                                                .primaryColor,
                                        backgroundImage: hasProfilePicture
                                            ? CachedNetworkImageProvider(
                                                profilePic.value)
                                            : null,
                                      )
                                    : Center(
                                        child: Text(
                                          "${firstNameController.text.isNotEmpty ? firstNameController.text[0].toUpperCase() : ''}${lastNameController.text.isNotEmpty ? lastNameController.text[0].toUpperCase() : ''}",
                                          style: TextStyle(
                                            color: Colors.white,
                                            fontWeight: FontWeight.bold,
                                            fontSize: 30.sp,
                                          ),
                                        ),
                                      ),
                              );
                            },
                          ),
                        ),
                        Visibility(
                          visible: isProfile,
                          child: Positioned(
                            right: 11.w,
                            top: 9.h,
                            child: ReactiveValueListenableBuilder(
                              formControl: profilePic,
                              builder: (context, control, _) {
                                final hasImage = control.value != null &&
                                    control.value is String &&
                                    (control.value as String).isNotEmpty;

                                return GestureDetector(
                                  onTap: hasImage ? _removeImage : _pickImage,
                                  child: Container(
                                    padding: EdgeInsets.all(8.r),
                                    decoration: const BoxDecoration(),
                                    child: SvgPicture.asset(
                                      hasImage
                                          ? "lib/assets/icons/luxe/delete.svg"
                                          : "lib/assets/icons/luxe/edit.svg",
                                    ),
                                  ),
                                );
                              },
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
