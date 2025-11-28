import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import '../../../../../constants/color_constants.dart';
import '../../../../../controller/product_controller.dart';
import '../../../../../controller/product_details_controller.dart';
import '../../../../../models/product_model.dart';
import '../../../utils/mini_func.dart';

class NewProductInfoWidget extends StatelessWidget {
  final ProductModel product;
  const NewProductInfoWidget({super.key, required this.product});

  @override
  Widget build(BuildContext context) {
    final ProductController productController = Get.find();
    final controllerTag = product.productID.toString();
    final controller = Get.find<ProductDetailsController>(tag: controllerTag);

    return Padding(
      padding: EdgeInsets.only(bottom: 5.h, left: 8.w, right: 10.w),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            product.brand,
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                color: ColorConstantsThemeT3.primaryColor,
                fontWeight: FontWeight.bold,
                fontSize: 12.r),
          ),
          SizedBox(height: 4.h),
          GetBuilder<ProductDetailsController>(
            tag: controllerTag,
            builder: (_) {
              final pro = productController.getProductList
                  .firstWhere((e) => e.productID == product.productID);
              final discAmount = getDiscountAmt(
                actualAmount: controller.selectedPrize?.price ?? 0,
                discountType: pro.discountType,
                discountValue: pro.discountValue,
              );

              return Row(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  Expanded(
                    child: Text(
                      product.productName,
                      style: Theme.of(context).textTheme.titleLarge?.copyWith(
                          fontWeight: FontWeight.w500,
                          height: 1.05.h,
                          fontSize: 22.r),
                    ),
                  ),
                  Text(
                    getIndRupee(discAmount),
                    style: TextStyle(
                      fontFamily: "Lato",
                      fontSize: 16.r,
                      fontWeight: FontWeight.bold,
                      color: Colors.black,
                    ),
                  ),
                  SizedBox(width: 8.w),
                  Text(
                    getIndRupee(controller.selectedPrize?.price ?? 0),
                    style: TextStyle(
                      fontFamily: "Lato",
                      fontSize: 12.r,
                      color: Colors.grey,
                      decoration: TextDecoration.lineThrough,
                    ),
                  ),
                ],
              );
            },
          ),
          if (controller.selectedProduct != null)
            Padding(
              padding: EdgeInsets.only(top: 4.h),
              child: Text(
                "(Incl. of all taxes)",
                style: TextStyle(
                  fontFamily: "Lato",
                  fontSize: 12.r,
                  color: Colors.grey,
                ),
              ),
            ),
        ],
      ),
    );
  }
}
