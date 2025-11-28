class SelectedCartItemsModel {
  SelectedCartItemsModel({
    required this.priceId,
    required this.productId,
    required this.stock,
  });
  late final int priceId;
  late final int productId;
  late int stock;
  
  SelectedCartItemsModel.fromJson(Map<String, dynamic> json){
    priceId = json['priceId'];
    productId = json['productId'];
    stock = json['stock'];
  }

  Map<String, dynamic> toJson() {
    final data = <String, dynamic>{};
    data['priceId'] = priceId;
    data['productId'] = productId;
    data['stock'] = stock;
    return data;
  }
}