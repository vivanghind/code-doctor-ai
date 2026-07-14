import 'package:get/get.dart';
import 'dart:convert';

import '../database/db_helper.dart';

class OrderListController extends GetxController {
  var orders = <Map<String, dynamic>>[].obs;

  @override
  void onInit() {
   // fetchOrders();
    super.onInit();
  }

  Future<void> fetchOrders() async {
    List<Map<String, dynamic>> fetchedOrders = await DBHelper.getAllOrders();

    // Decode `order_data` JSON and map it with required fields
    List<Map<String, dynamic>> parsedOrders = fetchedOrders.map((order) {
      var orderData = jsonDecode(order['order_data']);
      return {
        'order_id': int.tryParse(order['order_id']) ?? 0, // Convert to integer for proper sorting
        'order_date': orderData['orderDate'],
        'customer_name': orderData['customer_name'],
        'order_confirmed': orderData['order_confirmed'],
        'products': orderData['products'] as List<dynamic>,
      };
    }).toList();

    // Sort orders by `order_id` (highest first)
    parsedOrders.sort((a, b) => b['order_id'].compareTo(a['order_id']));

    orders.value = parsedOrders; // Update observable list
  }


}
