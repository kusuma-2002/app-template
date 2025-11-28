import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/svg.dart';
import 'package:get/get.dart';
import 'package:new_big_boss/constants/color_constants.dart';
import 'package:new_big_boss/controller/address_controller.dart';
import 'package:new_big_boss/templates/professional/background_screen.dart';
import 'package:new_big_boss/templates/professional/pages/address/address_page.dart';
import 'package:new_big_boss/templates/professional/pages/cart/pages/order_confirmation_screen.dart';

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
          centerTitle: false,
          leading: (_currentPage == 2 || _currentPage == 3)
              ? const SizedBox.shrink()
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
          title: Padding(
            padding: EdgeInsets.only(right: 30.w),
            child: Text(
              "Order confirmation",
              style: TextStyle(
                color: Theme.of(context).brightness == Brightness.light
                    ? ColorConstantsThemeT3.textColor
                    : ColorConstantsdarkThemeT3.textColor,
                fontSize: 18.r,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          bottom: PreferredSize(
            preferredSize: const Size.fromHeight(4.0),
            child: Container(
              height: 2.0,
              decoration: BoxDecoration(
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.2),
                    spreadRadius: 0,
                    blurRadius: 1,
                    offset: const Offset(0, 1),
                  ),
                ],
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
    final bool isLightTheme = Theme.of(context).brightness == Brightness.light;
    final double screenWidth = MediaQuery.of(context).size.width;

    // Calculate adaptive sizes based on screen width
    final double circleSize = screenWidth * 0.05;
    final double innerCircleSize = circleSize * 0.5;
    final double fontSize = screenWidth < 360 ? 10 : 12;
    final double lineWidth = screenWidth * 0.2;

    return Container(
      margin: EdgeInsets.symmetric(vertical: 20.h),
      padding:
          EdgeInsets.symmetric(horizontal: screenWidth * 0.06, vertical: 8),
      color: Theme.of(context).brightness == Brightness.light
          ? const Color(0XFFF1F1F1)
          : Colors.black,
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            flex: 2,
            child: _buildStep(
              "Delivery\ninformation",
              labelColor: _currentPage >= 0
                  ? (isLightTheme
                      ? ColorConstantsThemeT2.textColor
                      : ColorConstantsdarkThemeT2.textColor)
                  : (isLightTheme
                      ? Color(0XFF625B71).withOpacity(0.3)
                      : ColorConstantsdarkThemeT2.textColor.withOpacity(0.7)),
              innerCircleColor: _currentPage >= 0
                  ? (isLightTheme
                      ? ColorConstantsThemeT2.primaryColor
                      : ColorConstantsdarkThemeT2.primaryColor)
                  : (isLightTheme
                      ? const Color(0XFF625B71).withOpacity(0.3)
                      : ColorConstantsdarkThemeT2.textColor.withOpacity(0.5)),
              outerCircleColor: _currentPage >= 0
                  ? (isLightTheme
                      ? ColorConstantsThemeT2.primaryColor
                      : ColorConstantsdarkThemeT2.primaryColor)
                  : Colors.transparent,
              circleSize: circleSize,
              innerCircleSize: innerCircleSize,
              fontSize: fontSize,
            ),
          ),
          _buildLine(
            line: _currentPage >= 1
                ? (isLightTheme
                    ? ColorConstantsThemeT2.primaryColor
                    : ColorConstantsdarkThemeT2.primaryColor)
                : (isLightTheme
                    ? ColorConstantsThemeT2.subtextColor
                    : ColorConstantsdarkThemeT2.subtextColor),
            width: lineWidth,
          ),
          Expanded(
            flex: 2,
            child: _buildStep(
              "Order\nconfirmation",
              innerCircleColor: _currentPage >= 1
                  ? (isLightTheme
                      ? ColorConstantsThemeT2.primaryColor
                      : ColorConstantsdarkThemeT2.primaryColor)
                  : (isLightTheme
                      ? const Color(0XFF625B71).withOpacity(0.3)
                      : ColorConstantsdarkThemeT2.textColor.withOpacity(0.5)),
              outerCircleColor: _currentPage >= 1
                  ? (isLightTheme
                      ? ColorConstantsThemeT2.primaryColor
                      : ColorConstantsdarkThemeT2.primaryColor)
                  : Colors.transparent,
              labelColor: _currentPage >= 1
                  ? (isLightTheme
                      ? ColorConstantsThemeT2.textColor
                      : ColorConstantsdarkThemeT2.textColor)
                  : (isLightTheme
                      ? Color(0XFF625B71).withOpacity(0.3)
                      : ColorConstantsdarkThemeT2.textColor.withOpacity(0.7)),
              circleSize: circleSize,
              innerCircleSize: innerCircleSize,
              fontSize: fontSize,
            ),
          ),
          _buildLine(
            line: _currentPage >= 2
                ? (isLightTheme
                    ? ColorConstantsThemeT2.primaryColor
                    : ColorConstantsdarkThemeT2.primaryColor)
                : const Color(0XFF625B71).withOpacity(0.5),
            width: lineWidth,
          ),
          Expanded(
            flex: 2,
            child: _buildStep(
              "Payment",
              innerCircleColor: _currentPage >= 2
                  ? (isLightTheme
                      ? ColorConstantsThemeT2.primaryColor
                      : ColorConstantsdarkThemeT2.primaryColor)
                  : (isLightTheme
                      ? const Color(0XFF625B71).withOpacity(0.3)
                      : ColorConstantsdarkThemeT2.textColor.withOpacity(0.5)),
              outerCircleColor: _currentPage >= 2
                  ? (isLightTheme
                      ? ColorConstantsThemeT2.primaryColor
                      : ColorConstantsdarkThemeT2.primaryColor)
                  : Colors.transparent,
              labelColor: _currentPage >= 2
                  ? (isLightTheme
                      ? ColorConstantsThemeT2.textColor
                      : ColorConstantsdarkThemeT2.textColor)
                  : (isLightTheme
                      ? Color(0XFF625B71).withOpacity(0.3)
                      : ColorConstantsdarkThemeT2.textColor.withOpacity(0.7)),
              circleSize: circleSize,
              innerCircleSize: innerCircleSize,
              fontSize: fontSize,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStep(
    String label, {
    Color outerCircleColor = Colors.transparent,
    Color innerCircleColor = Colors.black,
    Color labelColor = Colors.black,
    required double circleSize,
    required double innerCircleSize,
    required double fontSize,
  }) {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Container(
          width: circleSize,
          height: circleSize,
          decoration: BoxDecoration(
            border: Border.all(color: outerCircleColor, width: 2),
            shape: BoxShape.circle,
          ),
          child: Center(
            child: Container(
              width: innerCircleSize,
              height: innerCircleSize,
              decoration: BoxDecoration(
                color: innerCircleColor,
                shape: BoxShape.circle,
              ),
            ),
          ),
        ),
        const SizedBox(height: 4),
        FittedBox(
          fit: BoxFit.scaleDown,
          child: Text(
            label,
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: fontSize,
              color: labelColor,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildLine({
    required Color line,
    required double width,
  }) {
    return Container(
      width: width,
      height: 2,
      margin: const EdgeInsets.only(top: 10),
      color: line,
    );
  }
}
