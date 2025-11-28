import 'dart:convert';

class FeaturedCategoriesModel {
  final int? vendorId;
  final int? parentId;
  final int? categoryId;
  final String? categoryBreadCrumb;
  final int? seqNo;

  FeaturedCategoriesModel({
    this.vendorId,
    this.parentId,
    this.categoryId,
    this.categoryBreadCrumb,
    this.seqNo,
  });

  factory FeaturedCategoriesModel.fromRawJson(String str) =>
      FeaturedCategoriesModel.fromJson(json.decode(str));

  String toRawJson() => json.encode(toJson());

  factory FeaturedCategoriesModel.fromJson(Map<String, dynamic> json) =>
      FeaturedCategoriesModel(
        vendorId: json["vendorID"],
        parentId: json["parentID"],
        categoryId: json["categoryID"],
        categoryBreadCrumb: json["categoryBreadCrumb"] ?? "",
        seqNo: json["seqNo"],
      );

  Map<String, dynamic> toJson() => {
        "vendorID": vendorId,
        "parentID": parentId,
        "categoryID": categoryId,
        "categoryBreadCrumb": categoryBreadCrumb,
        "seqNo": seqNo,
      };
}
