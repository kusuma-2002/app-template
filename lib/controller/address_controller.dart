// Company: AppifyRetail.
// Author: Kiran
// Version: 1.0
// Date: 2024-11-18

// Description:
// This screen allows users to add, update, and remove their addresses.
// It also allows setting a default address and fetching location details based on the pincode.

// Modifications:

import 'package:flutter/material.dart';
import 'package:get/get.dart';
// import 'package:new_big_boss/utils/mini_func.dart';
import 'package:reactive_forms/reactive_forms.dart';
import '../constants/enum.dart';
import '../constants/string_constants.dart';
import '../utils/custom_logger.dart';
import '../data/api/service_api.dart';
import '../data/repositories/address_repo.dart';
import '../helper/google_analytics.dart';
import '../models/address_model.dart';
import '../models/lookup_model.dart';
import '../utils/mini_func.dart';
import 'cart_controller.dart';
import 'member_controller.dart';
import '../utils/routes.dart';

class AddressController extends GetxController implements GetxService {
  final AddressRepository _addressRepo = AddressRepository();
  final ServiceApi serviceApi = Get.find();

  final MemberController _memberController = Get.find();
  AddAutoFillModel? addAutoFill;

  final RxList<AddressModel> _addressList = <AddressModel>[].obs;
  List<AddressModel> get getAddressList => _addressList;

  AddressModel? _defaultAdd;
  AddressModel? get getDefaultAdd => _defaultAdd;
  void setDefaultAdd() {
    _defaultAdd = _addressList.firstWhereOrNull((add) => add.isDefault == true);
    update();
  }

  FormGroup createAddForm({AddressModel? address}) {
    return FormGroup({
      "addressID": FormControl<int>(value: address?.addressID ?? 0),
      'linkID': FormControl<int>(value: _memberController.member!.userId),
      'addressType': FormControl<int>(
          value: address?.addressType, validators: [Validators.required]),
      'address1': FormControl<String>(
          value: address?.address1 ?? "", validators: [Validators.required]),
      'address2': FormControl<String>(
          value: address?.address2 ?? "", validators: [Validators.required]),
      'landmark': FormControl<String>(value: address?.landmark ?? ""),
      'zipCode': FormControl<String>(
          value: address?.zipCode ?? "",
          validators: [Validators.required, Validators.pattern(r'^\d{6}$')]),
      'alternateNo': FormControl<String>(
          value: address?.alternateNo ?? "",
          validators: [Validators.pattern(r'^$|^[0-9]{10}$')]),
      'state': FormControl<String>(
          value: address?.state ?? "", validators: [Validators.required]),
      'country': FormControl<String>(
          value: address?.country ?? "", validators: [Validators.required]),
      'latitude': FormControl<double>(value: address?.latitude ?? 0.0),
      'longitude': FormControl<double>(value: address?.longitude ?? 0.0),
      'isDefault': FormControl<bool>(value: address?.isDefault ?? false),
      'isActive': FormControl<bool>(value: address?.isActive ?? true),
      'createdOn': FormControl<String>(
          value: address?.createdOn ?? DateTime.now().toIso8601String()),
      'modifiedOn':
          FormControl<String>(value: DateTime.now().toIso8601String()),
      'locationID': FormControl<String>(value: address?.locationID ?? ""),
      'houseNo': FormControl<String>(
          value: address?.houseNo ?? "", validators: [Validators.required]),
      'city': FormControl<String>(
          value: address?.city ?? "", validators: [Validators.required]),
    });
  }

  final RxBool _isLoading = false.obs;
  bool get isLoading => _isLoading.value;

  List<LookUpModel> _addressTypes = [];
  List<LookUpModel> get addressTypes => _addressTypes;

  final RxBool _fetchData = false.obs;
  bool get fetchData => _fetchData.value;

  bool _disableStateAndCountry = true;
  bool get getDisableStateAndCountry => _disableStateAndCountry;

