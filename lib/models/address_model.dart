// Company: AppifyRetail.
// Author: Kiran
// Version: 1.0
// Date: 2024-11-10

// Description:
// The AddressModel class stores information about an address and can convert it to and from JSON.
// It stores city, state, and country details for autofill and also handles JSON conversion.

// Modifications:




class AddressModel {
  int addressID;
  int linkID;
  int addressType;
  String address1;
  String address2;
  String landmark;
  String zipCode;
  String alternateNo;
  String state;
  String country;
  double latitude;
  double longitude;
  bool isDefault;
  bool isActive;
  String createdOn;
  String modifiedOn;
  String locationID;
  String houseNo;
  String city;

  AddressModel({
    required this.addressID,
    required this.linkID,
    required this.addressType,
    required this.address1,
    required this.address2,
    required this.landmark,
    required this.zipCode,
    required this.alternateNo,
    required this.state,
    required this.country,
    required this.latitude,
    required this.longitude,
    required this.isDefault,
    required this.isActive,
    required this.createdOn,
    required this.modifiedOn,
    required this.locationID,
    required this.houseNo,
    required this.city,
  });
  
 factory AddressModel.fromJson( json) => AddressModel(
    addressID : json['addressID'],
    linkID : json['linkID'],
    addressType : json['addressType'],
    address1 : json['address1'] ?? "",
    address2 : json['address2'] ?? "",
    landmark : json['landmark'] ?? "",
    zipCode : json['zipCode'] ?? "",
    alternateNo : json['alternateNo'] ?? "",
    state : json['state'] ?? "",
    country : json['country'] ?? "",
    latitude : json['latitude'] ?? 0.0,
    longitude : json['longitude'] ?? 0.0,
    isDefault : json['isDefault'] ?? false,
    isActive : json['isActive'] ?? true ,
    createdOn : json['createdOn'] ?? "" ,
    modifiedOn : json['modifiedOn'] ?? "",
    locationID : json['locationID'] ?? "",
    houseNo : json['houseNo'] ?? "",
    city : json['city'] ?? "",
 );

  Map<String, dynamic> toJson() {
    final data = <String, dynamic>{};
    data['addressID'] = addressID;
    data['linkID'] = linkID;
    data['addressType'] = addressType;
    data['address1'] = address1;
    data['address2'] = address2;
    data['landmark'] = landmark;
    data['zipCode'] = zipCode;
    data['alternateNo'] = alternateNo;
    data['state'] = state;
    data['country'] = country;
    data['latitude'] = latitude;
    data['longitude'] = longitude;
    data['isDefault'] = isDefault;
    data['isActive'] = isActive;
    data['createdOn'] = createdOn;
    data['modifiedOn'] = modifiedOn;
    data['locationID'] = locationID;
    data['houseNo'] = houseNo;
    data['city'] = city;
    return data;
  }
}


class AddAutoFillModel {
  String city;
  String state;
  String country;

  AddAutoFillModel({ required this.city, required this.state, required this.country});

  factory AddAutoFillModel.fromJson(Map<String, dynamic> json) => AddAutoFillModel(
      city :json['city'],
      state :json['state'],
      country :json['country']
  );

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = {};
    data['city'] = city;
    data['state'] = state;
    data['country'] = country;
    return data;
  }
}
