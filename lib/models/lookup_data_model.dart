// Company: AppifyRetail.
// Author: Kiran
// Version: 1.0
// Date: 2024-11-10

// Description:
// The LookupDataModel class holds information about a lookup entry, including its ID, code, and category.
// It is used to represent specific data that can be looked up in an application.

// Modifications:



class LookupDataModel {
  LookupDataModel({
    required this.lookupID,
    required this.lookupCode,
    required this.lookupCategory,
  });
  late final int lookupID;
  late final String lookupCode;
  late final String lookupCategory;
  
  LookupDataModel.fromJson(Map<String, dynamic> json){
    lookupID = json['lookupID'];
    lookupCode = json['lookupCode'] ?? "";
    lookupCategory = json['lookupCategory'] ?? "";
  }
}