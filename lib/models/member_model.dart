// Company: AppifyRetail.
// Author: Kiran
// Version: 1.0
// Date: 2024-11-10

// Description:
// The MemberModel class holds information about a user, like their name, contact details, account status, and profile photo. 
//It can convert this data to and from JSON format for easy storage and retrieval.

// Modifications:


import '../constants/api_constants.dart';
import '../constants/num_constants.dart';

class MemberModel {
    int userId;
    String emailId;
    String mobileNo;
    String password;
    String firstName;
    String lastName;
    int memberType;
    String otp;
    bool isOtpSent;
    String otpSentDate;
    bool isResendOtp;
    bool isOtpVerified;
    bool isEmailVerified;
    bool isActive;
    String createdOn;
    String profilePhoto;
    String? token;
    int parentId;
    bool isRegisteredByMobile;

    MemberModel({
        required this.userId,
        required this.emailId,
        required this.mobileNo,
        required this.password,
        required this.firstName,
        required this.lastName,
        required this.memberType,
        required this.otp,
        required this.isOtpSent,
        required this.otpSentDate,
        required this.isResendOtp,
        required this.isOtpVerified,
        required this.isEmailVerified,
        required this.isActive,
        required this.createdOn,
        required this.profilePhoto,
        required this.token,
        required this.parentId,
        required this.isRegisteredByMobile,
    });

    factory MemberModel.fromJson( json) => MemberModel(
        userId: json["userID"],
        emailId: json["emailID"]  ?? "",
        mobileNo: json["mobileNo"]  ?? "",
        password: json["password"]  ?? "",
        firstName: json["firstName"]  ?? "",
        lastName: json["lastName"]  ?? "",
        memberType: json["memberType"],
        otp: json["otp"]  ?? "",
        isOtpSent: json["isOTPSent"] ?? false,
        otpSentDate: json["otpSentDate"] ?? "" ,
        isResendOtp: json["isResendOTP"] ?? false,
        isOtpVerified: json["isOTPVerified"] ?? false,
        isEmailVerified: json["isEmailVerified"] ?? false,
        isActive: json["isActive"] ?? true,
        createdOn: json["createdOn"]  ?? "",
        profilePhoto:( json["profilePhoto"] as String ).trim().isNotEmpty  ? (json["profilePhoto"] as String).contains(ApiConstants.azBaseUrl) ? json["profilePhoto"] :  "${ApiConstants.azBaseUrl}/${json['profilePhoto']}"  : json["profilePhoto"],
        token: json["token"] ?? "",
        parentId: json["parentID"],
        isRegisteredByMobile: json["isRegisteredByMobile"] ?? true,
    );

    Map<String, dynamic> toJson() => {
        "userID": userId,
        "emailID": emailId,
        "mobileNo": mobileNo,
        "password": password,
        "firstName": firstName,
        "lastName": lastName,
        "memberType": memberType,
        "otp": otp,
        "isOTPSent": isOtpSent,
        "otpSentDate": otpSentDate,
        "isResendOTP": isResendOtp,
        "isOTPVerified": isOtpVerified,
        "isEmailVerified": isEmailVerified,
        "isActive": isActive,
        "createdOn": createdOn,
        "profilePhoto": profilePhoto,
        "token": token,
        "platformType" :  NumConstants.platformLookupId,
        "parentID": parentId,
        "isRegisteredByMobile": isRegisteredByMobile
    };
}



// PLATFORMTYPEANDROID
// PLATFORMTYPEIOS