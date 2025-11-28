

import 'product_preview_model.dart';

class ProductResponseModel {
  final List<ProductPreviewModel> products;
  late final int totalCount;

  ProductResponseModel({
    required this.products,
    required this.totalCount,
  });

  factory ProductResponseModel.fromJson(Map<String, dynamic> json) {
    return ProductResponseModel(
      products: (json['products'] as List<dynamic>)
          .map((item) => ProductPreviewModel.fromJson(item))
          .toList(),
      totalCount: json['totalCount'],
    );
  }

  Map<String, dynamic> toJson() => {
        'products': products.map((item) => item.toJson()).toList(),
        'totalCount': totalCount,
      };
}

  