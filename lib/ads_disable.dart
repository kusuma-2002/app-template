// Company: AppifyRetail.
// Author: Kiran
// Version: 1.0
// Date: 2024-11-10

// Description:
// This code defines placeholder ad-related functionality with empty implementations for `initiateAdEnable` and `showAppOpenAd`.
// It also includes two stateless widgets, `AdBannerWidget` and `NativeBannerWidget`, which currently display empty spaces using `SizedBox`.
// Modifications:

import 'package:flutter/material.dart';

import 'utils/custom_logger.dart';

Future<void> initateAdEnable() async {}

void showAppOpenAd() {}

class AdBannerWidget extends StatelessWidget {
  const AdBannerWidget({super.key});

  @override
  Widget build(BuildContext context) {
    return const SizedBox();
  }
}

class NativeBannerWidget extends StatelessWidget {
  const NativeBannerWidget({super.key});

  @override
  Widget build(BuildContext context) {
    CustomLogger.info("RUNNING ON AD DISABLE -->");
    return const SizedBox();
  }
}
