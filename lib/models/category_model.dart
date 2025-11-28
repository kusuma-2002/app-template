class CategoryModel {
  int categoryID;
  String category;
  // int parentID;
  String fullCategory;

  CategoryModel({
    required this.categoryID,
    required this.category,
    // required this.parentID,
    required this.fullCategory,
  });

  factory CategoryModel.fromJson(Map<String, dynamic> json) => CategoryModel(
      categoryID: json['categoryID'],
      category: json['category'] ?? "",
      // parentID:  json['parentID'],
      fullCategory: json['fullCategory'] ?? ""
    );
}
