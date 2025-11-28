// Company: AppifyRetail.
// Author: Kiran
// Version: 1.0
// Date: 2024-11-10

// Description:
// The LookUpModel class holds detailed information about a lookup entry, 
// including its ID, code, description, category, status, and metadata about creation and modification. 
// It helps manage and track lookup data in the app.

// Modifications:




class LookUpModel {
  LookUpModel({
    required this.lookupID,
    required this.lookupCode,
    required this.lookupDescription,
    required this.lookupCategory,
    required this.status,
    required this.mappingCode,
    required this.createdBy,
    required this.createdOn,
    required this.modifiedBy,
    required this.modifiedOn,
  });
  late final int lookupID;
  late final String lookupCode;
  late final String lookupDescription;
  late final String lookupCategory;
  late final bool status;
  late final String mappingCode;
  late final String createdBy;
  late final String createdOn;
  late final String modifiedBy;
  late final String modifiedOn;
  
  LookUpModel.fromJson( json){
    lookupID = json['lookupID']; 
    lookupCode = json['lookupCode'] ?? ""; 
    lookupDescription = json['lookupDescription'] ?? ""; 
    lookupCategory = json['lookupCategory']  ?? "";
    status = json['status'] ?? true;
    mappingCode = json['mappingCode']  ?? "";
    createdBy = json['createdBy']  ?? "";
    createdOn = json['createdOn']  ?? "";
    modifiedBy = json['modifiedBy']  ?? "";
    modifiedOn = json['modifiedOn']  ?? "";
  }

  Map<String, dynamic> toJson() {
    final data = <String, dynamic>{};
    data['lookupID'] = lookupID;
    data['lookupCode'] = lookupCode;
    data['lookupDescription'] = lookupDescription;
    data['lookupCategory'] = lookupCategory;
    data['status'] = status;
    data['mappingCode'] = mappingCode;
    data['createdBy'] = createdBy;
    data['createdOn'] = createdOn;
    data['modifiedBy'] = modifiedBy;
    data['modifiedOn'] = modifiedOn;
    return data;
  }
}