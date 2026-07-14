import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:newbillingapp/views/product_page.dart';
import '../config/app_config.dart';
import '../controllers/product_controller.dart';
import '../database/db_helper.dart';
import '../services/api_services.dart';
import 'existing_order_list.dart';
import 'login_screen.dart';
import 'new_dashboard.dart';
import 'package:http/http.dart' as http;

class HomeScreen extends StatefulWidget {
  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  var totalOrder=0;
  var pendingOrder=0;
  var confirmOrder=0;
  var orders = <Map<String, dynamic>>[];
  var pendingOrders=[];
  var confirmOrders=[];
  var checkPermission=0;
  void _logout() async {
    var userData = await DBHelper.getUser();
    await ApiService.logout(userData!['token'],userData!['id'].toString());
    await DBHelper.clearDatabase(); // Clears all SQLite data
    Get.offAll(() => LoginScreen()); // Navigate to login page
  }
  checkPermissionAllOrders() async {
    var userData = await DBHelper.getUser();
    //print("my query $query");




    final response = await http.post(
      Uri.parse('${AppConfig.baseUrl}/ap_has_permission_dashboard_show'),
      body: {"user_id": "${userData!['id']}",},
    );
    var map=jsonDecode(response.body);
    print("check permission punch ${response.body}");
    setState(() {
      checkPermission=map['mobile_financial_dashboard'];
    });




  }
  Future<void> fetchOrders() async {
    List<Map<String, dynamic>> fetchedOrders = await DBHelper.getAllOrders();

    // Decode order_data JSON for each order
    orders = fetchedOrders.map((order) {
      var orderData = jsonDecode(order['order_data']);
      return {
        'order_id': order['order_id'],
        'order_date': orderData['orderDate'],
        'customer_name': orderData['customer_name'],
        'order_confirmed':orderData['order_confirmed'],
        'products': orderData['products'] as List<dynamic>,
      };
    }).toList();
    print(orders);
    for(var i=0;i<orders.length;i++){
      if(orders[i]['order_confirmed']=="1"){
        confirmOrders.add(orders[i]);
      }
      if(orders[i]['order_confirmed']=="0"){
        pendingOrders.add(orders[i]);
      }
    }
    setState(() {
      confirmOrder=confirmOrders.length;
      pendingOrder=pendingOrders.length;
    });
  }
  void showLogoutConfirmation() {
    Get.defaultDialog(
      title: "Logout",
      middleText: "Are you sure you want to logout?",
      textConfirm: "Yes",
      textCancel: "No",
      confirmTextColor: Colors.white,
      onConfirm: () {
        Get.back(); // Close the dialog
       _logout();// Call your logout function
      },
      onCancel: () {},
    );
  }

  getAllOrder()async{
    var value= await DBHelper.getAllOrders();
    print(" total order length ${value.length}");
    setState(() {
      totalOrder=value.length;
    });
  }
  /*getOrderConfirmed() async{
    int count = await DBHelper.getConfirmedOrdersCount();
    setState(() {
      confirmOrder=count;
    });
  }
  getOrderPending() async{
    int count = await DBHelper.getPendingOrdersCount();
    setState(() {
      pendingOrder=count;
    });
  }*/
  @override
  void initState() {
    // TODO: implement initState
    super.initState();
    getAllOrder();
    fetchOrders();
    checkPermissionAllOrders();

  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text("DashBoard"),
        backgroundColor: Colors.white,
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 10),
            child: Row(

              children: [
                Text("V-6003"),
                SizedBox(width: 10,),
                IconButton(
                  icon: Icon(Icons.logout),
                  onPressed: showLogoutConfirmation,
                ),
              ],
            ),
          ),
        ],
      ),
      body: Container(
        decoration: BoxDecoration(
         color: Colors.white
        ),
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            children: [
              GridView.count(
                crossAxisCount: 2, // 2 columns
                crossAxisSpacing: 16,
                mainAxisSpacing: 16,
                shrinkWrap: true,
                children: [
                  OrderCard(title: "Total Order\n $totalOrder", color: Colors.orange),
                  OrderCard(title: "Pending Order\n $pendingOrder", color: Colors.red),
                  OrderCard(title: "Confirm Order\n ${confirmOrder}", color: Colors.green),
                  /*InkWell(
                    onTap: (){
                      Get.to(ProductView());
                    },
                      child: OrderCard(title: "New Order", color: Colors.blue)),*/
                  InkWell(
                    onTap: (){
                      Get.to(OrderListPage());
                    },
                      child: OrderCard(title: "Existing Order \n", color: Colors.purple)),
                ],
              ),
              SizedBox(height: 20,),
              InkWell(
                  onTap: (){
                    Get.to(ProductView());
                  },
                  child: Container(
                    height: 100,
                      child: OrderCard(title: "New Order", color: Colors.blue))),
              SizedBox(height: 20,),
              checkPermission==1?InkWell(
                  onTap: (){
                    Get.to(NewDashBoard());
                  },
                  child: Container(
                      height: 100,
                      child: OrderCard(title: "All Order", color: Colors.blue))):Container(),
            ],
          ),
        ),
      ),
    );
  }
}

class OrderCard extends StatelessWidget {
  final String title;
  final Color color;

  OrderCard({required this.title, required this.color});

  @override
  Widget build(BuildContext context) {
    return Material(
      elevation: 8, // Adds shadow effect
      borderRadius: BorderRadius.circular(12),
      child: Container(
        decoration: BoxDecoration(
          color: color.withOpacity(0.9),
          borderRadius: BorderRadius.circular(12),
        ),
        padding: EdgeInsets.all(16),
        alignment: Alignment.center,
        child: Text(
          title,
          style: TextStyle(
            color: Colors.white,
            fontSize: 18,
            fontWeight: FontWeight.bold,
          ),
          textAlign: TextAlign.center,
        ),
      ),
    );
  }
}
class BigOrderCard extends StatelessWidget {
  final String title;
  final Color color;

  BigOrderCard({required this.title, required this.color});

  @override
  Widget build(BuildContext context) {
    return Material(
      elevation: 8, // Adds shadow effect
      borderRadius: BorderRadius.circular(12),
      child: Container(
        decoration: BoxDecoration(
          color: color.withOpacity(0.9),
          borderRadius: BorderRadius.circular(12),
        ),
        padding: EdgeInsets.all(16),
        alignment: Alignment.center,
        child: Text(
          title,
          style: TextStyle(
            color: Colors.white,
            fontSize: 18,
            fontWeight: FontWeight.bold,
          ),
          textAlign: TextAlign.center,
        ),
      ),
    );
  }
}
