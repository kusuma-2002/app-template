// Company: AppifyRetail.
// Author: Kiran
// Version: 1.0
// Date: 2024-11-10

// Description:
// This screen contains predefined strings used for app settings, events, and configurations.
// It helps manage features like payments, orders, ads, and platform-specific details.

// Modifications:

class StringConstants {
  static const adEnable = "adEnable";
  static const adDisable = "adDisable";

  static const bundleID = "com.appifyai.iAmBack";
  static const defaultAdd = "default-address";
  static const addList = "address-list";
  static const cartProductList = "cart-product-list";
  static const cartItemsMap = "cart-items-list";
  static String ipAddress = "0.0.0.0";
  static String appName = "";
  static const appifyToken = 'auth_token';
  static const APP_THEME = "APP_THEME";
  static const member = "member";
  static const noMember = "noMember";
  static const visited = "visited";
  static const vendor = "vendor";

  // PLATFORM TYPE
  static const androidPlatform = "PLATFORMTYPEANDROID";
  static const iosPlatform = "PLATFORMTYPEIOS";

  // BANNER TYPE
  static const bannerType = "BANNERTYPE";
  static const discountBannerCode = "DISCOUNT";
  static const newArrivalBannerCode = "NEWARRIVAL";

  // discount
  static const discountType = "DISCOUNTTYPE";
  static const amountDiscountType = "AMT";
  static const percentDiscountType = "PER";

  // Delivery channel
  static const deliveryChannel = "DELIVERYCHANNEL";
  static const shipRocketChannel = "SHIPROCKET";
  static const delhiveryChannel = "DELHIVERY";

  // payment type
  static const paymentType = "PAYMENTTYPE";
  static const codpaymentType = "COD";
  static const onlinePaymentType = "ONLINE";

  // ORDER STATUS
  static const orderStatus = "ORDERSTATUS";

  static const currentStausGRP = "Current";
  static const completedStatusGRP = "Completed";
  static const cancelledStausGRP = "Cancelled";
  static const declinedStausGRP = "Declined";
  static const returnedStausGRP = "Returned";
  static const otherStausGRP = "Others";

  // payment status
  // static const paymentFailed = "FAIL";

  // current
  static const orderPlacedCode = "OrderPlaced";
  static const orderConfirmCode = "Manifested";
  // static const awaitShipmentCode = "AWTSHP";
  // static const shippedCode = "SHIPPED";
  // static const awaitingPickUpCode = "AWTPCK";
  // static const inProcessCode = "INPROC";

  // completed
  // static const orderCompleteCode = "COMPLETE";
  // static const closedCode = "CLOSE";
  // static const dispatchCode = "DISPATCH";

  // //returned
  // static const orderReturnCode = "RETURNTYPE";
  // static const orderReturnInitated = "RETURNINITIATED";
  // static const orderReturnTransit = "RETURNINTRANSIT";
  // static const orderReturnDelivered = "RETURNDELIVERED";
  // static const orderReturnCancelled = "RETURNCANCELLED";
  // static const orderReturnCancelRequest = "RETURNCANCELLATIONREQUESTED";

  //cancelled
  // static const cancelType = "CANCELLATIONTYPE";
  // static const cancelRequestCode = "CANCELLATIONREQUESTED";
  // static const cancelRejectCode = "CANCELLATIONREJECTED";
  static const orderCancelledCode = "Cancelled";
  static const orderDeclineCode = "Declined";

  static const productType = "PRODUCTTYPE";
  static const productCategory = "PRODUCTCATEGORY";
  static const addressType = "ADDRESSTYPE";
  static const uom = "UOM";

  static const noContent = "NO CONTENT";

  static String dheliveryToken = "9c0afe4ffc2f6ffd70fa4d1ee3a652f7f033f81c";

  static String shipRocketEmail = "developer.google@appi-fy.ai";
  static String shipRocketPwd = "App1fyd3v3l0p#r";

