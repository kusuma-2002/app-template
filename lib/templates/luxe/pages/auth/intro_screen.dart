import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';

import '../../../../constants/color_constants.dart';
import 'new_pages/login_page.dart';

class IntroScreen extends StatelessWidget {
  const IntroScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: ColorConstantsThemeT3.backgroundBoxColor,
      body: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const SizedBox(height: 60),
          const Spacer(),
          SizedBox(
            height: 153.6.h,
            width: 192.w,
            child: Image.network(
              'https://s3-alpha-sig.figma.com/img/a2a9/9b80/245b736317abf786a0cea7fe257d6112?Expires=1743984000&Key-Pair-Id=APKAQ4GOSFWCW27IBOMQ&Signature=GPFSDLDX41IGx3DvcbGVK-6p-OPVj1pUtvVq1KEqDR4FsSbsCy~z2mT4BSCMUeJ-yHs1Ao0otQjrpaB1UA0DAECesneS8qXoY0~72Tv06oqK3a7SqUIHtZw4LmYUuABSnO1BPA~5Mqpsbj2FsIXxbDQTNC9xgLoByKCTQsIgUCLHMNZI9L3hTjiYFcgmnvfcob80nHx6jKj69tn7t2CH-8JhJMRzQ81Gh6-ffP2fcHi7Udgqxfh9Sqzr0V-WK4bytzYegQSIkCRxIsQvps5QGZfuocBVFwW6B0XLQjfmibCx~KHIcxG1FzTVPhU8F9foCjal09ih1YrbCU1LMpC1MQ__',
              fit: BoxFit.contain,
            ),
          ),

          Text(
            'Shop Smarter,\nFaster, And Better.',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontFamily: "Lato Italic",
              color: ColorConstantsThemeT3.subtextColor,
              fontSize: 32,
              fontWeight: FontWeight.w700,
              height: 1.2,
            ),
          ),
          const Spacer(),
          // Button
          Container(
            margin: const EdgeInsets.symmetric(horizontal: 20),
            height: 60.h,
            width: double.infinity,
            child: ElevatedButton(
              onPressed: () => Get.to(() => const NewLoginPage(
                    loginpage: true,
                  )),
              style: ElevatedButton.styleFrom(
                backgroundColor: ColorConstantsThemeT3.primaryColor,
                // minimumSize: const Size(, 56),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(15),
                ),
              ),
              child: const Text(
                "Let's get started",
                style: TextStyle(
                  fontFamily: "Lato",
                  fontSize: 16,
                  color: Colors.white,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ),
          const SizedBox(height: 20),
        ],
      ),
    );
  }
}
