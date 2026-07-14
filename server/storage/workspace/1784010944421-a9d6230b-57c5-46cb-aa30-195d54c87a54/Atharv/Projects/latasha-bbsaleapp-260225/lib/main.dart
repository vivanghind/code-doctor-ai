import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:newbillingapp/views/home_screen.dart';
import 'package:newbillingapp/views/login_screen.dart';
import 'package:newbillingapp/views/new_dashboard.dart';
import 'controllers/auth_controller.dart';
import 'routes.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(MyApp());
}

class MyApp extends StatelessWidget {
  final AuthController authController = Get.put(AuthController());

  @override
  Widget build(BuildContext context) {
    return GetMaterialApp(
      debugShowCheckedModeBanner: false,
      initialRoute: '/',
      getPages: AppRoutes.pages,
      home: Obx(() {
        return authController.currentUser.value != null ? NewDashBoard() : LoginScreen();
      }),
    );
  }
}
