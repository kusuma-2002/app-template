class StockVerifyModel {
  StockVerifyModel({
    required this.stock,
    required this.priceID,
  });
  late final int stock;
  late final int priceID;
  
  StockVerifyModel.fromJson(Map<String, dynamic> json){
    stock = json['stock'];
    priceID = json['priceID'];
  }

  Map<String, dynamic> toJson() {
    final data = <String, dynamic>{};
    data['stock'] = stock;
    data['priceID'] = priceID;
    return data;
  }
}

class StockConfirmModel {
  StockConfirmModel({
    required this.isStockAvailable,
    required this.stockList,
  });
  late final bool isStockAvailable;
  late final List<StockVerifyModel> stockList;
}