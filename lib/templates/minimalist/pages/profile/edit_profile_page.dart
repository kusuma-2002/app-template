/// Company: AppifyRetail.
/// Author: Saritha
/// Version: 1.0
/// Date: 2024-11-05
///
/// Description:
/// The `EditProfilePage` in Flutter allows users to update their profile information, including first name, last name, email ID, and profile photo.
/// It uses the `ReactiveForms` package for form handling with validation.
/// The "Update Profile" button is enabled when the form is valid and has been modified.
/// Depending on whether the user is new or existing, it also offers options to skip profile creation or delete the account.

/// Modifications:
///
///

import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/svg.dart';
import 'package:get/get.dart';
// import 'package:new_big_boss/templates/base/widgets/custom_snackbar.dart';
import 'package:reactive_forms/reactive_forms.dart';
import '../../../../constants/color_constants.dart';
import '../../../../controller/member_controller.dart';
import '../../../../utils/custom_logger.dart';
import '../../../../utils/mini_func.dart';
import '../../utils/modal_sheets.dart';
import '../../../../models/member_model.dart';
import '../../widgets/custom_snackbar.dart';
import '../../widgets/mini_widgets.dart';
import '../../widgets/reactive_text_field.dart';
import '../background_screen.dart';
import '../home/home_page.dart';

class EditProfilePage extends GetView<MemberController> {
  final bool isNewUser;
  const EditProfilePage({super.key, this.isNewUser = false});

