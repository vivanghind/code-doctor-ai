import 'package:get/get.dart';
import 'package:newbillingapp/views/new_dashboard.dart';
import 'views/home_screen.dart';
import 'views/login_screen.dart';

class AppRoutes {
  static final pages = [
    GetPage(name: '/login', page: () => LoginScreen()),
    GetPage(name: '/home', page: () => NewDashBoard()),
  ];
}
