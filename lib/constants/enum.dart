// Company: AppifyRetail.
// Author: Kiran
// Version: 1.0
// Date: 2024-11-18

// Description:
// This file defines various statuses like payment status, order status, and third-party services.
//It helps standardize and organize different categories used in the app.

// Modifications:

enum PaymentStatus { failed, success, expired }

enum ORDERSTATUS { waiting, confirmed, initated }

enum OrderTypes { Current, Completed, Cancelled, Declined, Returned, Others }

enum OnlinePaymentType { fetch, yes, no }

enum ThirdPartyServices { SHIPROCKET, DELHIVERY, RAZORPAY, POSTOFFICE }

enum InitPageNavigation { homePage, onboardPage, loginPage }

enum OrderSearchBy { productName, orderNumber }

enum OTPType { signIn, registration, forgotPwd, setNewPwd }

enum LoginType { password, otp }

enum OrderValidationResult {
  success,
  missingAddress,
  missingEmail,
  missingMobile,
  vendorUnavailable,
  error,
}

enum BannerTypes {newArrival, sale }

enum Templates {
  
  minimalist('MINIMALIST'),
  modern('MODERN'),
  professional('PROFESSIONAL'),
  luxe('LUXE'),
  gold('GOLD');
  
  final String name;
  const Templates(this.name);
  
  static Templates fromString(String name) {
    return Templates.values.firstWhere(
      (e) => e.name.toLowerCase() == name.toLowerCase(),
      orElse: () => Templates.minimalist, 
    );
  }
}


