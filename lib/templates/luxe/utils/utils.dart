import 'package:get/get.dart';
import 'package:new_big_boss/utils/routes.dart';

import '../pages/address/address_page.dart';
import '../pages/auth/new_pages/login_page.dart';
import '../pages/no_internet_page.dart';
import '../pages/notifications/notifications_page.dart';
import '../pages/orders/order_page.dart';


List<GetPage> routesList = [
    GetPage(page: () => const NewLoginPage(loginpage: true,) , name: Routes.loginPage),
    GetPage(page: () => const NotificationPage() , name: Routes.notificationPage),
    GetPage(page: () => const OrdersPage(), name: Routes.ordersPage),
    GetPage(page: () => const AddressPage(), name: Routes.profilePage),
    GetPage(page: () => const AddressPage(), name: Routes.addressPage),
    GetPage(page: () => const NoInternetPage(), name: Routes.noInternetPage),
];