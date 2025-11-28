import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/svg.dart';
import 'package:get/get.dart';
import 'package:image_picker/image_picker.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:new_big_boss/templates/modern/pages/home/home_page.dart';
import 'package:new_big_boss/templates/modern/widgets/cutom_snackbar.dart';
import 'package:new_big_boss/templates/modern/widgets/mini_widget.dart';
import 'package:new_big_boss/templates/modern/widgets/modal_sheets.dart';
import 'package:new_big_boss/utils/mini_func.dart';
import 'package:reactive_forms/reactive_forms.dart';
import 'package:new_big_boss/constants/color_constants.dart';
import 'package:new_big_boss/controller/member_controller.dart';
import 'package:new_big_boss/templates/modern/widgets/app_bar.dart';
import 'package:new_big_boss/models/member_model.dart';

import 'package:new_big_boss/utils/custom_logger.dart';

class EditProfilePage extends StatefulWidget {
  final bool isNewUser;
  const EditProfilePage({Key? key, this.isNewUser = false}) : super(key: key);

  @override
  State<EditProfilePage> createState() => _EditProfilePageState();
}

class _EditProfilePageState extends State<EditProfilePage> {
  File? _image;
  final MemberController memberController = Get.find();
  late FormGroup form;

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

        overlaySnackBar(
            message: 'Profile picture has been successfully uploaded!');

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

