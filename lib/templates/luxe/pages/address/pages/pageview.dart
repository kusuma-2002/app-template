import 'package:flutter/material.dart';
import 'package:flutter_svg/svg.dart';
import 'package:get/get.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../../../../../constants/color_constants.dart';
import '../../../../../controller/address_controller.dart';
import '../../../background_screen.dart';
import '../address_page.dart';
import '../../cart/pages/order_confirmation_screen.dart';

class OrderFlowPage extends StatefulWidget {
  final bool isBuyNow;

  const OrderFlowPage({
    super.key,
    this.isBuyNow = false,
  });

  @override
  State<OrderFlowPage> createState() => _OrderFlowPageState();
}

class _OrderFlowPageState extends State<OrderFlowPage> {
  final PageController _pageController = PageController();
  final AddressController addressController = Get.find<AddressController>();
  int _currentPage = 0;

  void switchToOrderConfirmationPage() {
    _pageController.jumpToPage(1);
  }

  @override
  Widget build(BuildContext context) {
    return Backgroundscreen(
      page: Scaffold(
        appBar: AppBar(
          backgroundColor: Colors.transparent,
          elevation: 0,
          automaticallyImplyLeading: false,
          leading: (_currentPage == 2 || _currentPage == 3)
              ? const SizedBox.shrink() // Hide back on fail & success
              : IconButton(
                  icon: SvgPicture.asset(
                    width: 14.w,
                    height: 14.h,
                    "lib/assets/icons/luxe/arrow_back.svg",
                    color: Theme.of(context).brightness == Brightness.light
                        ? ColorConstantsThemeT3.subtextColor
                        : ColorConstantsdarkThemeT3.textColor,
                  ),
                  onPressed: () {
                    if (_currentPage > 0) {
                      _pageController.jumpToPage(0);
                    } else {
                      Get.back();
                    }
                  },
                ),
          title: Center(
            child: Padding(
              padding: EdgeInsets.only(right: 30.w),
              child: Text(
                "Order confirmation",
                style: TextStyle(
                  color: Theme.of(context).brightness == Brightness.light
                      ? ColorConstantsThemeT3.textColor
                      : ColorConstantsdarkThemeT3.textColor,
                  fontSize: 18.r,
                  fontWeight: FontWeight.w600,
                  fontFamily: "Lato",
                ),
              ),
            ),
          ),
        ),
        body: Padding(
          padding: EdgeInsets.only(top: 10.h),
          child: Column(
            children: [
              Obx(() {
                return addressController.getAddressList.isNotEmpty
                    ? _buildOrderProgressIndicator(context)
                    : const SizedBox();
              }),
              Expanded(
                child: PageView(
                  controller: _pageController,
                  physics: const NeverScrollableScrollPhysics(),
                  onPageChanged: (index) {
                    setState(() {
                      _currentPage = index;
                    });
                  },
                  children: [
                    AddressPage(
                      isAddChange: true,
                      isBuyNow: widget.isBuyNow,
                      onProceed: switchToOrderConfirmationPage,
                    ),
                    OrderConfirmPage(
                      isBuyNow: widget.isBuyNow,
                      onChangeAddress: () {
                        _pageController.jumpToPage(0);
                      },
                    ),
                    // PayementFailPage(
                    //   isBuyNow: widget.isBuyNow,
                    //   onRetry: () {
                    //     _pageController.jumpToPage(1);
                    //   },
                    //   currentStep: 2,
                    //   totalSteps: 3,
                    // ),
                    // const SuccessPage(
                    //   showProgressBar: true,
                    //   currentStep: 3,
                    //   totalSteps: 3,
                    // )
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildOrderProgressIndicator(BuildContext context) {
    int totalSteps = 3;
    double progressValue;

    if (_currentPage == 3) {
      progressValue = 1.0; // Step 3/3
    } else if (_currentPage == 2) {
      progressValue = 2 / totalSteps; // Step 2/3
    } else {
      progressValue = (_currentPage + 1) / totalSteps;
    }

    String stepLabel = 'Step ${_currentPage == 3 ? 3 : _currentPage + 1}/3';

    return Container(
      padding: EdgeInsets.symmetric(horizontal: 20.w, vertical: 20.h),
      color: Theme.of(context).brightness == Brightness.light
          ? ColorConstantsThemeT3.disabledColor.withOpacity(0.2)
          : ColorConstantsdarkThemeT3.primartdarkColor,
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Expanded(
            child: ClipRRect(
              borderRadius: BorderRadius.circular(10),
              child: LinearProgressIndicator(
                value: progressValue,
                backgroundColor:
                    Theme.of(context).brightness == Brightness.light
                        ? ColorConstantsThemeT3.disabledColor
                        : ColorConstantsdarkThemeT3.backgroundBoxColor,
                valueColor: AlwaysStoppedAnimation<Color>(
                  ColorConstantsThemeT3.primaryColor,
                ),
                minHeight: 4.w,
              ),
            ),
          ),
          SizedBox(width: 12.w),
          Text(
            stepLabel,
            style: const TextStyle(
              fontFamily: "Lato",
              color: Colors.grey,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}