  void handleAddChange(
      {required AddressModel address, required BuildContext context}) {
    final CartController cartController = Get.find();
    cartController.changeAddress(address);
  }

  Future<void> getWarehouseList(
      {required Function onError, bool isReset = false}) async {
    try {
      CustomLogger.debug(_fetchData);
      if (_addressList.isNotEmpty && !isReset) {
        return;
      }
      final snapShot = await _addressRepo.getWarehouseList();
      if (snapShot.statusCode == 200) {
        if (snapShot.message == StringConstants.noContent) {
          _addressList.value = [];
        } else {
          final filterList = (snapShot.data as List)
              .map((e) => AddressModel.fromJson(Map<String, dynamic>.from(e)))
              .toList();
          filterList.removeWhere((warehouse) => warehouse.isActive == false);
          filterList.sort((a, b) => b.createdOn.compareTo(a.createdOn));
          _addressList.value = filterList;
        }

        // setDefaultAdd();
        if (_addressTypes.isEmpty) {
          await getAddressType(onError: onError);
        }
        Future.delayed(
            const Duration(milliseconds: 100), () => updateAddIndex());
      } else {
        if (snapShot.message == StringConstants.noContent) {
          return;
        }
        CustomLogger.debug(
            "${snapShot.data} -- ${snapShot.message} -- ${snapShot.name} -- ${snapShot.statusCode}");
        onError(snapShot.message);
      }
    } catch (e) {
      CustomLogger.error(e);
      throw Exception(e);
    }
  }

  Future<void> getDefaultUserAdd() async {
    try {
      final defAdd =
          _addressList.firstWhereOrNull((add) => add.isDefault = true);
      if (defAdd == null) {
        final response = await _addressRepo.getDefaultAdd(
            isVendor: false, module: Routes.orderConfirmPage);
        if (response.statusCode == 200) {
          final defAdd =
              AddressModel.fromJson(Map<String, dynamic>.from(response.data));
          _addressList.add(defAdd);
        }
      }
    } catch (e) {
      CustomLogger.error(e);
    }
  }

  Future<void> saveAddress(
      {required AddressModel address,
      required Function onError,
      Function? onSuccess}) async {
    try {
      _isLoading.value = true;
      if (_addressList.isEmpty) {
        address.isDefault = true;
      }

      final response = await _addressRepo.saveAddress(address);
      if (response.statusCode == 200) {
        final newAdd =
            AddressModel.fromJson(Map<String, dynamic>.from(response.data));
        if (address.addressID > 0) {
          _addressList.removeWhere((add) => add.addressID == address.addressID);
        } else {
          GoogleAnalayticsClass.updateGoogleAnalaytics(
              StringConstants.addAddress,
              {"userID": _memberController.member!.userId});
        }

        if (_addressList.isEmpty) {
          final CartController cartController = Get.find();
          cartController.changeAddress(newAdd);
          cartController.updateSelectedAdd();
        }

        // if(address.isDefault){
        //     final prevDefaultAdd = _addressList.firstWhereOrNull((add) => add.isDefault == true );
        //     if(prevDefaultAdd != null){
        //         prevDefaultAdd.isDefault = false;
        //         final response =  await _addressRepo.saveAddress(prevDefaultAdd);
        //         if(response.statusCode != 200){
        //           customSnackBar(title: response.name, message: response.message, error: true);
        //           return ;
        //         }
        //     }
        // }
        _addressList.add(newAdd);
        Get.back();
        _isLoading.value = false;
        _fetchData.value = !_fetchData.value;
        setDefaultAdd();
        updateAddIndex();
        if (onSuccess != null) {
          onSuccess();
        }
        update(['reload-data']);
      } else {
        onError(response.message);
        _isLoading.value = false;
      }
    } catch (e) {
      throw Exception(e);
    }
  }