  @override
  Widget build(BuildContext context) {
    // final form = FormGroup({
    //   'profilePhoto': FormControl<dynamic>(
    //       value: controller.member!.profilePhoto.isURL
    //           ? controller.member!.profilePhoto
    //           : null),
    //   'firstName': FormControl<String>(
    //       value: controller.member!.firstName,
    //       validators: [
    //         Validators.required,
    //         Validators.pattern(r'^(?=\S)(?=\S.*\S).{3,}$')
    //       ]),
    //   'lastName': FormControl<String>(
    //       value: controller.member!.lastName,
    //       validators: [
    //         Validators.required,
    //         Validators.pattern(r'^(?=\S)(?=\S.*\S).{3,}$')
    //       ]),
    //   'emailID': FormControl<String>(
    //       value: controller.member!.emailId,
    //       validators: [Validators.required, Validators.email]),
    // });

    // final profilePic = form.control("profilePhoto");
    // final firstName = form.control("firstName");
    // final lastName = form.control("lastName");

    // final TextEditingController firstNameController =
    //     TextEditingController(text: controller.member?.firstName);
    // final TextEditingController emailController = TextEditingController();
    // final TextEditingController lastNameController =
    //     TextEditingController(text: controller.member?.lastName);

    // bool isValidProfile() =>
    //     profilePic.value != null && profilePic.value is String;

    // Future<void> handleImage(bool isGallery, BuildContext context) async {
    //   Get.back();
    //   final file =
    //       await MediaUtils.pickMedia(isGallery: isGallery, context: context);
    //   if (file == null) return;

    //   CustomLogger.debug("profile pic : ${profilePic.value}");

    //   CustomLogger.debug("member pic : ${controller.member!.profilePhoto}");
    //   if (profilePic.value != null &&
    //       profilePic.value != controller.member!.profilePhoto) {
    //     deleteBlob(img: profilePic.value);
    //   }
    //   profilePic.value = file;
    // }

    Future<bool> exitFn(
        {required BuildContext context, required Function onError}) async {
      return !controller.form.dirty
          ? Future.delayed(Duration.zero, () => true)
          : showPageExitDialog(
              context: context,
              onTap: () {
                controller.resetState();

                CustomLogger.debug(
                    "profile pic : ${controller.profilePic.value} ");

                CustomLogger.debug(
                    "current pic : ${controller.member!.profilePhoto} ");
                // mainPageController.deleteAllBlobs();
                if (controller.isValidProfile() &&
                    controller.profilePic.value !=
                        controller.member!.profilePhoto) {
                  CustomLogger.debug("running inside");
                  deleteBlob(
                      img: controller.profilePic.value, onError: onError);
                }
                Get.back();
              });
    }

    Widget customDataWidget(
        {required String title,
        required String value,
        required bool showEdit,
        required Function onTap}) {
      return Padding(
        padding: EdgeInsets.symmetric(vertical: 12.r, horizontal: 6.r),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Semantics(
              enabled: true,
              child: RichText(
                  textAlign: TextAlign.center,
                  text: TextSpan(
                      text: title,
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                          color: ColorConstants.isDark
                              ? const Color.fromARGB(119, 255, 255, 255)
                              : ColorConstants.bigTextColor,
                          //  Colors.black,
                          fontSize: 15.r),
                      children: [
                        TextSpan(
                            text: "\t\t*",
                            style: Theme.of(context)
                                .textTheme
                                .bodyMedium
                                ?.copyWith(color: ColorConstants.redColor))
                      ])),
            ),
            Semantics(
              enabled: true,
              identifier: "input_mobile_num",
              textField: true,
              focusable: true,
              excludeSemantics: true,
              onTap: () => FocusScope.of(context).requestFocus(FocusNode()),
              child: Container(
                padding: EdgeInsets.symmetric(horizontal: 20.r, vertical: 14.r),
                margin: const EdgeInsets.only(top: 10),
                decoration: BoxDecoration(
                  color: ColorConstants.boxColor,
                  // color: const Color.fromARGB(185, 255, 255, 255),
                  boxShadow: ColorConstants.boxShadow,
                  borderRadius: BorderRadius.circular(30),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Flexible(
                        child: Text(value,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: Theme.of(context)
                                .textTheme
                                .bodyMedium
                                ?.copyWith(
                                  fontWeight: FontWeight.bold,
                                  color: ColorConstants.isDark
                                      ? Colors.white
                                      : ColorConstants.textNeutral,
                                  //  Colors.black,
                                  fontSize: 12.5.r,
                                ))),
                    showEdit
                        ? GestureDetector(
                            child: Padding(
                                padding: const EdgeInsets.only(left: 5),
                                child: SvgPicture.asset(
                                    "lib/assets/icons/Edit.svg",
                                    width: 20,
                                    color: ColorConstants.primaryColor)),
                            onTap: () => onTap())
                        : const SizedBox()
                  ],
                ),
              ),
            )
          ],
        ),
      );
    }

    // Future<bool> exitFn() async {
    //   return !form.dirty
    //       ? Future.delayed(Duration.zero, () => true)
    //       : showPageExitDialog(
    //           context: context,
    //           onTap: () {
    //             controller.resetState();

    //             CustomLogger.debug("profile pic : ${profilePic.value} ");

    //             CustomLogger.debug(
    //                 "current pic : ${controller.member!.profilePhoto} ");
    //             // mainPageController.deleteAllBlobs();
    //             if (isValidProfile() &&
    //                 profilePic.value != controller.member!.profilePhoto) {
    //               CustomLogger.debug("running inside");
    //               deleteBlob(img: profilePic.value);
    //             }
    //             Get.back();
    //           });
    // }

    controller.initializeForm();

    return Backgroundscreen(
        page: SafeArea(
      child: Scaffold(
        appBar: AppBar(
          systemOverlayStyle:
              const SystemUiOverlayStyle(statusBarColor: Colors.transparent),
          leading: customBackButton(context),
          title: title("Profile", context),
          centerTitle: false,
          backgroundColor: Colors.transparent,
        ),
        // appBar: customAppBar(context),
        body: SafeArea(
          top: true,
          child: WillPopScope(
            onWillPop: () => exitFn(
                context: context,
                onError: (msg) => overlaySnackBar(message: msg, error: true)),
            child: GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: () {
                FocusManager.instance.primaryFocus?.unfocus();
              },
              child: ReactiveForm(
                  formGroup: controller.form,
                  child: ListView(
                    padding: EdgeInsets.only(left: 20.r, right: 20.r),
                    children: [
                      // Padding(
                      //   padding: const EdgeInsets.symmetric(vertical: 10),
                      //   child: titleText("Profile", context),
                      // ),
                      Padding(
                        padding: const EdgeInsets.all(8.0),
                        child: Column(
                          children: [
                            GestureDetector(
                              onTap: () =>
                                  openMedia(context, controller.handleImage),
                              child: Stack(
                                children: [
                                  Positioned(
                                    left: 100.w,
                                    bottom: 40.h,
                                    child: Container(
                                      width: 30.r,
                                      height: 30.r,
                                      decoration: BoxDecoration(
                                        shape: BoxShape.circle,
                                        boxShadow: [
                                          BoxShadow(
                                            spreadRadius: 20.r,
                                            blurRadius: 20.r,
                                            color: const Color.fromRGBO(
                                                16, 98, 151, 0.15),
                                          ),
                                        ],
                                        color: const Color.fromRGBO(
                                            16, 98, 151, 0),
                                      ),
                                    ),
                                  ),
                                  Positioned(
                                    right: 120.w,
                                    top: 30.h,
                                    child: Container(
                                      width: 30.r,
                                      height: 30.r,
                                      decoration: BoxDecoration(
                                        shape: BoxShape.circle,
                                        boxShadow: [
                                          BoxShadow(
                                            spreadRadius: 60.r,
                                            blurRadius: 40.r,
                                            color: const Color.fromRGBO(
                                                142, 110, 212, 0.15),
                                          ),
                                        ],
                                        color: const Color.fromRGBO(
                                            143, 110, 212, 0),
                                      ),
                                    ),
                                  ),
                                  SizedBox(
                                    width: 1.sw,
                                    child: Center(
                                      child: ReactiveValueListenableBuilder(
                                          formControl: controller.profilePic,
                                          builder: (context, control, _) {
                                            return FutureBuilder(
                                                future: getFileUpload(
                                                    img: controller
                                                        .profilePic.value,
                                                    onError: (msg) =>
                                                        overlaySnackBar(
                                                            message: msg,
                                                            error:
                                                                true)), // urlToFile(controller.member!.profilePhoto) ,
                                                builder: (context, snapshot) {
                                                  if (snapshot
                                                          .connectionState ==
                                                      ConnectionState.waiting) {
                                                    return Padding(
                                                      padding:
                                                          EdgeInsets.symmetric(
                                                              vertical: 13.r),
                                                      child: shimmerElement(
                                                          width: 100.r,
                                                          height: 100.r,
                                                          radius: 100.r),
                                                    );
                                                  }

                                                  CustomLogger.debug(
                                                      "snapshot data ----> ${snapshot.data}");
                                                  if (snapshot.data != null) {
                                                    controller.profilePic
                                                        .value = snapshot.data;
                                                    controller.profilePic
                                                        .markAsDirty();
                                                  }
                                                  return Stack(
                                                      alignment:
                                                          AlignmentDirectional
                                                              .center,
                                                      children: [
                                                        Semantics(
                                                          enabled: true,
                                                          focusable: true,
                                                          child: Container(
                                                            margin: EdgeInsets
                                                                .symmetric(
                                                                    vertical:
                                                                        13.r),
                                                            alignment: Alignment
                                                                .center,
                                                            height: 100.r,
                                                            width: 100.r,
                                                            decoration: BoxDecoration(
                                                                color: Colors
                                                                    .white54,
                                                                shape: BoxShape
                                                                    .circle,
                                                                image: controller
                                                                        .isValidProfile()
                                                                    ? DecorationImage(
                                                                        image: CachedNetworkImageProvider(controller
                                                                            .profilePic
                                                                            .value),
                                                                        fit: BoxFit
                                                                            .fill)
                                                                    : null),
                                                            child: controller
                                                                    .isValidProfile()
                                                                ? const SizedBox()
                                                                : Semantics(
                                                                    enabled:
                                                                        true,
                                                                    focusable:
                                                                        true,
                                                                    button:
                                                                        true,
                                                                    child:
                                                                        Column(
                                                                      crossAxisAlignment:
                                                                          CrossAxisAlignment
                                                                              .center,
                                                                      mainAxisAlignment:
                                                                          MainAxisAlignment
                                                                              .center,
                                                                      children: [
                                                                        SvgPicture.asset(
                                                                            "lib/assets/icons/minimalist/Profile.svg",
                                                                            width:
                                                                                30.r,
                                                                            height: 30.r,
                                                                            color: ColorConstants.bigTextColor),
                                                                        Text(
                                                                          "Add Image",
                                                                          style: Theme.of(context).textTheme.bodySmall?.copyWith(
                                                                              color: ColorConstants.bigTextColor,
                                                                              // color: Colors.black26,
                                                                              letterSpacing: 0.5,
                                                                              height: 2,
                                                                              fontWeight: FontWeight.bold),
                                                                        )
                                                                      ],
                                                                    ),
                                                                  ),
                                                          ),
                                                        ),
                                                        if (controller
                                                            .isValidProfile())
                                                          Positioned(
                                                              top: 5,
                                                              right: -5,
                                                              child: IconButton(
                                                                  onPressed:
                                                                      () {
                                                                    Future<void>
                                                                        deleteImgFn() async {
                                                                      bool
                                                                          isDeleted =
                                                                          true;
                                                                      if (controller
                                                                              .profilePic
                                                                              .value !=
                                                                          controller
                                                                              .member!
                                                                              .profilePhoto) {
                                                                        isDeleted = await deleteBlob(
                                                                            img:
                                                                                controller.profilePic.value,
                                                                            onError: (msg) => overlaySnackBar(message: msg, error: true));
                                                                      }

                                                                      if (isDeleted) {
                                                                        controller
                                                                            .profilePic
                                                                            .value = null;
                                                                        controller
                                                                            .profilePic
                                                                            .markAsDirty();
                                                                      }
                                                                    }

                                                                    showActionConfirmation(
                                                                        onTap: () =>
                                                                            overlayLoading(deleteImgFn()));
                                                                  },
                                                                  icon: CircleAvatar(
                                                                      backgroundColor: ColorConstants.redColor,
                                                                      radius: 18.r,
                                                                      child: Semantics(
                                                                        identifier:
                                                                            "btn_delete_profile_img",
                                                                        excludeSemantics:
                                                                            true,
                                                                        child: SvgPicture.asset(
                                                                            "lib/assets/icons/minimalist/Delete.svg",
                                                                            color:
                                                                                Colors.white,
                                                                            width: 17.r),
                                                                      )))),
                                                      ]);
                                                });
                                          }),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            ReactiveValueListenableBuilder(
                                formControl: controller.profilePic,
                                builder: (context, control, _) {
                                  return controller.isValidProfile()
                                      ? Semantics(
                                          focusable: true,
                                          enabled: true,
                                          button: true,
                                          identifier: "btn_change_your_photo",
                                          child: GestureDetector(
                                            onTap: () => openMedia(context,
                                                controller.handleImage),
                                            child: Padding(
                                              padding: const EdgeInsets.only(
                                                  bottom: 20),
                                              child: Text(
                                                "Change your Photo",
                                                style: Theme.of(context)
                                                    .textTheme
                                                    .bodyMedium
                                                    ?.copyWith(
                                                        color: ColorConstants
                                                            .bigTextColor,
                                                        // color: Colors.black87,
                                                        fontWeight:
                                                            FontWeight.bold,
                                                        decorationColor:
                                                            ColorConstants
                                                                .bigTextColor,
                                                        decoration:
                                                            TextDecoration
                                                                .underline),
                                              ),
                                            ),
                                          ),
                                        )
                                      : const SizedBox();
                                })
                          ],
                        ),
                      ),

                      ReactiveCustomTextField(
                        formControl: controller.form.control("firstName"),
                        label: "First Name",
                        hintText: "Enter your first name",
                        controller: controller.firstNameController,
                        validationMsg: {
                          ValidationMessage.required: (_) => "Enter first name",
                          ValidationMessage.pattern: (_) =>
                              "Enter atleast 3 characters",
                        },
                        onChange: (v) {
                          int cursorPosition = controller
                              .firstNameController.selection.baseOffset;
                          controller.firstNameController.text = v
                              .replaceAll(RegExp(r'[^a-zA-Z\s]'), '')
                              .replaceAll(RegExp(r'\s+'), ' ');

                          if (controller.firstNameController.text.length > 50) {
                            controller.firstNameController.text =
                                v.substring(0, v.length - 1);
                          }
                          if (cursorPosition >
                              controller.firstNameController.text.length) {
                            cursorPosition =
                                controller.firstNameController.text.length;
                          }

                          controller.firstNameController.selection =
                              TextSelection.fromPosition(
                            TextPosition(offset: cursorPosition),
                          );

                          controller.firstName.value =
                              controller.firstNameController.text;
                        },
                      ),

                      ReactiveCustomTextField(
                        formControl: controller.form.control("lastName"),
                        label: "Last Name",
                        hintText: "Enter your last name",
                        controller: controller.lastNameController,
                        validationMsg: {
                          ValidationMessage.required: (_) => "Enter last name",
                          ValidationMessage.pattern: (_) =>
                              "Enter atleast 3 characters",
                        },
                        onChange: (v) {
                          int cursorPosition = controller
                              .lastNameController.selection.baseOffset;
                          controller.lastNameController.text = v
                              .replaceAll(RegExp(r'[^a-zA-Z\s]'), '')
                              .replaceAll(RegExp(r'\s+'), ' ');
                          if (controller.lastNameController.text.length > 50) {
                            controller.lastNameController.text =
                                v.substring(0, v.length - 1);
                          }
                          if (cursorPosition >
                              controller.lastNameController.text.length) {
                            cursorPosition =
                                controller.lastNameController.text.length;
                          }

                          controller.lastNameController.selection =
                              TextSelection.fromPosition(
                            TextPosition(offset: cursorPosition),
                          );
                          controller.lastName.value =
                              controller.lastNameController.text;
                        },
                      ),
                      ReactiveCustomTextField(
                        formControl: controller.form.control("emailID"),
                        label: "Email ID",
                        hintText: "Enter your Email ID",
                        controller: controller.emailController,
                        onChange: (value) {
                          int cursorPosition =
                              controller.emailController.selection.baseOffset;
                          controller.emailController.text =
                              value.trim().replaceAll(RegExp(r'/\s+/g'), '');
                          if (cursorPosition >
                              controller.emailController.text.length) {
                            cursorPosition =
                                controller.emailController.text.length;
                          }

                          controller.emailController.selection =
                              TextSelection.fromPosition(
                            TextPosition(offset: cursorPosition),
                          );
                          controller.form.control("emailID").value =
                              controller.emailController.value;
                          // emailController.text = value.trim();
                          // form.control("emailID").value = emailController.value;
                          // Remove spaces dynamically
                          // String sanitizedInput =
                          //     value.replaceAll(RegExp(r'\s'), '');

                          // // Update the text controller and cursor position
                          // emailController.text = sanitizedInput;
                          // emailController.selection = TextSelection.fromPosition(
                          //   TextPosition(offset: sanitizedInput.length),
                          // );
                        },
                        validationMsg: {
                          ValidationMessage.email: (_) =>
                              "Enter valid Email ID",
                          ValidationMessage.required: (_) =>
                              "Enter valid Email ID",
                        },
                      ),
                      if (controller.member!.mobileNo.isNotEmpty)
                        customDataWidget(
                            title: "Mobile Number",
                            value: controller.member!.mobileNo,
                            showEdit: !controller.member!.isRegisteredByMobile,
                            onTap: () => showChangeMobileNo(context)),
                      // if (controller.member!.mobileNo.isEmpty &&
                      //     !controller.member!.isRegisteredByMobile)
                      //   const AddMobileNumber(),
                      SizedBox(height: 30.r),
                      Row(
                        children: [
                          if (!isNewUser)
                            Flexible(
                              child: Semantics(
                                button: true,
                                child: customOutlineButton(
                                    isSmall: true,
                                    isRounded: true,
                                    text: "Delete Account",
                                    outlineColor: ColorConstants.redColor,
                                    onTap: () => showDeleteAccount(context)),
                              ),
                            ),
                          if (isNewUser)
                            Expanded(
                              child: customOutlineButton(
                                  isRounded: true,
                                  text: "Skip Now",
                                  outlineColor: ColorConstants.primaryColor,
                                  onTap: () =>
                                      Get.offAll(() => const HomePage())),
                            ),
                          SizedBox(width: 1.sw > 700 ? 30.r : 12.r),
                          Expanded(
                            child: ReactiveFormConsumer(
                                builder: (context, _, child) {
                              CustomLogger.debug("form raw values --->");

                              CustomLogger.debug(controller.form.rawValue);
                              CustomLogger.debug("form raw values");
                              final isValidForm = controller.form.valid &&
                                  controller.form.dirty;
                              final allChanged =
                                  isFormSameAsInitial(controller.form);

                              CustomLogger.debug("is valid form $isValidForm");

                              CustomLogger.debug(
                                  "ALL VALUES ARE CHANGED  :  $allChanged");

                              return customElevatedButton(
                                  isSmall: true,
                                  isRounded: true,
                                  isTextBold: true,
                                  backColor: ColorConstants.primaryColor
                                      .withOpacity((controller.form.valid &&
                                              controller.form.dirty)
                                          ? 1
                                          : 0.4),
                                  text: "Save",
                                  onTap: () {
                                    if (controller.form.invalid) {
                                      controller.form.controls
                                          .forEach((key, control) {
                                        control.markAsDirty();
                                        control.markAsTouched();
                                        control.updateValueAndValidity();
                                      });
                                      return;
                                    }

                                    if (!controller.form.dirty) {
                                      return;
                                    }

                                    CustomLogger.debug("<<<< going down >>>>>");
                                    final member = MemberModel.fromJson(
                                        controller.member!.toJson());

                                    CustomLogger.debug(controller.form
                                        .control("firstName")
                                        .value);

                                    CustomLogger.debug(controller.form
                                        .control("lastName")
                                        .value);

                                    CustomLogger.debug(controller.form
                                        .control("emailID")
                                        .value);
                                    member.firstName = controller.form
                                        .control("firstName")
                                        .value
                                        .trim();
                                    member.lastName = controller.form
                                        .control("lastName")
                                        .value
                                        .trim();
                                    member.emailId = controller.form
                                        .control("emailID")
                                        .value
                                        .trim();
                                    member.profilePhoto =
                                        controller.profilePic.value ?? "";

                                    CustomLogger.debug(member.toJson());
                                    overlayLoading(controller.editMemberProfile(
                                        savedMember: member,
                                        onError: (msg) => overlaySnackBar(
                                            message: msg, error: true),
                                        onSuccess: isNewUser
                                            ? () => Get.offAll(
                                                () => const HomePage())
                                            : () => Get.back()));
                                  });
                            }),
                          ),
                        ],
                      ),
                      const SizedBox(height: 70),
                    ],
                  )),
            ),
          ),
        ),
      ),
    ));
  }
}
