import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:newbillingapp/controllers/product_controller.dart';

import '../config/app_config.dart';
import '../database/db_helper.dart';
import '../services/api_services.dart';
import '../views/login_screen.dart';
import 'package:http/http.dart' as http;



class DashboardController extends GetxController {
  int totalOrder = 0;
  int draftOrder = 0;
  int pendingOrder = 0;
  int cancelOrder = 0;

  int confirmOrder = 0;
  List<Customer> customerSuggestions =[];
  String selectedCustomer = "All";
  String selectedCustomerId = "0";
  TextEditingController namecontroller=TextEditingController();
  var myOrdersData;
  var pendingData;
  var cancelData;
  DateTimeRange? selectedDateRange = DateTimeRange(
    start: DateTime.now(),
    end: DateTime.now(),
  );


  @override
  void onInit() {

    super.onInit();

  }
  Future<void> fetchCustomerSuggestions(String query) async {
    customerSuggestions.clear();
    print("my query $query");
    /*if (query.isEmpty) {
      customerSuggestions.clear();
      return;
    }*/
    var userData = await DBHelper.getUser();


    final response = await http.post(
      Uri.parse('${AppConfig.baseUrl}/ap_all_user_so'),
      body: {"data": query,},
    );

    if (response.statusCode == 200) {
      var data = json.decode(response.body)['users'];
      print("my response ${data}");
      List<Customer> customers = [];

      for (var customerData in data) {
        customers.add(Customer(
          name: "${customerData['first_name']} ${customerData['last_name']}",
          mobileNumber: customerData['contact_no']??"",
          businessName: "",
          id: customerData['id'].toString()??"",
        ));
      }

      customerSuggestions.assignAll(customers);
      update();
      dashBoardData();
      pendingOrders();
      cancelOrders();
    } else {
      Get.snackbar('Error', 'Failed to load suggestions');
    }

  }
  Future<void> dashBoardData() async {
    var userData = await DBHelper.getUser();



    final response = await http.post(
      Uri.parse('${AppConfig.baseUrl}/ap_user_get_dashboard_data_so'),
      body: {"user_id":userData!['id'].toString(),"selected_user_id":"$selectedCustomerId","start_date":"${selectedDateRange!.start}","end_date":"${selectedDateRange!.end}"}

    );
    print(userData!['id'].toString());
    print("dashboard data ${response.body}");
    var map =jsonDecode(response.body);

    myOrdersData=map;
    draftOrder=myOrdersData['draft_orders'].length;
    confirmOrder=myOrdersData['confirm_orders'].length;
    update();
  }
  Future<void> pendingOrders() async {
    var userData = await DBHelper.getUser();


    final response = await http.post(
        Uri.parse('${AppConfig.baseUrl}/ap_pending_order_line_so'),
        body: {"user_id":userData!['id'].toString(),"selected_user_id":"$selectedCustomerId","start_date":"${selectedDateRange!.start}","end_date":"${selectedDateRange!.end}"}

    );
    print("pending data ${response.body}");
    var map =jsonDecode(response.body);

    pendingData=map;
    pendingOrder=pendingData['pending_orders'].length;

    update();
  }
  Future<void> cancelOrders() async {
    var userData = await DBHelper.getUser();


    final response = await http.post(
        Uri.parse('${AppConfig.baseUrl}/ap_cancel_order_line_so'),
        body: {"user_id":userData!['id'].toString(),"selected_user_id":"$selectedCustomerId","start_date":"${selectedDateRange!.start}","end_date":"${selectedDateRange!.end}"}

    );
    print("cancel data ${response.body}");
    var map =jsonDecode(response.body);

    cancelData=map;
    cancelOrder=cancelData['cancel_orders'].length;
    //confirmOrder=myOrdersData['confirm_orders'].length;
    update();
  }




}