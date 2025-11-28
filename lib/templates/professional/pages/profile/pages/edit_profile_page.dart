import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/svg.dart';
import 'package:get/get.dart';
import 'package:image_picker/image_picker.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:new_big_boss/templates/professional/get_started.dart';
import 'package:new_big_boss/templates/professional/pages/auth/new_pages/login_page.dart';
import 'package:new_big_boss/templates/professional/widgets/modal_sheets.dart';

import 'package:new_big_boss/utils/mini_func.dart';
import 'package:reactive_forms/reactive_forms.dart';
import 'package:new_big_boss/constants/color_constants.dart';
import 'package:new_big_boss/controller/member_controller.dart';
import 'package:new_big_boss/models/member_model.dart';

import 'package:new_big_boss/utils/custom_logger.dart';

import '../../../widgets/app_bar.dart';
import '../../../widgets/cutom_snackbar.dart';
import '../../../widgets/mini_widget.dart';
// import '../../../widgets/modal_sheets.dart';
import '../../home/home_page.dart';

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
            onSuccess: () {
              overlaySnackBar(
                  message: 'Profile picture has been successfully uploaded!');
            },
            img: fileBytes,
            onError: (err) => overlaySnackBar(message: err));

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

  void _removeImage() {
    final profilePic = form.control("profilePhoto");

    showDeleteActionConfirmation(
        // context: context,
        onTap: () async {
      bool isDeleted = true;
      if (profilePic.value != memberController.member!.profilePhoto) {
        isDeleted = await deleteBlob(
            img: profilePic.value,
            onSuccess: () {
              overlaySnackBar(
                  message:
                      "Your profile picture has been successfully deleted!");
            },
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
            ? ColorConstantsThemeT2.backgroundBoxColor
            : ColorConstantsdarkThemeT2.backgroundBoxColor,
        appBar:
            customAppBar(context, title: "Edit Profile", showBackButton: true),
        body: ReactiveForm(
          formGroup: form,
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Padding(
                  padding: const EdgeInsets.only(
                    left: 10,
                  ),
                  child: Text(
                    "Profile picture",
                    style: TextStyle(
                      letterSpacing: -0.5.sp,
                      fontSize: 14.sp,
                      fontWeight: FontWeight.w500,
                      color: Theme.of(context).brightness == Brightness.light
                          ? ColorConstantsThemeT2.inputTextcolor
                          : ColorConstantsdarkThemeT2.textColor,
                    ),
                  ),
                ),
                const SizedBox(
                  height: 12,
                ),
                Row(
                  children: [
                    ReactiveValueListenableBuilder(
                      formControl: profilePic,
                      builder: (context, control, _) {
                        return Stack(
                          clipBehavior: Clip.none, // Allow children to overflow
                          children: [
                            // Main profile avatar
                            GestureDetector(
                              onTap: _pickImage,
                              child: SizedBox(
                                width: 72.w,
                                height: 72.w,
                                child: CircleAvatar(
                                  radius: 33.r,
                                  backgroundColor: Theme.of(context)
                                              .brightness ==
                                          Brightness.light
                                      ? ColorConstantsThemeT2.primaryColor
                                      : ColorConstantsdarkThemeT2.primaryColor,
                                  backgroundImage: hasProfilePicture
                                      ? CachedNetworkImageProvider(
                                          profilePic.value)
                                      : null,
                                  child: !hasProfilePicture
                                      ? Text(
                                          "${firstNameController.text.isNotEmpty ? firstNameController.text[0].toUpperCase() : ''}${lastNameController.text.isNotEmpty ? lastNameController.text[0].toUpperCase() : ''}",
                                          style: TextStyle(
                                            color:
                                                Theme.of(context).brightness ==
                                                        Brightness.light
                                                    ? ColorConstantsdarkThemeT2
                                                        .textColor
                                                    : ColorConstantsThemeT2
                                                        .textColor,
                                            fontWeight: FontWeight.w400,
                                            fontSize: 20.r,
                                          ),
                                        )
                                      : null,
                                ),
                              ),
                            ),

                            // Delete button - properly positioned at the top-right of the avatar
                            if (hasProfilePicture)
                              Positioned(
                                top: 0,
                                right:
                                    -10, // Position it slightly outside the avatar circle
                                child: GestureDetector(
                                  onTap: _removeImage,
                                  child: Container(
                                    height: 28.r,
                                    width: 28.r,
                                    decoration: BoxDecoration(
                                      color:
                                          ColorConstantsThemeT2.deleteIconColor,
                                      shape: BoxShape.circle,
                                    ),
                                    child: Center(
                                      child: SvgPicture.asset(
                                          'lib/assets/icons/professional/delete.svg'),
                                    ),
                                  ),
                                ),
                              ),
                          ],
                        );
                      },
                    ),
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
                                  color: Theme.of(context).brightness ==
                                          Brightness.light
                                      ? ColorConstantsThemeT2.primaryColor
                                      : ColorConstantsdarkThemeT2.primaryColor,
                                  fontWeight: FontWeight.w400,
                                  fontSize: 14.r,
                                  decoration: TextDecoration.underline,
                                  decorationColor: Theme.of(context)
                                              .brightness ==
                                          Brightness.light
                                      ? ColorConstantsThemeT2.primaryColor
                                      : ColorConstantsdarkThemeT2.primaryColor,
                                  decorationThickness: 1.r),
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
                          fontSize: 13.r,
                          fontWeight: FontWeight.w500,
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
                    hintText: 'Enter your first name',
                    contentPadding: const EdgeInsets.symmetric(
                        horizontal: 16, vertical: 16),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(10),
                      borderSide: BorderSide(
                          color:
                              Theme.of(context).brightness == Brightness.light
                                  ? ColorConstantsThemeT2.primaryColor
                                  : ColorConstantsdarkThemeT2.primaryColor,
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
                          fontSize: 13.r,
                          fontWeight: FontWeight.w500,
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
                    hintText: 'Enter your last name',
                    contentPadding: const EdgeInsets.symmetric(
                        horizontal: 16, vertical: 16),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(10),
                      borderSide: BorderSide(
                          color:
                              Theme.of(context).brightness == Brightness.light
                                  ? ColorConstantsThemeT2.primaryColor
                                  : ColorConstantsdarkThemeT2.primaryColor,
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
                          fontSize: 13.r,
                          fontWeight: FontWeight.w500,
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
                    hintText: 'Enter your email',
                    contentPadding: const EdgeInsets.symmetric(
                        horizontal: 16, vertical: 16),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(10),
                      borderSide: BorderSide(
                          color:
                              Theme.of(context).brightness == Brightness.light
                                  ? ColorConstantsThemeT2.primaryColor
                                  : ColorConstantsdarkThemeT2.primaryColor,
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
                          fontSize: 13.r,
                          fontWeight: FontWeight.w500,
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
                      borderRadius: BorderRadius.circular(10),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(10),
                      borderSide: BorderSide(
                          color:
                              Theme.of(context).brightness == Brightness.light
                                  ? ColorConstantsThemeT2.primaryColor
                                  : ColorConstantsdarkThemeT2.primaryColor,
                          width: 2),
                    ),
                    suffixIcon: !(memberController.member!.isRegisteredByMobile)
                        ? Icon(
                            Icons.edit,
                            color:
                                Theme.of(context).brightness == Brightness.light
                                    ? ColorConstantsThemeT2.primaryColor
                                    : ColorConstantsdarkThemeT2.primaryColor,
                          )
                        : null,
                  ),
                ),
                SizedBox(height: 30.r),
                ReactiveFormConsumer(builder: (context, formGroup, child) {
                  final isValid = formGroup.valid && formGroup.dirty;
                  final MemberController controller = Get.find();
                  return Row(
                    children: [
                      if (!widget.isNewUser)
                        Expanded(
                          child: customOutlineButton(
                              onTap: () {
                                if (!widget.isNewUser) {
                                  deleteActionConfirmation(
                                    mainTitle:
                                        "Are you sure you want to delete your account?",
                                    onTap: () {
                                      // overlayLoading(controller.logout(
                                      //     onSucces: () => Get.offAll(
                                      //         () => const NewLoginPage())));

                                      overlayLoading(controller.deleteMember(
                                          onError: (err) => overlaySnackBar(
                                              message: err, error: true),
                                          onSuccess: () => Get.offAll(
                                              () => const GetStarted())));
                                    },
                                    // context: context
                                  );

                                  // showDeleteAccount(context);
                                } else {
                                  Get.back();
                                }
                              },
                              text: "Delete account",
                              outlineColor: Theme.of(context).brightness ==
                                      Brightness.light
                                  ? ColorConstantsThemeT2.primaryColor
                                  : ColorConstantsdarkThemeT2.primaryColor),
                        ),
                      if (widget.isNewUser)
                        Expanded(
                          child: SizedBox(
                            child: customOutlineButton(
                                text: "Skip Now",
                                outlineColor: Theme.of(context).brightness ==
                                        Brightness.light
                                    ? ColorConstantsThemeT2.primaryColor
                                    : ColorConstantsdarkThemeT2.primaryColor,
                                onTap: () => Get.offAll(() => HomePage())),
                          ),
                        ),
                      SizedBox(width: 8.r),
                      Expanded(
                        child: customElevatedButton(
                            isRounded: true,
                            onTap: isValid
                                ? () {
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
                                            onError: (msg) => overlaySnackBar(
                                                message: msg, error: true),
                                            onSuccess: widget.isNewUser
                                                ? () =>
                                                    Get.offAll(() => HomePage())
                                                : () => Get.back()));
                                  }
                                : () {},
                            backColor:
                                Theme.of(context).brightness == Brightness.light
                                    ? ColorConstantsThemeT2.primaryColor
                                        .withOpacity(isValid ? 1 : 0.3)
                                    : ColorConstantsdarkThemeT2.primaryColor
                                        .withOpacity(isValid ? 1 : 0.3),
                            text: "Save",
                            textColor:
                                Theme.of(context).brightness == Brightness.light
                                    ? ColorConstantsdarkThemeT2.textColor
                                    : ColorConstantsThemeT2.textColor),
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
