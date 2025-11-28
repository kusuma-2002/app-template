// Company: AppifyRetail.
// Author: Kiran
// Version: 1.0
// Date: 2024-11-10

// Description:
// The DashBoardModel class holds key statistics like orders, revenue, and ad performance, along with a list of products. 
// It stores information about each product, including its name and total orders.

// Modifications:




class DashBoardModel {
  DashBoardModel({
    required this.deliveredOrders,
    required this.totalRevenue,
    required this.pendingOrders,
    required this.totalProducts,
    required this.adTotalInstalls,
    required this.adTotalSpends,
    required this.adTotalConversions,
    required this.adROAS,
    required this.products,
  });
  late final int deliveredOrders;
  late final int totalRevenue;
  late final int pendingOrders;
  late final int totalProducts;
  late final int adTotalInstalls;
  late final int adTotalSpends;
  late final int adTotalConversions;
  late final int adROAS;
  late final List<DashBoardProducts> products;
  
  DashBoardModel.fromJson(Map<String, dynamic> json){
    deliveredOrders = json['deliveredOrders'];
    totalRevenue = json['totalRevenue'];
    pendingOrders = json['pendingOrders'];
    totalProducts = json['totalProducts'];
    adTotalInstalls = json['adTotalInstalls'];
    adTotalSpends = json['adTotalSpends'];
    adTotalConversions = json['adTotalConversions'];
    adROAS = json['adROAS'];
    products = List.from(json['products']).map((e)=>DashBoardProducts.fromJson(e)).toList();
  }


}

class DashBoardProducts {
  DashBoardProducts({
    required this.productName,
    required this.totalOrders,
  });
  late final String productName;
  late final int totalOrders;
  
  DashBoardProducts.fromJson(Map<String, dynamic> json){
    productName = json['productName'];
    totalOrders = json['totalOrders'];
  }


}