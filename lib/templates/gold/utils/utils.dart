import 'package:get/get.dart';
import 'package:new_big_boss/templates/gold/pages/address/address_page.dart';
import 'package:new_big_boss/templates/gold/pages/auth/new_pages/login_page.dart';
import 'package:new_big_boss/templates/gold/pages/no_internet_page.dart';
import 'package:new_big_boss/templates/gold/pages/notifications/notifications_page.dart';
import 'package:new_big_boss/templates/gold/pages/orders/order_page.dart';
import 'package:new_big_boss/templates/gold/pages/profile/pages/edit_profile_page.dart';

import 'package:new_big_boss/utils/routes.dart';


List<GetPage> routesList = [
    GetPage(page: () => const NewLoginPage(loginpage: true,) , name: Routes.loginPage),
    GetPage(page: () => const NotificationPage() , name: Routes.notificationPage),
    GetPage(page: () => const OrdersPage(), name: Routes.ordersPage),
    GetPage(page: () => const ProfileEditScreen(), name: Routes.profilePage),
    GetPage(page: () => const AddressPage(), name: Routes.addressPage),
    GetPage(page: () => const NoInternetPage(), name: Routes.noInternetPage),
];