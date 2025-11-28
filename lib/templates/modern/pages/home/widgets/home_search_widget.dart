/// Company: ThreadNest Fashions.
/// Author: Kusuma
/// Version: 1.0
/// Date: 2024-11-05
///
/// Description:
/// The HomeSearchWidget includes a search bar, notification button, and account button in a row.

/// Modifications:
///
///

import 'package:flutter/material.dart';

import '../../../widgets/mini_widget.dart';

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
