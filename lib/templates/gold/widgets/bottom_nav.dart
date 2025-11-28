import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:get/get.dart';
import 'package:new_big_boss/constants/color_constants.dart';
import 'package:new_big_boss/controller/main_page_controller.dart';
import '../../../controller/cart_controller.dart';

class BottomNavBar extends StatefulWidget {
  const BottomNavBar({super.key});

  @override
  State<BottomNavBar> createState() => _BottomNavBarState();
}

class _BottomNavBarState extends State<BottomNavBar>
    with SingleTickerProviderStateMixin {
  final MainPageController controller = Get.find();
  final CartController cartController = Get.find();
  late AnimationController _travelController;
  late Animation<double> _travelAnimation;
  final List<GlobalKey> _tabKeys = List.generate(4, (_) => GlobalKey());
  double _indicatorPosition = 0.0;
  double _indicatorTargetPosition = 0.0;

  @override
  void initState() {
    super.initState();

    _travelController = AnimationController(
      duration: const Duration(milliseconds: 200),
      vsync: this,
    );

    _travelAnimation = CurvedAnimation(
      parent: _travelController,
      curve: Curves.easeInOutCubic,
    );

    _travelController.addListener(() {
      setState(() {
        _indicatorPosition = _travelAnimation.value *
                (_indicatorTargetPosition - _indicatorPosition) +
            _indicatorPosition;
      });
    });

    _travelController.addStatusListener((status) {
      if (status == AnimationStatus.completed) {
        controller.setCurrentIndex = controller.targetIndex;
        controller.isAnimating = false;
        _travelController.reset();

        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (mounted) {
            setState(() {
              _indicatorPosition = _getTabPosition(controller.currentIndex);
            });
          }
        });
      }
    });

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        setState(() {
          _indicatorPosition = _getTabPosition(controller.currentIndex);
        });
      }
    });
  }

  @override
  void dispose() {
    _travelController.dispose();
    super.dispose();
  }

  double _getTabPosition(int index) {
    final RenderBox? renderBox =
        _tabKeys[index].currentContext?.findRenderObject() as RenderBox?;
    if (renderBox == null) return 0;

    final position = renderBox.localToGlobal(Offset.zero);
    return position.dx + renderBox.size.width / 2;
  }

  void _handleTabTap(int index) {
    if (controller.currentIndex == index || controller.isAnimating) return;

    controller.targetIndex = index;
    controller.isAnimating = true;

    _indicatorTargetPosition = _getTabPosition(index);

    _travelController.forward(from: 0.0);
  }

  Widget _buildNavItem(
    BuildContext context,
    String iconPath,
    int index, {
    int? count,
  }) {
    final isActive = controller.currentIndex == index;

    return Container(
      key: _tabKeys[index],
      height: 70.h,
      width: 70.w,
      alignment: Alignment.center,
      child: Stack(
        alignment: Alignment.center,
        clipBehavior: Clip.none,
        children: [
          if (isActive)
            Container(
              height: 60.h,
              width: 60.w,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient:  LinearGradient(
                  begin: Alignment(-0.9, -0.4),
                  end: Alignment(0.9, 0.4),
                  colors: [
                    ColorConstantsThemeT4.outlinePrimary,
                    ColorConstantsThemeT4.outlineSecondary,
                  ],
                  stops: [0.2224, 0.9977],
                ),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.1),
                    blurRadius: 8,
                    offset: const Offset(0, 2),
                  ),
                ],
              ),
              child:Theme.of(context).brightness ==Brightness.light? Container(
                margin: EdgeInsets.all(1.0),
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient:  LinearGradient(
                    begin: Alignment(0.0, -1.0),
                    end: Alignment(0.0, 1.0),
                    colors: [
                      ColorConstantsThemeT4.primaryColor,
                      ColorConstantsThemeT4.secondary,
                    ],
                  ),
                ),
              ):Container(
                margin: EdgeInsets.all(1.0),
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient:  LinearGradient(
                    begin: Alignment(0.0, -1.0),
                    end: Alignment(0.0, 1.0),
                    colors: [
                      ColorConstantsdarkThemeT4.primaryColor,
                      ColorConstantsdarkThemeT4.secondary,
                    ],
                  ),
                ),
              ),
            ),
          Container(
            height: 40.h,
            width: 40.w,
            alignment: Alignment.center,
            child: SvgPicture.asset(
              iconPath,
              height: 24.h,
              width: 24.w,
              color: isActive
                  ? Theme.of(context).brightness==Brightness.light? ColorConstantsThemeT4.primaryTextColor:ColorConstantsdarkThemeT4.backgroundColor
                  : (Theme.of(context).brightness == Brightness.light
                      ? Colors.grey[600]
                      : Colors.white70),
            ),
          ),
          if (count != null && count > 0)
            Positioned(
              right: 6.w, // Adjust position
              top: 6.h, // Adjust position
              child: Container(
                height: 10.h,
                width: 10.w,
                decoration: BoxDecoration(
                  color: Colors.red,
                  shape: BoxShape.circle,
                  border: isActive
                      ? Border.all(
                          color: Colors.white,
                          width: 1.5,
                        )
                      : null,
                ),
              ),
            ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Obx(
      () => Container(
        height: 70.h,
        child: Container(
          margin: EdgeInsets.only(top: 0.5),
          decoration: BoxDecoration(
            color: Theme.of(context).brightness == Brightness.light
                ? Colors.white
                : Colors.black,
            borderRadius: BorderRadius.only(
              topLeft: Radius.circular(20.r),
              topRight: Radius.circular(20.r),
            ),
          ),
          child: Column(
            children: [
              Expanded(
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                  children: [
                    GestureDetector(
                      onTap: () => _handleTabTap(0),
                      behavior: HitTestBehavior.opaque,
                      child: _buildNavItem(
                        context,
                        "lib/assets/icons/gold/roofing.svg",
                        0,
                      ),
                    ),
                    GestureDetector(
                      onTap: () => _handleTabTap(1),
                      behavior: HitTestBehavior.opaque,
                      child: _buildNavItem(
                        context,
                        "lib/assets/icons/gold/checklist.svg",
                        1,
                      ),
                    ),
                    GestureDetector(
                      onTap: () => _handleTabTap(2),
                      behavior: HitTestBehavior.opaque,
                      child: _buildNavItem(
                        context,
                        "lib/assets/icons/gold/deployed_code.svg",
                        2,
                      ),
                    ),
                    GestureDetector(
                      onTap: () => _handleTabTap(3),
                      behavior: HitTestBehavior.opaque,
                      child: _buildNavItem(
                        context,
                        "lib/assets/icons/gold/shopping_bag.svg",
                        3,
                        count: cartController.totalItems(),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
