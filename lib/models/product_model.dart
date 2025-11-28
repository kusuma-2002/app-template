// Company: AppifyRetail.
// Author: Kiran
// Version: 1.0
// Date: 2024-11-10

// Description:
// The ProductModel class represents product details, including name, description, category, availability, pricing, and images.
// It helps manage product information and associated prices or images in a structured way.

// Modifications:

class ProductModel {
  ProductModel(
      {required this.productID,
      required this.productName,
      required this.description,
      required this.category,
      required this.brand,
      required this.color,
      required this.uom,
      required this.currency,
      required this.isAvailable,
      required this.hsnCode,
      required this.isNew,
      required this.prices,
      required this.images,
      this.parameters});
  late final int productID;
  late final String productName;
  late final String description;
  late final int category;
  late final String brand;
  late final String color;
  late final int uom;
  late final String currency;
  late final bool isAvailable;
  late final String hsnCode;
  late final bool isNew;
  late List<ProductPrices> prices;
  late List<ProductImages> images;
  late List<ProductParameter>? parameters;

  ProductModel.fromJson(Map<String, dynamic> json) {
    productID = json['productID'];
    productName = json['productName'] ?? "";
    description = json['description'] ?? "";
    category = json['category'] ?? 0;
    brand = json['brand'] ?? "";
    color = json['color'] ?? "";
    uom = json['uom'] ?? 0;
    currency = json['currency'] ?? "";
    isAvailable = json['isAvailable'] ?? false;
    hsnCode = json['hsnCode'] ?? "";
    isNew = json['isNew'] ?? false;
    prices = List.from(json['prices'])
        .map((e) => ProductPrices.fromJson(e))
        .toList();
    images = List.from(json['images'])
        .map((e) => ProductImages.fromJson(e))
        .toList();
    parameters = json['parameters'] != null
        ? List.from(json['parameters'])
            .map((e) => ProductParameter.fromJson(e))
            .toList()
        : null;
  }

  Map<String, dynamic> toJson() {
    final data = <String, dynamic>{};
    data['productID'] = productID;
    data['productName'] = productName;
    data['description'] = description;
    data['category'] = category;
    data['brand'] = brand;
    data['color'] = color;
    data['uom'] = uom;
    data['currency'] = currency;
    data['isAvailable'] = isAvailable;
    data['hsnCode'] = hsnCode;
    data['isNew'] = isNew;
    data['prices'] = prices.map((e) => e.toJson()).toList();
    data['images'] = images.map((e) => e.toJson()).toList();
    data['parameters'] = parameters?.map((e) => e.toJson()).toList();
    return data;
  }
}

class ProductPrices {
  ProductPrices({
    required this.priceID,
    required this.price,
    required this.discount,
    required this.discountType,
    required this.size,
    required this.stock,
    required this.weight,
  });
  late final int priceID;
  late final double price;
  late final double discount;
  late final int discountType;
  late final String size;
  late final int stock;
  late final double weight;

  ProductPrices.fromJson(Map<String, dynamic> json) {
    priceID = json['priceID'];
    price = double.parse(json['price'].toString());
    discount = double.parse(json['discount'].toString());
    discountType = json['discountType'];
    size = json['size'] ?? "";
    stock = json['stock'] ?? 0;
    weight = double.parse((json['weight'] ?? 0).toString());
  }

  Map<String, dynamic> toJson() {
    final data = <String, dynamic>{};
    data['priceID'] = priceID;
    data['price'] = price;
    data['discount'] = discount;
    data['discountType'] = discountType;
    data['size'] = size;
    data['stock'] = stock;
    data['weight'] = weight;
    return data;
  }
}

class ProductImages {
  ProductImages({
    required this.imageID,
    required this.imageName,
  });
  late final int imageID;
  late final String imageName;

  ProductImages.fromJson(Map<String, dynamic> json) {
    imageID = json['imageID'];
    imageName = json['imageName'];
  }

  Map<String, dynamic> toJson() {
    final data = <String, dynamic>{};
    data['imageID'] = imageID;
    data['imageName'] = imageName;
    return data;
  }
}

class ProductParameter {
  final String? parameterName;
  final String? parameterValue;

  ProductParameter({
    this.parameterName,
    this.parameterValue,
  });

  factory ProductParameter.fromJson(Map<String, dynamic> json) =>
      ProductParameter(
        parameterName: json["parameterName"] ?? "",
        parameterValue: json["parameterValue"] ?? "",
      );

  Map<String, dynamic> toJson() => {
        "parameterName": parameterName,
        "parameterValue": parameterValue,
      };
}