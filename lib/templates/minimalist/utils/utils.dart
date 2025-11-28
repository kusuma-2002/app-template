import 'package:get/get.dart';

import '../../../utils/routes.dart';
import '../pages/address/address_page.dart';
import '../pages/login/pages/new_login_page.dart';
import '../pages/no_internet_page.dart';
import '../pages/notifications/notification_page.dart';
import '../pages/orders/new_orders_page.dart';
import '../pages/profile/profile_page.dart';
// import 'package:new_big_boss/templates/base/pages/address/address_page.dart';
// import 'package:new_big_boss/templates/base/pages/login/pages/new_login_page.dart';
// import 'package:new_big_boss/templates/base/pages/no_internet_page.dart';
// import 'package:new_big_boss/templates/base/pages/notifications/notification_page.dart';
// import 'package:new_big_boss/templates/base/pages/orders/new_orders_page.dart';
// import 'package:new_big_boss/templates/base/pages/profile/profile_page.dart';
// import 'package:new_big_boss/utils/routes.dart';

List<GetPage> routesList = [
  GetPage(page: () => const NewLoginPage(), name: Routes.loginPage),
  GetPage(page: () => const NotificationPage(), name: Routes.notificationPage),
  GetPage(page: () => const OrdersScreen(), name: Routes.ordersPage),
  GetPage(page: () => const ProfilePage(), name: Routes.profilePage),
  GetPage(page: () => const AddressPage(), name: Routes.addressPage),
  GetPage(page: () => const NoInternetPage(), name: Routes.noInternetPage),
];
