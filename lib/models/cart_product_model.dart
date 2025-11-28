class CartProductModel {
  CartProductModel({
    required this.priceID,
    required this.productName,
    required this.color,
    required this.imageName,
    required this.price,
    required this.discount,
    required this.discountType,
    required this.stock,
    required this.size,
    required this.weight,
    required this.brand,
  });
  late int priceID;
  late String productName;
  late String color;
  late String imageName;
  late double price;
  late double discount;
  late int discountType;
  late int stock;
  late String size;
  late double weight;
  late String brand;
  
  CartProductModel.fromJson(Map<String, dynamic> json){
    priceID = json['priceID'] ?? 0;
    productName = json["productName"] ?? "";
    color = json["color"] ?? "";
    imageName = json["imageName"] ?? "";
    price = json['price'] ?? 0;
    discount = json['discount'] ?? 0;
    discountType = json['discountType'] ?? 0;
    stock = json['stock'] ?? 0;
    size = json['size'] ?? "";
    weight = json["weight"] ?? 0;
    brand = json["brand"] ?? "";
  }

  Map<String, dynamic> toJson() {
    final data = <String, dynamic>{};
    data['priceID'] = priceID;
    data['productName'] = productName;
    data['color'] = color;
    data['imageName'] = imageName;
    data['price'] = price;
    data['discount'] = discount;
    data['discountType'] = discountType;
    data['stock'] = stock;
    data['size'] = size;
    data['weight'] = weight;
    data["brand"] = brand;
    return data;
  }
}