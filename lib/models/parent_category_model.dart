class ParentCategoryModel {
  int userID;
  int parentCatID;
  String categoryName;
  bool isDefault;
  bool isActive;

  ParentCategoryModel({
    required this.userID,
    required this.parentCatID,
    required this.categoryName,
    required this.isDefault,
    required this.isActive,
  });

  factory ParentCategoryModel.fromJson(Map<String, dynamic> json) =>
      ParentCategoryModel(
          userID: json['userID'],
          parentCatID: json['parentCatID'],
          categoryName: json['categoryName'],
          isDefault: json['isDefault'],
          isActive: json['isActive']);
}
