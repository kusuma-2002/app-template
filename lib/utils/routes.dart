// Company: AppifyRetail.
// Author: Kiran
// Version: 1.0
// Date: 2024-11-10

// Description:
// The `Routes` class manages all the navigation routes for the app, defining the paths to different pages like orders, profile, and cart.
// It also includes helper methods for generating dynamic routes with parameters.

// Modifications:

//named Routes
class Routes {
  static String navString = "";
  static const splashPage = "/";
  static String ordersPage = "/orders";
  static const noInternetPage = "/NoInternetPage";

  // for modules

  // address
  static String addressPage = "/address";
  static const saveAddressPage = "/SaveAddressPage";

  // auth
  static const loginPage = "/NewLoginPage";
  static const signupPage = "/NewLoginPage";
  static const forgotPasswordPage = "/ForgotPasswordPage";
  static const passwordPage = "/PasswordPage";
  static const otpPage = "/OtpPage";

  // notifications
  static const notificationPage = "/NotificationPage";

  // product
  static const productDetailsPage = "/ProductDetailsPage";

  // profile
  static String profilePage = "/Profile";
  static String editProfilePage = "/EditProfilePage";

  //cart
  static String cartPage = "/CartPage";
  static String orderConfirmPage = "/orderConfirmation";
  static String successPage = "/SuccessPage";

  static const splashScreen = "/SplashPage";
  static const homePage = "/HomePage";

  // orders
  static const orderDetailsPage = "/OrderDetailsPage";
  static const orderCancelPage = "/OrderCancelPage";

  // static String getOrdersRoute() => ordersPage;
  // static String getProfileRoute() => profilePage;
  // static String getAddressRoute() => addressPage;

}