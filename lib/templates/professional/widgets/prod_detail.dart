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
      padding: EdgeInsets.only(bottom: 5.r, left: 8.r, right: 10.r),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            product.brand,
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                color: ColorConstantsThemeT2.primaryColor,
                fontWeight: FontWeight.bold,
                fontSize: 12.r),
          ),
          SizedBox(height: 4.r),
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
                          height: 1.05.r,
                          fontSize: 22.r),
                    ),
                  ),
                  Text(
                    getIndRupee(discAmount),
                    style: TextStyle(
                      fontSize: 16.r,
                      fontWeight: FontWeight.bold,
                      color: Colors.black,
                    ),
                  ),
                  SizedBox(width: 8.r),
                  Text(
                    getIndRupee(controller.selectedPrize?.price ?? 0),
                    style: TextStyle(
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
              padding: EdgeInsets.only(top: 4.r),
              child: Text(
                "(Incl. of all taxes)",
                style: TextStyle(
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
