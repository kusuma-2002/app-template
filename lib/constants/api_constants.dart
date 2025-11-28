// Company: AppifyRetail.
// Author: Kiran
// Version: 1.0
// Date: 2024-11-18

// Description:
// It helps organize and manage all the endpoints used to connect with different services.

// Modifications:

class ApiConstants {
  static const appifyUrl = "https://appifyapi.azurewebsites.net/";
  // static const appifyUrl = "https://retail.appi-fy.ai/";

  static const dheliveryUrl = "https://track.delhivery.com/";
  static const authToken = "api/AppifyToken/generatetoken";

  // Member
  static const member = "api/Member";
  static const deActivateMember = "api/Member/DeActivateMember";
  static const resetPassword = "api/Member/ResetPassword";
  static const checkMember = "api/Member/CheckCustomer";
  static const memberLogin = "api/Member/SignIn";
  static const registerMember = "api/Member/Register";
  static const ordersCount = "api/Member/OrdersCount";
  static const onlinePaymentAlowed = "api/Member/OnlinePaymentAllowed";
  static const generateOTP = "api/Member/generateotp";
  static const getSMSSettings = "api/Member/getsmssetting";
  static const isDeliveryEnabled = "api/Member/IsDeliveryEnabled";

  //alert
  static const sendAlert = "api/Order/sendalert";

  // banners
  static const bannersList = "api/Member/banner/listbyvendor";

  // notification
  static const notificationList = "api/Notification/notificationlistbyuser";
  static const notificationCount = "api/Notification/UnReadCount";
  static const notifcationRead = "api/Notification/IsRead";

  // address
  static const saveAddress = "api/Address/save";
  static const removeAddress = "api/Address/remove";
  static const addressList = "api/Address/list";
  static const vendorDefaultAdd = "api/Address/getdefaultaddress";

  // lookup
  static const lookUpList = "api/Lookup/list";
  static const lookUpMember = "api/Lookup/listbymember";
  static const systemConfig = "api/Lookup/systemconfigurationtlist";
  static const lookUpStartup = "api/Lookup/listallforstartup";

  // product
  static const productPreview = "api/Customer/productlist";
  static const productList = "api/Product/list";
  static const getProduct = "api/Product/getitemnew";
  static const getImageList = "api/Product/image/list";
  static const getPriceList = "api/Product/price/list";
  static const getCartStockList = "api/Product/stock/getbyprice";
  static const getProInfoByPriceId = "api/Customer/productlistbypriceid";
  static const getPaginatedSearchProduct = "api/Customer/productlistpageview";
  static const getproductlistbyfeaturedcat =
      "api/Customer/productlistbyfeaturedcat";
  static const productlistbyfeaturedcatpageview =
      "api/Customer/productlistbyfeaturedcatpageview";
  static const bannerProductList = "api/Customer/productlistisnewarrival";

  //Categories
  static const getFeaturedCategories = "api/Product/featuredcategories/get";
  static const getCategoriesById = "api/Product/getcategoriesbyid";
  static const getParentCategory = "api/Product/getvendorcategories";

  //theme
  static const getSelectedTheme = "api/Member/theme/get";

  //order
  static const saveOrder = "api/Order/save";
  static const getInvoice = "api/Order/printinvoice";
  static const orderUpdateStatus = "api/Order/updatestatus";
  static const orderSummary = "api/Order/summarylist";
  static const getListAll = "api/Order/listall";
  static const apiOrderListpageview = "api/Order/listpageview";

  // order tracking
  static const orderList = "api/Order/list";
  static const getOrderInfo = "api/Order/getitem";
  static const getTrackingIDs = "api/Order/gettrackingdetails";
  static const getOrderPickUpInfo = "api/Order/getorderpickup";

  // blob storage
  static const azBlobContainer = "appifystoragecontainer";
  static const azBaseUrl =
      "https://appifystorage.blob.core.windows.net/appifystoragecontainer";
  static const defaultBanners = "Banners/Default";

// dhelivery
  static const pincodeService = "c/api/pin-codes/json/?";
  static const getShipmentCost = "api/kinko/v1/invoice/charges/.json?";
  static const delhiveryOrderTracking = "api/v1/packages/json/?";
  static const cancelDelhiveryOrder = "api/p/edit";

// shiprocket
  static const generateToken = "auth/login";
  static const shipRocketServiceability = "courier/serviceability";
  static const shipRocketTracking = "courier/track/awb";
  static const cancelShipRocketOrder =
      "orders/cancel"; // "orders/cancel/shipment/awbs"; -- > shipment cancellation
  static const returnShipRocketOrder = "shipments/create/return-shipment";
  static const getPostCodeDetails = "open/postcode/details";
}
