import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:lottie/lottie.dart';
import 'package:new_big_boss/templates/professional/background_screen.dart';

import '../../../../../constants/color_constants.dart';
import '../../../../../constants/enum.dart';
import '../../../../../controller/address_controller.dart';
import '../../../../../controller/cart_controller.dart';
import '../../../../../controller/main_page_controller.dart';
import '../../../../../controller/member_controller.dart';
import '../../../widgets/app_bar.dart';
import '../../../widgets/custom_snackbar.dart';
import '../../../widgets/mini_widget.dart';
import '../../address/address_page.dart';
import '../../profile/pages/edit_profile_page.dart';
import '../widgets/order-stepper.dart';

// class OrderConfirmPage extends StatefulWidget {
//   final bool isBuyNow;
//   final VoidCallback? onChangeAddress;

//   const OrderConfirmPage(
//       {super.key, this.isBuyNow = false, this.onChangeAddress});

//   @override
//   State<OrderConfirmPage> createState() => _OrderConfirmPageState();
// }

// class _OrderConfirmPageState extends State<OrderConfirmPage> {
//   @override
//   Widget build(BuildContext context) {
//     final CartController cartController = Get.find();
//     final MainPageController mainPageController = Get.find();
//     if (mainPageController.onlinePaymentType == OnlinePaymentType.yes) {
//       cartController.isOnlinePayment.value = true;
//     } else {
//       cartController.isOnlinePayment.value = false;
//     }
//     final CartController controller = Get.find();
//     print(
//         '<------------------------------------OrderConfirmPage------------------------------------>');
//     return Backgroundscreen(
//       page: Scaffold(
//         resizeToAvoidBottomInset: false,
//         backgroundColor: Theme.of(context).scaffoldBackgroundColor,
//         // appBar: customAppBar(context,
//         //     showBackButton: true, title: 'Order confirmation'),
//         body: (!widget.isBuyNow && cartController.getFetchedCartItems.isEmpty)
//             ? Column(
//                 mainAxisAlignment: MainAxisAlignment.start,
//                 children: [
//                   SizedBox(height: 50.r),
//                   Image.asset("lib/assets/images/minimalist/no-items.png",
//                       width: 140.r, height: 177.r, fit: BoxFit.fitHeight),
//                   Text(
//                     "Your shopping cart is empty",
//                     style: Theme.of(context).textTheme.bodyLarge?.copyWith(
//                         fontSize: 18.r,
//                         color: ColorConstantsThemeT2.primaryColor),
//                   )
//                 ],
//               )
//             : GetBuilder<AddressController>(builder: (_) {
//                 return FutureBuilder<OrderValidationResult>(
//                     future: controller.checkBeforeOrderConfirmation(
//                       isBuyNow: widget.isBuyNow,
//                       isValidateUserAddress: false,
//                       onError: (msg) =>
//                           overlaySnackBar(message: msg, error: true),
//                     ),
//                     builder: (context, snapshot) {
//                       if (snapshot.connectionState == ConnectionState.waiting) {
//                         return Center(child: customLoading());
//                       }
//                       if (snapshot.hasData) {
//                         final orderValidationResult = snapshot.data;
//                         if (orderValidationResult ==
//                             OrderValidationResult.missingAddress) {
//                           Get.off(() => const AddressPage(isAddChange: true));
//                         } else if (orderValidationResult ==
//                             OrderValidationResult.missingEmail) {
//                           Get.off(() => const ProfileEditScreen());
//                         } else if (orderValidationResult ==
//                             OrderValidationResult.vendorUnavailable) {
//                           return Padding(
//                             padding: EdgeInsets.symmetric(horizontal: 15.r),
//                             child: Column(
//                               children: [
//                                 LottieBuilder.network(
//                                   "https://lottie.host/92af8fd2-14c4-4543-973b-fc08640ac57b/0wsgLEhUcw.json",
//                                   height: 150,
//                                 ),
//                                 const SizedBox(height: 30),
//                                 Text(
//                                   "Ooopss... Something went wrong",
//                                   style: Theme.of(context).textTheme.bodyMedium,
//                                 )
//                               ],
//                             ),
//                           );
//                         } else if (orderValidationResult ==
//                             OrderValidationResult.success) {
//                           return OrderStepperWidget(
//                             isBuyNow: widget.isBuyNow,
//                             onChangeAddress: widget.onChangeAddress,
//                           );
//                         }
//                         return Center(child: customLoading());
//                       }
//                       return Center(child: customLoading());
//                     });
//               }),
//       ),
//     );
//   }
// }

