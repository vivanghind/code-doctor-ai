import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:http/http.dart' as http;
import 'package:newbillingapp/database/db_helper.dart';
import 'package:newbillingapp/views/new_dashboard.dart';
import '../config/app_config.dart';
import '../utils/device_info.dart';
import '../views/home_screen.dart';

class ApiService {
  static Future<Map<String, dynamic>?> login(String email, String password) async {
    String deviceId = await DeviceInfo.getDeviceId();
    try {
      final response = await http.post(
        Uri.parse(AppConfig.loginEndpoint),
        body: {'username': email, 'password': password,"device_id":deviceId},
      );
      print(AppConfig.loginEndpoint);
  print("login response ${response.body}");
      if (response.statusCode == 200) {
        return jsonDecode(response.body);
      } else {
        return null;
      }
    } catch (e) {
      return null;
    }
  }

  static Future<void> logout(String token,String user_id) async {
    try {
     var response= await http.post(
        Uri.parse(AppConfig.logoutEndpoint),
        headers: {'Authorization': 'Bearer $token'},
       body: {"user_id":user_id.toString()}
      );
     print("logout response ${response.body}");
    } catch (e) {
      print('Logout Error: $e');
    }
  }
  static Future<void> loadData(String token,String user_id) async {
    try {
      var response= await http.post(
          Uri.parse("${AppConfig.baseUrl}ap_s_all_user_order_so"),

          body: {"user_id":user_id.toString()}
      );
      print("url insert ${"${AppConfig.baseUrl}/ap_s_all_user_order_so"} $user_id");
      print("data insert response ${response.body}");
     /* var map=jsonDecode(response.body);
      print("data insert response ${response.body}");
      DBHelper.saveAllOrders(map['orders']);*/

    } catch (e) {
      print('Reset Error: $e');
    }
  }
  static Future<void> resetUserso(String token) async {
    String deviceId = await DeviceInfo.getDeviceId();
    try {
      await http.post(
        Uri.parse(AppConfig.resetUser),
        body: {'device_id': deviceId},
        headers: {'Authorization': 'Bearer $token'},
      );
    } catch (e) {
      print('resetUserso Error: $e');
    }
  }
  static Future<void> resetorderso(String token, String userId) async {
    String deviceId = await DeviceInfo.getDeviceId();

    try {
      var response = await http.post(
        Uri.parse(AppConfig.resetOrder),
        body: {'device_id': deviceId, "user_id": userId},
        headers: {'Authorization': 'Bearer $token'},
      );

      if (response.statusCode == 200) {
        var map = jsonDecode(response.body);

        if (map is Map<String, dynamic> && map.containsKey('orders')) {
          List<Map<String, String>> orders = List<Map<String, String>>.from(
            (map['orders'] as List).map(
                  (order) => {
                'orderNumber': order['orderNumber'].toString(),
                'order_data': jsonEncode(order), // Ensure JSON format
              },
            ),
          );

          await DBHelper.saveAllOrders(orders);
          debugPrint("✅ Orders reset successfully: ${orders.length} orders saved.");
          Get.offAll(NewDashBoard());
        } else {
          debugPrint("⚠️ No valid 'orders' found in response.");
        }
      } else {
        debugPrint("❌ API error: ${response.statusCode}, Response: ${response.body}");
      }
    } catch (e) {
      debugPrint('❌ resetorderso Error: $e');
    }
  }

  static Future<void> resetAllusermainProcessor(String token) async {
    String deviceId = await DeviceInfo.getDeviceId();
    try {
      await http.post(
        Uri.parse(AppConfig.resetAllOrderMainShow),
        body: {'device_id': deviceId},
        headers: {'Authorization': 'Bearer $token'},
      );
    } catch (e) {
      print('resetAllusermainProcessor Error: $e');
    }
  }
}
