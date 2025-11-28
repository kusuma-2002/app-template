/// Company: AppifyRetail.
/// Author: Kusuma
/// Version: 1.0
/// Date: 2024-11-18
///
/// Description:

/// The `CancelSuccessPage` shows a confirmation that an order cancellation request has been sent, along with a summary of the order items.
///  It provides two main actions: "Re-order" to add the canceled order's items back to the cart and redirect the user to the cart page.
/// "Continue shopping" to take the user back to the home page.
///  The page also includes a back button and a visual representation of a successful cancellation.

/// Modifications:
///
///

import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
// import 'package:new_big_boss/templates/base/widgets/custom_snackbar.dart';
import '../../../../../constants/color_constants.dart';
import '../../../../../controller/cart_controller.dart';
import '../../../../../controller/main_page_controller.dart';
import '../../../../../utils/custom_logger.dart';
import '../../../utils/modal_sheets.dart';
import '../../../../../models/order_history_model.dart';
import '../../../../../models/product_model.dart';
import '../../../widgets/custom_snackbar.dart';
import '../../../widgets/mini_widgets.dart';
import '../../background_screen.dart';
import '../../cart/widgets/order_items_list.dart';

class CancelSuccessPage extends StatelessWidget {
  final OrderHistoryModel order;
  const CancelSuccessPage({super.key, required this.order});

  @override
  Widget build(BuildContext context) {
    final MainPageController mainPageController = Get.find();
    final CartController cartController = Get.find();

    Future<void> reorder() async {
      List<ProductModel> proList = [];
      Map<int, int> itemQty = {};
      try {
        for (var item in order.items) {
          final pro = await cartController.getProduct(
              productID: item.productID,
              onError: (msg) => overlaySnackBar(message: msg, error: true));
          if (pro != null) {
            final selectedItem = pro.prices
                .firstWhereOrNull((element) => element.priceID == item.priceID);
            if (selectedItem != null) {
              itemQty[selectedItem.priceID] = item.quantity;
              proList.add(ProductModel(
                  productID: pro.productID,
                  productName: pro.productName,
                  description: pro.description,
                  category: pro.category,
                  brand: pro.brand,
                  color: pro.color,
                  uom: pro.uom,
                  currency: pro.currency,
                  isAvailable: pro.isAvailable,
                  hsnCode: pro.hsnCode,
                  isNew: pro.isNew,
                  prices: [selectedItem],
                  images: pro.images));
            }
          }
        }
        cartController.addMultipleItems(proList, itemQty);
        mainPageController.setCurrentIndex = 2;
        Get.back();
      } catch (e) {
        CustomLogger.error(e);
      }
    }

    return Backgroundscreen(
      page: Scaffold(
        appBar: AppBar(
          leading: customBackButton(context),
        ),
        body: ListView(
          padding: EdgeInsets.symmetric(horizontal: 23.r),
          children: [
            Row(
              children: [
                Image.asset("lib/assets/images/minimalist/double-check.gif",
                    width: 60.r),
                Expanded(
                    child: Text(
                  "Order cancellation request has been sent. It will take few minutes to update",
                  style: TextStyle(
                      color: ColorConstants.primaryColor,
                      fontWeight: FontWeight.bold,
                      fontSize: 15.r),
                ))
              ],
            ),
            Container(
              padding: EdgeInsets.symmetric(horizontal: 10.r),
              margin: EdgeInsets.symmetric(vertical: 15.r),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(10.r),
                boxShadow: ColorConstants.boxShadow,
              ),
              child: OrderItemsList(order: order, showdivider: false),
            ),
            Semantics(
              enabled: true,
              focusable: true,
              child: Row(
                children: [
                  customElevatedButton(
                      text: "Re-order",
                      onTap: () => pageLoading(context, reorder())),
                  SizedBox(width: 10.r),
                  Expanded(
                      child: customOutlineButton(
                          text: "Continue shopping",
                          outlineColor: ColorConstants.primaryColor,
                          onTap: () {
                            mainPageController.setCurrentIndex = 0;
                            Get.back();
                          }))
                ],
              ),
            ),
            const SizedBox(
              height: 70,
            )
          ],
        ),
      ),
    );
  }
}