////////////////////////////////////////////////
class OrderConfirmPage extends StatefulWidget {
  final bool isBuyNow;
  final VoidCallback? onChangeAddress;

  const OrderConfirmPage(
      {super.key, this.isBuyNow = false, this.onChangeAddress});

  @override
  State<OrderConfirmPage> createState() => _OrderConfirmPageState();
}

class _OrderConfirmPageState extends State<OrderConfirmPage> {
  final CartController cartController = Get.find();
  final MainPageController mainPageController = Get.find();

  late Future<OrderValidationResult> _validationFuture;

  @override
  void initState() {
    super.initState();
    cartController.isOnlinePayment.value =
        mainPageController.onlinePaymentType == OnlinePaymentType.yes;

    _validationFuture = cartController.checkBeforeOrderConfirmation(
      isBuyNow: widget.isBuyNow,
      isValidateUserAddress: false,
      onError: (msg) => overlaySnackBar(message: msg, error: true),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (!widget.isBuyNow && cartController.getFetchedCartItems.isEmpty) {
      return Backgroundscreen(
        page: Scaffold(
          resizeToAvoidBottomInset: false,
          backgroundColor: Theme.of(context).scaffoldBackgroundColor,
          body: Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                SizedBox(height: 50.r),
                Image.asset(
                  "lib/assets/images/minimalist/no-items.png",
                  width: 140.r,
                  height: 177.r,
                  fit: BoxFit.fitHeight,
                ),
                Text(
                  "Your shopping cart is empty",
                  style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                        fontSize: 18.r,
                        color: ColorConstantsThemeT2.primaryColor,
                      ),
                ),
              ],
            ),
          ),
        ),
      );
    }

    return Backgroundscreen(
      page: Scaffold(
        resizeToAvoidBottomInset: false,
        backgroundColor: Theme.of(context).scaffoldBackgroundColor,
        body: GetBuilder<AddressController>(
          builder: (_) {
            return FutureBuilder<OrderValidationResult>(
              future: _validationFuture,
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return Center(child: customLoading());
                }

                if (snapshot.hasData) {
                  final result = snapshot.data!;
                  if (result == OrderValidationResult.missingAddress) {
                    Get.off(() => const AddressPage(isAddChange: true));
                    return const SizedBox();
                  } else if (result == OrderValidationResult.missingEmail) {
                    Get.off(() => const ProfileEditScreen());
                    return const SizedBox();
                  } else if (result ==
                      OrderValidationResult.vendorUnavailable) {
                    return Padding(
                      padding: EdgeInsets.symmetric(horizontal: 15.r),
                      child: Column(
                        children: [
                          LottieBuilder.network(
                            "https://lottie.host/92af8fd2-14c4-4543-973b-fc08640ac57b/0wsgLEhUcw.json",
                            height: 150,
                          ),
                          const SizedBox(height: 30),
                          Text(
                            "Ooopss... Something went wrong",
                            style: Theme.of(context).textTheme.bodyMedium,
                          ),
                        ],
                      ),
                    );
                  } else if (result == OrderValidationResult.success) {
                    return OrderStepperWidget(
                      isBuyNow: widget.isBuyNow,
                      onChangeAddress: widget.onChangeAddress,
                    );
                  }
                }

                return Center(child: customLoading());
              },
            );
          },
        ),
      ),
    );
  }
}
