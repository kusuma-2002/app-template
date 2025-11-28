import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:new_big_boss/constants/color_constants.dart';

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
      body: Padding(
        padding: const EdgeInsets.only(top: 50),
        child: Column(
          children: [
            Row(
              children: [
                Padding(
                  padding: const EdgeInsets.all(8.0),
                  child: IconButton(
                    icon: SvgPicture.asset(
                      "lib/assets/icons/modern/arrow_left.svg",
                      color: ColorConstantsTheme.iconColor,
                    ),
                    onPressed: () {},
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.all(8.0),
                  child: Text(
                    "Shopping cart",
                    style: TextStyle(
                        color: ColorConstantsTheme.iconColor,
                        fontSize: 24,
                        fontWeight: FontWeight.w500),
                  ),
                ),
              ],
            ),
            Padding(
              padding: const EdgeInsets.only(top: 230),
              child: Center(
                  child: SvgPicture.asset("lib/assets/images/modern/cart.svg",
                      color: Theme.of(context).brightness == Brightness.dark
                          ? ColorConstantsdarkTheme.textColor
                          : ColorConstantsTheme.greyColor)),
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
