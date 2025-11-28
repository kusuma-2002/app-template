import 'package:flutter/widgets.dart';
import 'package:get/instance_manager.dart';
import 'package:new_big_boss/controller/cart_controller.dart';
import 'package:new_big_boss/templates/professional/pages/cart/widgets/customtextfield.dart';

class DeliveryInstructions extends StatefulWidget {
  const DeliveryInstructions({super.key});
  @override
  State<DeliveryInstructions> createState() => _DeliveryInstructionsState();
}

class _DeliveryInstructionsState extends State<DeliveryInstructions> {
  final controller = Get.find<CartController>();
  late final TextEditingController instructionsController;

  @override
  void initState() {
    super.initState();
    instructionsController =
        TextEditingController(text: controller.deliveryInstructions);
    instructionsController.addListener(() {
      controller.deliveryInstructions = instructionsController.text;
    });
  }

  @override
  void dispose() {
    controller.deliveryInstructions = '';
    instructionsController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return CustomTextField(
      isReq: false,
      label: "Delivery Instructions",
      controller: instructionsController,
      hintText: "E.g. Door code, bell, etc.",
      onChange: (v) {
        controller.deliveryInstructions = v;
      },
    );
  }
}