  Future<void> removeWarehouse(
      {required BuildContext pageContext,
      required AddressModel address,
       Function? onSuccess,
      required Function onError}) async {
    try {
      final response = await _addressRepo.deleteWarehouse(address);
      if (response.statusCode == 200) {
        _addressList.removeWhere((add) => add.addressID == address.addressID);
        GoogleAnalayticsClass.updateGoogleAnalaytics(
            StringConstants.removeAddress,
            {"userID": _memberController.member!.userId});
            if (onSuccess != null) {
        onSuccess();
      }
      } else {
        onError(response.message);
      }
    } catch (e) {
      throw Exception(e);
    }
  }

  Future<void> getAddressType({required Function onError}) async {
    if (_addressTypes.isNotEmpty) {
      return;
    }

    try {
      final response = await _addressRepo.getAddressType();
      if (response.statusCode == 200) {
        _addressTypes = (response.data as List)
            .map((e) => LookUpModel.fromJson(Map<String, dynamic>.from(e)))
            .toList();
      } else {
        onError(response.message);
      }
    } catch (e) {
      throw Exception(e);
    }
  }

  void updateAddIndex() {
    final index = _addressList.indexWhere((add) => add.isDefault == true);
    if (index >= 0) {
      final defaultAdd =
          _addressList.firstWhere((add) => add.isDefault == true);
      _addressList.removeAt(index);
      _addressList.insert(0, defaultAdd);
    }
  }

  Future<void> changeDefaultAdd(
      {required AddressModel address,
      required Function onError,
      Function? onChanged}) async {
    try {
      await getWarehouseList(onError: onError);
      final prevDefaultAdd =
          _addressList.firstWhereOrNull((add) => add.isDefault == true);
      if (prevDefaultAdd != null) {
        prevDefaultAdd.isDefault = false;
        final response = await _addressRepo.saveAddress(prevDefaultAdd);
        if (response.statusCode != 200) {
          onError(response.message);
          return;
        }
      }
      address.isDefault = true;
      final newDefaultAdd = await _addressRepo.saveAddress(address);
      if (newDefaultAdd.statusCode != 200) {
        // customSnackBar(
        //     title: newDefaultAdd.name,
        //     message: newDefaultAdd.message,
        //     error: true);
        onError(newDefaultAdd.message);
        // overlaySnackBar(message: newDefaultAdd.message, error: true);
        return;
      }
      _fetchData.value = !_fetchData.value;
      _defaultAdd = address;
      update();
      Future.delayed(const Duration(milliseconds: 100), () => updateAddIndex());
      if (onChanged != null) {
        onChanged();
      }
      update(['reload-data']);
    } catch (e) {
      CustomLogger.error(e);
      throw Exception(e);
    }
  }

  Future<String?> getVendorPinCode() async {
    final response =
        await _addressRepo.getDefaultAdd(module: Routes.orderConfirmPage);
    if (response.statusCode == 200) {
      final vendorAdd =
          AddressModel.fromJson(Map<String, dynamic>.from(response.data));
      return vendorAdd.zipCode;
    }
    return null;
  }

  Future<void> fetchLocationDetails(
      {required String pincode, required Function onError}) async {
    try {
      final response = await serviceApi.getPinAddDetails(pincode: pincode);

      if (response.statusCode == 200) {
        final data = response.data;
        addAutoFill = AddAutoFillModel.fromJson(data);
        CustomLogger.debug(data);
        update(['update-add-info']);
        return;
      } else {
        if (response.statusCode == 503 || response.statusCode == 504) {
          sendAlertFn(
              service: ThirdPartyServices.POSTOFFICE,
              module: Routes.saveAddressPage);
          _disableStateAndCountry = false;
        }
        onError('Invalid pincode, no data found.');
      }
    } catch (e) {
      CustomLogger.error('Error fetching location data: $e');

      onError('An error occurred while fetching data.');
    }
    addAutoFill = AddAutoFillModel(city: "", state: "", country: "");
    update(['update-add-info']);
  }

  void resetController() {
    _addressList.value = [];
    _defaultAdd = null;
    _fetchData.value = false;
  }
}