  static const aboutUsUrl = "https://appi-fy.ai/";
  static const privacyUrl = "https://appi-fy.ai/privacy-policy/";
  static const termsAndCon = "https://appi-fy.ai/terms-conditions/";
  static const supportEmail = "support@appi-fy.ai";
  static const supportNumber = "7337593934";

  // appsflyer
  static const appsFlyerDEVkey = "yuuVQY4uubAvt7NvzHk638";

  // install & app reopen
  static const newInstallEvent = "NEW_INSTALL";
  static const appOpenEvent = "APP_OPEN";

  // registration & login
  static const mobileRegistration = "MOBILE_REGISTRATION";
  static const loginEvent = "LOGIN";
  static const forgotPassword = "FORGOT_PASSWORD";
  static const skipSelection = "SKIP_SELECT";
  static const logout = "LOGOUT";

  // products visit
  static const viewItem = "VIEW_ITEM";

  // adress
  static const addAddress = "ADD_ADDRESS";
  static const removeAddress = "REMOVE_ADDRESS";

  // cart
  static const addTocart = "ADD_TO_CART";
  static const buyNow = "BUY_NOW";
  static const viewCart = "VIEW_CART";
  static const removeFromCart = "REMOVE_FROM_CART";

  // checkout
  static const beginCheckOut = "BEGIN_CHECKOUT";

  // payments
  static const paymentCancelled = "PAYMENT_CANCELLED";
  static const codPayment = "COD_PAYMENT";
  static const onlinePayment = "ONLINE_PAYMENT";
  static const paymentFailed = "PAYMENT_FAILED";

  // orders
  static const orderPlaceEvent = "PURCHASE"; // 1ST PURCHASE
  static const subSequentPurchase = "SUBSEQUENT_PURCHASE"; // 2,3,4 , PURCHASE
  static const orderCancelEvent = "ORDER_CANCEL";

  // phonepe
  static String phonepeMID = "PGTESTPAYUAT93"; // "M22VQMQ0JTHTS";
  static String phonepeAPPID = "com.appifyai.iAmBack";
  static String phonepeENV = "SANDBOX"; //"PRODUCTION"; //;
  static String phonepeSaltKey =
      "875126e4-5a13-4dae-ad60-5b8c8b629035"; //"3da976b7-906e-47ed-a041-8b5c888ea113";
  static const phonepeSaltIndex = 1;
  static const phonepeCallbackUrl =
      "https://appifyapi.azurewebsites.net/api/Order/phonepecallback";
  static const phonePeApiEndPoint = "/pg/v1/pay";
  static const phonepeSuccess = "SUCCESS";
  static const phonepeFailure = "FAILURE";
  static const phonepeInterupted = "INTERRUPTED";

  static const pwdPattern =
      r'^(?=.*[A-Z])(?=.*[a-z])(?=.*\d)(?=.*[!@#$%^&])(?!.*\s)[A-Za-z\d!@#$%^&]{8,16}$';

  //razorpay
  static String razorPayKey = 'rzp_live_uSkTSnmcPZUeVA'; //"rzp_test_OVkzHWQC4WRAMj";
  static String razorPaySecret = 'nU2y93R7YEJv4QgWuKt3eptV'; //"f0RBriXVQMJ5dwxphwDGlskH"; // ;

  // banners
  // static const androidBannerAdUnitID = "ca-app-pub-3940256099942544/6300978111";
  // static const iOSBannerAdUnitID = "ca-app-pub-39402
  // 56099942544/2934735716";
  // static const androidNativeAdUnitID = "ca-app-pub-3940256099942544/2247696110";
  // static const iOSNativeAdUnitAdUnitID = "ca-app-pub-3940256099942544/3986624511";
  // static const androidAppOpenAdUnitID = "ca-app-pub-3940256099942544/9257395921";
  // static const iOSAppOpenAdUnitID = "ca-app-pub-3940256099942544/5575463023";

  static const androidBannerAdUnitID = "";
  static const iOSBannerAdUnitID = "";
  static const androidNativeAdUnitID = "";
  static const iOSNativeAdUnitAdUnitID = "";
  static const androidAppOpenAdUnitID = "";
  static const iOSAppOpenAdUnitID = "";
}
