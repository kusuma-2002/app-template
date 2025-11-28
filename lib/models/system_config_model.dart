// Company: AppifyRetail.
// Author: Kiran
// Version: 1.0
// Date: 2024-11-10

// Description:
// The ConfigModel class stores configuration settings including a value, status, and keys.
// It helps manage and retrieve configuration details like key ID, secret key, and key type.

// Modifications:




import '../constants/string_constants.dart';
import '../utils/custom_logger.dart';

class ConfigModel {
  ConfigModel({
    required this.settingValue,
    required this.settingStatus,
    required this.keyID,
    required this.secretKey,
    required this.keyType,
  });
  late final String settingValue;
  late final bool settingStatus;
  late final String keyID;
  late final String secretKey;
  late final String keyType;
  
  ConfigModel.fromJson(Map<String, dynamic> json){
    settingValue = json['settingValue'];
    settingStatus = json['settingStatus'];
    keyID = json['keyID'];
    secretKey = json['secretKey'];
    keyType = json['keyType'];
  }

}




class SystemConfigModel {
  SystemConfigModel({
    required this.shipRocket,
    required this.delhivery,
    required this.easebuzz,
    required this.phonepe,
    required this.razorpay,
    required this.bulkSms,
  });
  late final bool shipRocket;
  late final bool delhivery;
  late final bool easebuzz;
  late final bool phonepe;
  late final bool razorpay;
  late bool bulkSms;
  
  SystemConfigModel.fromJson(List<dynamic> json){

    final shipConfig = ConfigModel.fromJson(Map<String ,dynamic>.from(json.firstWhere((v)  => v['settingValue'] == "SHIPROCKET")));
    final delhiveryConfig = ConfigModel.fromJson(Map<String ,dynamic>.from(json.firstWhere((v)  => v['settingValue'] == "DELHIVERY" )));
    final easebuzzConfig = ConfigModel.fromJson(Map<String ,dynamic>.from(json.firstWhere((v)  => v['settingValue'] == "EASEBUZZ" )));
    final phonepeConfig = ConfigModel.fromJson(Map<String ,dynamic>.from(json.firstWhere((v)  => v['settingValue'] == "PHONEPE" )));
    final razorConfig = ConfigModel.fromJson(Map<String ,dynamic>.from(json.firstWhere((v)  => v['settingValue'] == "RAZORPAY" )));
    final bulkSmsConfig = ConfigModel.fromJson(Map<String ,dynamic>.from(json.firstWhere((v)  => v['settingValue'] == "BULKSMS" )));

    // shiprocket
    StringConstants.shipRocketEmail = shipConfig.keyID;
    StringConstants.shipRocketPwd = shipConfig.secretKey;

    // delhivery
    StringConstants.dheliveryToken = delhiveryConfig.keyID;

    //phonepe
    StringConstants.phonepeMID = phonepeConfig.keyID;
    StringConstants.phonepeENV = phonepeConfig.keyType;
    StringConstants.phonepeSaltKey = phonepeConfig.secretKey;

    //razorpay 
    StringConstants.razorPayKey = razorConfig.keyID;
    StringConstants.razorPaySecret = razorConfig.secretKey;

    shipRocket =  shipConfig.settingStatus;
    delhivery  = delhiveryConfig.settingStatus;
    easebuzz   =  easebuzzConfig.settingStatus;
    phonepe    =  phonepeConfig.settingStatus;
    razorpay   =  razorConfig.settingStatus;
    bulkSms    =  bulkSmsConfig.settingStatus;

     CustomLogger.debug(StringConstants.shipRocketEmail);
     CustomLogger.debug(StringConstants.shipRocketPwd);
     CustomLogger.debug(StringConstants.dheliveryToken);
     CustomLogger.debug(StringConstants.phonepeMID);  
     CustomLogger.debug(StringConstants.phonepeENV);
     CustomLogger.debug(StringConstants.phonepeSaltKey);
     CustomLogger.debug(StringConstants.razorPayKey);
     CustomLogger.debug(StringConstants.razorPaySecret);

  }

  Map<String, dynamic> toJson() {
    final data = <String, dynamic>{};
    data['shipRocket'] = shipRocket;
    data['delhivery'] = delhivery;
    data['easebuzz'] = easebuzz;
    data['phonepe'] = phonepe;
    data['razorpay'] = razorpay;
    data['bulkSms'] = bulkSms;
    return data;
  }


}
