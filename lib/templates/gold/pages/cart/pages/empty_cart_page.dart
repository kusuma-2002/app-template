import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:new_big_boss/constants/color_constants.dart';

import '../../../widgets/app_bar.dart';

class EmptyShoppingCart extends StatefulWidget {
  const EmptyShoppingCart({super.key});

  @override
  State<EmptyShoppingCart> createState() => _EmptyShoppingCartState();
}

class _EmptyShoppingCartState extends State<EmptyShoppingCart> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: ColorConstantsTheme.backgroundBoxColor,
      appBar: customAppBar(context, title: "Shopping Cart"),
      body: Padding(
        padding: const EdgeInsets.only(top: 50),
        child: Column(
          children: [
            SizedBox(
              width: double.infinity,
              child: SvgPicture.asset(
                fit: BoxFit.fill,
                Theme.of(context).brightness == Brightness.light
                    ? "lib/assets/images/template2/cart-light.svg"
                    : "lib/assets/images/template2/cart-dark.svg",
              ),
            ),
            const SizedBox(
              height: 40,
            ),
            Text(
              "Your Cart Feels Lonely!",
              style: TextStyle(
                fontSize: 20,
                fontFamily: "Plus Jakarta Sans Italic",
                color: ColorConstantsTheme.iconColor,
              ),
              textAlign: TextAlign.center,
            ),
            Text(
              "Find Something You Love And Start\nShopping Now!",
              style: TextStyle(
                color: ColorConstantsTheme.primaryColor,
                fontSize: 20,
                fontWeight: FontWeight.bold,
                fontFamily: "Plus Jakarta Sans Italic",
              ),
              textAlign: TextAlign.center,
            )
          ],
        ),
      ),
    );
  }
}