          overlaySnackBar(
              message: 'Profile picture has been successfully updated!');
        }
      } catch (e) {
        CustomLogger.error("Image upload error: $e");
        overlaySnackBar(message: "Failed to upload image", error: true);
      }
    }
  }

  void _removeImage(BuildContext context) {
    final profilePic = form.control("profilePhoto");

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent, // ✅ Prevent default black corners
      builder: (BuildContext context) {
        return ClipRRect(
          borderRadius: const BorderRadius.only(
            topLeft: Radius.circular(15),
            topRight: Radius.circular(15),
          ),
          child: Container(
            padding: EdgeInsets.all(20.r),
            color: Theme.of(context).brightness == Brightness.light
                ? ColorConstantsTheme.backgroundBoxColor
                : ColorConstantsdarkTheme.backgroundBoxColor,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  'Are you sure you want to delete your profile picture?',
                  textAlign: TextAlign.start,
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        fontSize: 18.sp,
                        height: 1.5,
                        color: Theme.of(context).brightness == Brightness.light
                            ? ColorConstantsTheme.textColor
                            : ColorConstantsdarkTheme.textColor,
                        fontWeight: FontWeight.w500,
                      ),
                ),
                SizedBox(height: 30.r),
                customElevatedButton(
                  text: "Delete",
                  isSmall: true,
                  onTap: () async {
                    Get.back();

                    bool isDeleted = true;

                    if (profilePic.value != null &&
                        profilePic.value !=
                            memberController.member?.profilePhoto) {
                      isDeleted = await deleteBlob(
                        img: profilePic.value,
                        onError: (err) => overlaySnackBar(message: err),
                      );
                    } else {
                      overlaySnackBar(
                          message:
                              "Your profile picture has been successfully deleted!");
                    }

                    if (isDeleted) {
                      setState(() {
                        _image = null;
                        profilePic.value = null;
                        profilePic.markAsDirty();
                      });
                    }
                  },
                  backColor: ColorConstantsTheme.primaryColor,
                  isRounded: false,
                  textColor: Theme.of(context).brightness == Brightness.light
                      ? ColorConstantsTheme.backgroundBoxColor
                      : ColorConstantsdarkTheme.backgroundBoxColor,
                  isTextBold: true,
                ),
                SizedBox(height: 15.r),
                customOutlineButton(
                  text: "Cancel",
                  isRounded: false,
                  isSmall: false,
                  onTap: () => Get.back(),
                  outlineColor: ColorConstantsTheme.primaryColor,
                ),
                SizedBox(height: 10.r),
              ],
            ),
          ),
        );
      },
    );
  }

  Future<bool> exitCheck() async {
    return !form.dirty
        ? Future.delayed(Duration.zero, () => true)
        : showPageExit(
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
              Get.back();
            });
  }

  @override
  Widget build(BuildContext context) {
    final profilePic = form.control("profilePhoto");
    final firstName = form.control("firstName");
    final lastName = form.control("lastName");
    final emailID = form.control("emailID");

    bool hasProfilePicture = isValidProfile();

    return WillPopScope(
      onWillPop: exitCheck,
      child: Scaffold(
        backgroundColor: Theme.of(context).brightness == Brightness.light
            ? ColorConstantsTheme.backgroundBoxColor
            : ColorConstantsdarkTheme.backgroundBoxColor,
        appBar: customAppBar(context,
            title: widget.isNewUser ? "Profile" : "Edit Profile",
            showBackButton: widget.isNewUser ? false : true),
        body: ReactiveForm(
          formGroup: form,
          child: SingleChildScrollView(
            padding: EdgeInsets.symmetric(horizontal: 20.w, vertical: 12.h),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Padding(
                  padding: const EdgeInsets.only(bottom: 15),
                  child: Text(
                    "Profile Picture",
                    style: TextStyle(
                      fontSize: 14.sp,
                      fontWeight: FontWeight.w600,
                      color: Theme.of(context).brightness == Brightness.light
                          ? ColorConstantsTheme.textColor
                          : ColorConstantsdarkTheme.textColor,
                    ),
                  ),
                ),
                Row(
                  children: [
                    ReactiveValueListenableBuilder(
                        formControl: profilePic,
                        builder: (context, control, _) {
                          return Stack(
                            children: [
                              GestureDetector(
                                onTap: _pickImage,
                                child: SizedBox(
                                  width: 75.w,
                                  height: 75.h,
                                  child: hasProfilePicture
                                      ? CircleAvatar(
                                          radius: 40,
                                          backgroundImage:
                                              CachedNetworkImageProvider(
                                                  profilePic.value),
                                        )
                                      : Container(
                                          width: 72.w,
                                          height: 72.h,
                                          decoration: BoxDecoration(
                                            shape: BoxShape.circle,
                                            border: Border.all(
                                                width: 2.0,
                                                color: Colors.white),
                                            gradient: const LinearGradient(
                                              begin: Alignment(-0.24, -0.24),
                                              end: Alignment(1.32, 1.32),
                                              colors: [
                                                Color(0xFF00E55C),
                                                Color(0xFF0063AF),
                                              ],
                                            ),
                                          ),
                                          child: Center(
                                            child: Text(
                                              "${firstNameController.text.isNotEmpty ? firstNameController.text[0].toUpperCase() : ''}${lastNameController.text.isNotEmpty ? lastNameController.text[0].toUpperCase() : ''}",
                                              style: const TextStyle(
                                                color: Colors.white,
                                                fontWeight: FontWeight.bold,
                                                fontSize: 22,
                                              ),
                                            ),
                                          ),
                                        ),
                                ),
                              ),
                              if (hasProfilePicture)
                                Positioned(
                                  right: 0,
                                  top: 0,
                                  child: GestureDetector(
                                    onTap: () => _removeImage(context),
                                    child: Container(
                                        child: SvgPicture.asset(
                                            "lib/assets/icons/modern/wishlist.svg")),
                                  ),
                                ),
                            ],
                          );
                        }),
                    const SizedBox(width: 12),
                    GestureDetector(
                      onTap: _pickImage,
                      child: ReactiveValueListenableBuilder(
                          formControl: profilePic,
                          builder: (context, control, _) {
                            return Text(
                              hasProfilePicture
                                  ? "Change profile picture"
                                  : "Upload profile picture",
                              style: TextStyle(
                                fontWeight: FontWeight.w400,
                                fontSize: 14.sp,
                                decoration: TextDecoration.underline,
                                decorationColor: Theme.of(context).brightness ==
                                        Brightness.light
                                    ? ColorConstantsTheme.primaryColor
                                    : ColorConstantsdarkTheme.primaryColor,
                                color: Theme.of(context).brightness ==
                                        Brightness.light
                                    ? ColorConstantsTheme.primaryColor
                                    : ColorConstantsdarkTheme.primaryColor,
                              ),
                            );
                          }),
                    ),
                  ],
                ),
                const SizedBox(height: 24),
                Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: Row(
                    children: [
                      Text(
                        "First name",
                        style: TextStyle(
                          fontWeight: FontWeight.w500,
                          fontSize: 14.sp,
                          fontFamily: "Plus Jakata Regular",
                        ),
                      ),
                      const Text(
                        " *",
                        style: TextStyle(
                          color: Colors.red,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                ),
                ReactiveTextField(
                  formControlName: 'firstName',
                  style: TextStyle(
                    fontSize: 16,
                    color: Theme.of(context).brightness == Brightness.light
                        ? ColorConstantsTheme.textColor
                        : ColorConstantsdarkTheme.textColor,
                  ),
                  onChanged: (control) {
                    int cursorPosition =
                        firstNameController.selection.baseOffset;
                    firstNameController.text = (control.value as String)
                        .replaceAll(RegExp(r'[^a-zA-Z\s]'), '')
                        .replaceAll(RegExp(r'\s+'), ' ');

                    if (firstNameController.text.length > 50) {
                      firstNameController.text = (control.value as String)
                          .substring(0, (control.value as String).length - 1);
                    }

                    if (cursorPosition > firstNameController.text.length) {
                      cursorPosition = firstNameController.text.length;
                    }

                    firstNameController.selection = TextSelection.fromPosition(
                      TextPosition(offset: cursorPosition),
                    );

                    firstName.value = firstNameController.text;
                  },
                  controller: firstNameController,
                  validationMessages: {
                    ValidationMessage.required: (_) => "Enter first name",
                    ValidationMessage.pattern: (_) =>
                        "Enter at least 3 characters",
                  },
                  decoration: InputDecoration(
                    contentPadding: const EdgeInsets.symmetric(
                        horizontal: 16, vertical: 16),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: BorderSide(
                          color:
                              Theme.of(context).brightness == Brightness.light
                                  ? ColorConstantsTheme.primaryColor
                                  : ColorConstantsdarkTheme.primaryColor,
                          width: 2),
                    ),
                  ),
                ),
                const SizedBox(height: 20),
                Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: Row(
                    children: [
                      Text(
                        "Last name",
                        style: TextStyle(
                          fontWeight: FontWeight.w500,
                          fontSize: 14.sp,
                          fontFamily: "Plus Jakata Regular",
                        ),
                      ),
                      const Text(
                        " *",
                        style: TextStyle(
                          color: Colors.red,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                ),
                ReactiveTextField(
                  formControlName: 'lastName',
                  style: TextStyle(
                    fontSize: 16,
                    color: Theme.of(context).brightness == Brightness.light
                        ? ColorConstantsTheme.textColor
                        : ColorConstantsdarkTheme.textColor,
                  ),
                  onChanged: (control) {
                    int cursorPosition =
                        lastNameController.selection.baseOffset;
                    lastNameController.text = (control.value as String)
                        .replaceAll(RegExp(r'[^a-zA-Z\s]'), '')
                        .replaceAll(RegExp(r'\s+'), ' ');

                    if (lastNameController.text.length > 50) {
                      lastNameController.text = (control.value as String)
                          .substring(0, (control.value as String).length - 1);
                    }

                    if (cursorPosition > lastNameController.text.length) {
                      cursorPosition = lastNameController.text.length;
                    }

                    lastNameController.selection = TextSelection.fromPosition(
                      TextPosition(offset: cursorPosition),
                    );

                    lastName.value = lastNameController.text;
                  },
                  controller: lastNameController,
                  validationMessages: {
                    ValidationMessage.required: (_) => "Enter last name",
                    ValidationMessage.pattern: (_) =>
                        "Enter at least 3 characters",
                  },
                  decoration: InputDecoration(
                    contentPadding: const EdgeInsets.symmetric(
                        horizontal: 16, vertical: 16),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: BorderSide(
                          color:
                              Theme.of(context).brightness == Brightness.light
                                  ? ColorConstantsTheme.primaryColor
                                  : ColorConstantsdarkTheme.primaryColor,
                          width: 2),
                    ),
                  ),
                ),
                const SizedBox(height: 20),
                Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: Row(
                    children: [
                      Text(
                        "Email ID",
                        style: TextStyle(
                          fontWeight: FontWeight.w500,
                          fontSize: 14.sp,
                          fontFamily: "Plus Jakata Regular",
                        ),
                      ),
                      const Text(
                        " *",
                        style: TextStyle(
                          color: Colors.red,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                ),
                ReactiveTextField(
                  formControlName: 'emailID',
                  style: TextStyle(
                    fontSize: 16,
                    color: Theme.of(context).brightness == Brightness.light
                        ? ColorConstantsTheme.textColor
                        : ColorConstantsdarkTheme.textColor,
                  ),
                  onChanged: (control) {
                    int cursorPosition = emailController.selection.baseOffset;
                    emailController.text = (control.value as String)
                        .trim()
                        .replaceAll(RegExp(r'/\s+/g'), '');

                    if (cursorPosition > emailController.text.length) {
                      cursorPosition = emailController.text.length;
                    }

                    emailController.selection = TextSelection.fromPosition(
                      TextPosition(offset: cursorPosition),
                    );

                    emailID.value = emailController.text;
                  },
                  controller: emailController,
                  validationMessages: {
                    ValidationMessage.email: (_) => "Enter valid Email ID",
                    ValidationMessage.required: (_) => "Enter valid Email ID",
                  },
                  decoration: InputDecoration(
                    contentPadding: const EdgeInsets.symmetric(
                        horizontal: 16, vertical: 16),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: BorderSide(
                          color:
                              Theme.of(context).brightness == Brightness.light
                                  ? ColorConstantsTheme.primaryColor
                                  : ColorConstantsdarkTheme.primaryColor,
                          width: 2),
                    ),
                  ),
                ),
                const SizedBox(height: 20),
                Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: Row(
                    children: [
                      Text(
                        "Mobile number",
                        style: TextStyle(
                          fontWeight: FontWeight.w500,
                          fontSize: 14.sp,
                          fontFamily: "Plus Jakata Regular",
                        ),
                      ),
                      const Text(
                        " *",
                        style: TextStyle(
                          color: Colors.red,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                ),
                TextField(
                  style: TextStyle(
                    fontSize: 16,
                    color: Theme.of(context).brightness == Brightness.light
                        ? ColorConstantsTheme.textColor
                        : ColorConstantsdarkTheme.textColor,
                  ),
                  controller: phoneController,
                  readOnly: memberController.member!.isRegisteredByMobile,
                  onTap: () {
                    if (!(memberController.member!.isRegisteredByMobile)) {
                      showChangeMobileNo(context);
                    }
                  },
                  decoration: InputDecoration(
                    contentPadding: const EdgeInsets.symmetric(
                        horizontal: 16, vertical: 16),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: BorderSide(
                          color:
                              Theme.of(context).brightness == Brightness.light
                                  ? ColorConstantsTheme.primaryColor
                                  : ColorConstantsdarkTheme.primaryColor,
                          width: 2),
                    ),
                    suffixIcon: !(memberController.member!.isRegisteredByMobile)
                        ? Icon(
                            Icons.edit,
                            color:
                                Theme.of(context).brightness == Brightness.light
                                    ? ColorConstantsTheme.primaryColor
                                    : ColorConstantsdarkTheme.primaryColor,
                          )
                        : null,
                  ),
                ),
                SizedBox(height: 50.r),
                ReactiveFormConsumer(builder: (context, formGroup, child) {
                  final isValid = formGroup.valid && formGroup.dirty;

                  return Row(
                    children: [
                      if (!widget.isNewUser)
                        Flexible(
                          child: Semantics(
                            button: true,
                            child: customOutlineButton(
                                isSmall: true,
                                text: "Delete Account",
                                outlineColor: Theme.of(context).brightness ==
                                        Brightness.light
                                    ? ColorConstantsTheme.primaryColor
                                    : ColorConstantsdarkTheme.primaryColor,
                                onTap: () => showNewDeleteAccount(context)),
                          ),
                        ),
                      if (widget.isNewUser)
                        Expanded(
                          child: customOutlineButton(
                              text: "Skip Now",
                              outlineColor: Theme.of(context).brightness ==
                                      Brightness.light
                                  ? ColorConstantsTheme.primaryColor
                                  : ColorConstantsdarkTheme.primaryColor,
                              onTap: () => Get.offAll(() => HomePage())),
                        ),
                      SizedBox(width: 8.w),
                      Expanded(
                        child: customElevatedButton(
                            isSmall: true,
                            onTap: isValid
                                ? () {
                                    Get.back();
                                    if (formGroup.invalid) {
                                      formGroup.controls
                                          .forEach((key, control) {
                                        control.markAsDirty();
                                        control.markAsTouched();
                                        control.updateValueAndValidity();
                                      });
                                      return;
                                    }

                                    if (!formGroup.dirty) {
                                      return;
                                    }

                                    final member = MemberModel.fromJson(
                                        memberController.member!.toJson());

                                    member.firstName = firstName.value.trim();
                                    member.lastName = lastName.value.trim();
                                    member.emailId = emailID.value.trim();
                                    member.profilePhoto =
                                        profilePic.value ?? "";

                                    overlayLoading(
                                        memberController.editMemberProfile(
                                            savedMember: member,
                                            onError: (err) => overlaySnackBar(
                                                message: err, error: true),
                                            onSuccess: widget.isNewUser
                                                ? () =>
                                                    Get.offAll(() => HomePage())
                                                : () => Get.back()));
                                  }
                                : () {},
                            backColor:
                                Theme.of(context).brightness == Brightness.light
                                    ? ColorConstantsTheme.primaryColor
                                        .withOpacity(isValid ? 1 : 0.5)
                                    : ColorConstantsdarkTheme.primaryColor
                                        .withOpacity(isValid ? 1 : 0.5),
                            text: "Save",
                            textColor:
                                Theme.of(context).brightness == Brightness.light
                                    ? ColorConstantsdarkTheme.textColor
                                    : ColorConstantsTheme.textColor),
                      ),
                    ],
                  );
                }),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
