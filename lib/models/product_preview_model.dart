// Company: AppifyRetail.
// Author: Kiran
// Version: 1.0
// Date: 2024-11-10

// Description:
// The ProductPreviewModel class provides a summary of a product, including its ID, name, category, price, and an image.
// It is useful for showing product previews in a list or catalog.

// Modifications:

class ProductPreviewModel {
  ProductPreviewModel({
    required this.productID,
    // required this.vendorID,
    required this.productName,
    required this.category,
    required this.brand,
    required this.price,
    required this.imageName,
    required this.categoryName,
    required this.breadCrumb,
    required this.isNew,
    required this.stock,
    this.discountType = 0,
    this.discountValue = 0,
  });
  late final int productID;
  // late final int vendorID;
  late final String productName;
  late final int category;
  late final String brand;
  late final double price;
  late final String imageName;
  late int discountType;
  late double discountValue;
  late bool isNew;
  late String categoryName;
  late String breadCrumb;
  late final int stock;

  ProductPreviewModel.fromJson(Map<String, dynamic> json) {
    productID = json['productID'] ?? 0;
    // vendorID = json['vendorID'] ?? 0;
    productName = json['productName'] ?? "";
    category = json['category'] ?? 0;
    brand = json['brand'] ?? "";
    price = json['price'] ?? 0;
    imageName = json['imageName'] ?? "";
    isNew = json['isNew'] ?? false;
    discountType = json['discountType'] ?? 0;
    discountValue = json['discountValue'] ?? 0;
    categoryName = json['categoryName'] ?? "Others";
    breadCrumb = json['breadCrumb'] ?? "";
    stock = json['stock'] ?? 0;
  }

  Map<String, dynamic> toJson() {
    final data = <String, dynamic>{};
    data['productID'] = productID;
    // data['vendorID'] = vendorID;
    data['productName'] = productName;
    data['category'] = category;
    data['brand'] = brand;
    data['price'] = price;
    data['imageName'] = imageName;
    data['isNew'] = isNew;
    data['discountValue'] = discountValue;
    data['discountType'] = discountType;
    data['breadCrumb'] = breadCrumb;
    data['stock'] = stock;
    return data;
  }
}
