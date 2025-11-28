// Company: AppifyRetail.
// Author: Kiran
// Version: 1.0
// Date: 2024-11-18

// Description:
// This MainPageController manages app settings like the current page index, app version, and system configuration.
// It also handles fetching and updating system configuration and SMS service settings.

// Modifications:

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../constants/enum.dart';
import '../utils/custom_logger.dart';
import '../data/repositories/lookup_repo.dart';
import '../data/repositories/member_repo.dart';
import '../models/system_config_model.dart';

class MainPageController extends GetxController
    with GetSingleTickerProviderStateMixin
    implements GetxService {
  final MemberRepository _memberRepo = MemberRepository();

  String _appVersion = "";
  String get getAppVersion => _appVersion;
  set setAppVersion(String value) => _appVersion = value;

  OnlinePaymentType onlinePaymentType = OnlinePaymentType.fetch;

  final RxInt _currentIndex = 0.obs;
  int get currentIndex => _currentIndex.value;
  set setCurrentIndex(int index) => _currentIndex.value = index;

  final RxBool _isDeliveryAvailable = true.obs;
  bool get isDeliveryAvailable => _isDeliveryAvailable.value;

  void changeIndex(int index) {
    _currentIndex.value = index;
  }

  void resetController() {
    _currentIndex.value = 0;
  }

  final _isAnimating = false.obs;
  final _targetIndex = 0.obs;

  // Travel animation specific properties
  double startPosition = 0.0;
  double endPosition = 0.0;

  // Animation controllers
  late AnimationController animationController;
  late Animation<double> animation;
  late Animation<double> travelAnimation;

  // Getters for animation state
  bool get isAnimating => _isAnimating.value;
  int get targetIndex => _targetIndex.value;

  // Setters for animation state
  set isAnimating(bool value) {
    _isAnimating.value = value;
  }

  set targetIndex(int index) {
    _targetIndex.value = index;
  }

  @override
  void onInit() {
    super.onInit();

    // Initialize the main animation controller
    animationController = AnimationController(
      duration: const Duration(milliseconds: 500),
      vsync: this,
    );

    // Set up the main page transition animation
    animation = CurvedAnimation(
      parent: animationController,
      curve: Curves.easeOut,
    );

    // Set up the travel animation for the tab indicator
    travelAnimation = CurvedAnimation(
      parent: animationController,
      // Use a curve that starts fast and then slows down for natural movement
      curve: Curves.easeOutQuad,
    );

    // Animation completion listener
    animationController.addStatusListener((status) {
      if (status == AnimationStatus.completed) {
        // Animation completed, update current index and reset
        _currentIndex.value = _targetIndex.value;
        _isAnimating.value = false;
        animationController.reset();
      }
    });
  }

  // Standard page animation (without travel effect)
  void animateToPage(int index) {
    if (_currentIndex.value == index || _isAnimating.value) return;

    _targetIndex.value = index;
    _isAnimating.value = true;
    animationController.forward();
  }

  // Start the travel animation with position data
  void startTravelAnimation(double startX, double endX, int index) {
    if (_currentIndex.value == index || _isAnimating.value) return;

    // Store the positions for the animation
    startPosition = 0; // Relative to the container
    endPosition = endX - startX; // Relative movement needed

    _targetIndex.value = index;
    _isAnimating.value = true;
    animationController.forward();
  }

  @override
  void onClose() {
    animationController.dispose();

    super.onClose();
  }

  SystemConfigModel? _systemConfig;
  SystemConfigModel? get getSystemConfig => _systemConfig;

  Future<void> systemConfigFn({required String module}) async {
    if (_systemConfig != null) {
      return;
    }

    try {
      final lookUpRepo = LookUpRepo();
      final response = await lookUpRepo.getSystemConfigInfo(module: module);
      if (response.statusCode == 200) {
        _systemConfig =
            SystemConfigModel.fromJson(response.data as List<dynamic>);
        await getSmsService();
      }
    } catch (e) {
      CustomLogger.error(e);
    }
  }

  Future<void> getSmsService() async {
    try {
      final response = await _memberRepo.getSMSsettings();
      if (response.statusCode == 200) {
        final isFirebase = response.data['isFirebase'];
        _systemConfig!.bulkSms = !isFirebase;
      }
    } catch (e) {
      CustomLogger.error(e);
    }
  }

  Future<void> checkAddressFeatureAvailability() async {
    try {
      final response = await _memberRepo.checkAddressFeatureAvailability();
      if (response.statusCode == 200) {
        CustomLogger.debug(
            "Address Feature Availability: >>>>:::: ${response.data}");
        _isDeliveryAvailable.value = response.data ?? true;
      }
    } catch (e) {
      CustomLogger.error(e);
    }
  }
}
