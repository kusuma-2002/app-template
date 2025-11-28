import 'package:flutter/material.dart';
import 'package:new_big_boss/templates/minimalist/widgets/mini_widgets.dart';

class HomeSearchWidget extends StatelessWidget {
  const HomeSearchWidget({super.key});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(child: searchWidget()),
        notificationButton(),
        accountButton()
      ],
    );
  }
}
