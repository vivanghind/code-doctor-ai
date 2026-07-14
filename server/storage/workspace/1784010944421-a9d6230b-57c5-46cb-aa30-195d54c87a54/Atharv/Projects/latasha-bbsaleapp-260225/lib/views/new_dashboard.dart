import 'dart:io';

import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_typeahead/flutter_typeahead.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import 'package:newbillingapp/views/all_orders.dart';
import 'package:newbillingapp/views/cancel_orders.dart';
import 'package:newbillingapp/views/confirms_order.dart';
import 'package:newbillingapp/views/draft_orders.dart';
import 'package:newbillingapp/views/pending_orders.dart';
import 'package:newbillingapp/views/product_page.dart';
import 'package:path_provider/path_provider.dart';
import 'package:pdf/pdf.dart';
import 'package:printing/printing.dart';
import 'package:share_plus/share_plus.dart';
import '../controllers/new_dashboard_controller.dart';
import '../controllers/product_controller.dart';
import '../database/db_helper.dart';
import '../services/api_services.dart';
import 'login_screen.dart';

class NewDashBoard extends StatefulWidget {
  @override
  State<NewDashBoard> createState() => _NewDashBoardState();
}

class _NewDashBoardState extends State<NewDashBoard> {
  final DashboardController controller = Get.put(DashboardController());

  String formatDate(String dateTimeString) {
    DateTime dateTime = DateTime.parse(dateTimeString);
    return "${dateTime.year}-${dateTime.month.toString().padLeft(2, '0')}-${dateTime.day.toString().padLeft(2, '0')}";
  }
  void printPDF(String pdfUrl) async {
    try {
      final response = await Dio().get(pdfUrl, options: Options(responseType: ResponseType.bytes));
      print("response data ${response.data}");
      if (response.statusCode == 200) {
        await Printing.layoutPdf(onLayout: (PdfPageFormat format) async => response.data);
      } else {
        Get.snackbar("Error", "Failed to load PDF for printing.");
      }
    } catch (e) {
      Get.snackbar("Error", "Something went wrong while printing.");
    }
  }

// Function to download and share the PDF
  void sharePDF(String pdfUrl) async {
    try {
      final response = await Dio().get(pdfUrl, options: Options(responseType: ResponseType.bytes));
      if (response.statusCode == 200) {
        final directory = await getApplicationDocumentsDirectory();
        final file = File('${directory.path}/invoice.pdf');
        await file.writeAsBytes(response.data);
        await Share.shareXFiles([XFile(file.path)], text: "Here is your invoice PDF");
      } else {
        Get.snackbar("Error", "Failed to download PDF.");
      }
    } catch (e) {
      Get.snackbar("Error", "Something went wrong while sharing.");
    }
  }
  Widget _buildCustomerDropdown() {
    return  DropdownButtonFormField<Customer>(
      value: controller.selectedCustomerId.isNotEmpty
          ? controller.customerSuggestions.firstWhere(
            (customer) => customer.id == controller.selectedCustomerId,

      )
          : null,
      decoration: InputDecoration(
        labelText: 'Select User',
        border: OutlineInputBorder(),
        labelStyle: TextStyle(fontSize: 10),
      ),
      items: controller.customerSuggestions.map((Customer customer) {
        return DropdownMenuItem<Customer>(
          value: customer,
          child: Text(
            customer.name,
            style: TextStyle(fontSize: 10),
          ),
        );
      }).toList(),
      onChanged: (Customer? customer) {
        if (customer != null) {
          controller.namecontroller.text = customer.name;
          controller.selectedCustomer = customer.name;
          controller.selectedCustomerId = customer.id;

          Get.snackbar("Selected", "You selected ${customer.name}");
          controller.dashBoardData();
          controller.pendingOrders();
          controller.cancelOrders();
        }
      },
    );
  }


  Widget _buildDateRangePicker() {
    return InkWell(
      onTap: () async {
        DateTime now = DateTime.now();
        DateTimeRange? picked = await showDateRangePicker(
          context: context,
          firstDate: DateTime(now.year - 5),
          lastDate: DateTime(now.year + 5),
          initialDateRange: controller.selectedDateRange ??
              DateTimeRange(start: now, end: now),
        );
        if (picked != null) {
          setState(() {
            controller.selectedDateRange = picked;
          });
          controller.dashBoardData();
          controller.pendingOrders();
          controller.cancelOrders();
        }
      },
      child: Container(
        padding: EdgeInsets.all(12),
        decoration: BoxDecoration(
          border: Border.all(color: Colors.grey),
          borderRadius: BorderRadius.circular(8),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              controller.selectedDateRange == null
                  ? "Select Date Range"
                  : "${DateFormat('yyyy-MM-dd').format(controller.selectedDateRange!.start)} - ${DateFormat('yyyy-MM-dd').format(controller.selectedDateRange!.end)}",
              style: TextStyle(fontSize: 12),
            ),
            Icon(Icons.calendar_today, size: 16),
          ],
        ),
      ),
    );
  }
  void _logout() async {
    var userData = await DBHelper.getUser();
    await ApiService.logout(userData!['token'],userData!['id'].toString());
    await DBHelper.clearDatabase(); // Clears all SQLite data
    Get.offAll(() => LoginScreen()); // Navigate to login page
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

  @override
  void initState() {
    controller.fetchCustomerSuggestions("");
    // TODO: implement initState
    super.initState();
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
                Text("V-6006"),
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
      body: GetBuilder<DashboardController>(
        builder: (controller) {
          return Container(
            color: Colors.white,
            padding: EdgeInsets.all(16),
            child: SingleChildScrollView(
              child: Column(
                children: [
                  _buildDateRangePicker(),
                  SizedBox(height: 10),
                  _buildCustomerDropdown(),

                  SizedBox(height: 20),
                  GridView.count(
                    physics: NeverScrollableScrollPhysics(),
                    crossAxisCount: 4,
                    crossAxisSpacing: 5,
                    mainAxisSpacing: 5,
                    shrinkWrap: true,

                    children: [
                     /* InkWell(
                        onTap: (){
                          Get.to(AllOrders());
                        },
                        child: OrderCard(
                            title: "All Order\n ",
                            color: Colors.yellow),
                      ),*/
                      InkWell(
                        onTap: (){
                          if(controller.draftOrder>0){
                            Get.to(DraftOrders());
                          }

                        },
                        child: OrderCard(
                            title: "Draft Order",
                            titleValue: "${controller.draftOrder}",
                            color: Colors.white),
                      ),
                      InkWell(
                        onTap: (){
                          if(controller.confirmOrder>0){
                            Get.to(ConfirmOrder());
                          }

                        },
                        child: OrderCard(
                            title: "Confirm Order",
                            titleValue: "${controller.confirmOrder}",
                            color: Colors.white),
                      ),
                      InkWell(
                        onTap: (){
                          if(controller.pendingOrder>0){
                            Get.to(PendingOrders());
                          }

                        },
                        child: OrderCard(
                          titleValue: "${controller.pendingOrder}",
                            title: "Pending Order",
                            color: Colors.white),
                      ),
                      InkWell(
                        onTap: (){
                          if(controller.cancelOrder>0){
                            Get.to(CancelOrders());
                          }

                        },
                        child: OrderCard(
                            title: "Cancel Order",
                            titleValue: "${controller.cancelOrder}",
                            color: Colors.white),
                      ),




                    ],
                  ),
                  SizedBox(height: 15,),
                  InkWell(
                    onTap: (){
                      Get.to(ProductView());

                    },
                    child: OrderCard(
                        title: "New Order",
                        titleValue: "+",
                        color: Colors.yellow),
                  ),
                  SizedBox(height: 10,),
                  controller.myOrdersData==null?SizedBox():controller.myOrdersData['confirm_orders'].isEmpty?SizedBox():Column(
                    mainAxisAlignment: MainAxisAlignment.start,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Padding(
                        padding: const EdgeInsets.only(left: 5),
                        child: RichText(
                          text: TextSpan(
                            text: "Confirm Orders (", // Text before count
                            style: TextStyle(fontWeight: FontWeight.bold, color: Colors.black),
                            children: <TextSpan>[
                              TextSpan(
                                text: "${controller.myOrdersData['confirm_orders'].length}", // The count
                                style: TextStyle(fontWeight: FontWeight.bold, color: Colors.blue),
                              ),
                              TextSpan(
                                text: ")", // Closing parenthesis
                                style: TextStyle(fontWeight: FontWeight.bold, color: Colors.black),
                              ),
                            ],
                          ),
                        ),
                      ),

                      ListView.builder(
                        shrinkWrap: true,
                        physics: NeverScrollableScrollPhysics(),
                        itemCount: controller.myOrdersData['confirm_orders'].length,
                        itemBuilder: (context, index) {
                          var order = controller.myOrdersData['confirm_orders'][index];
                          print(order["order_confirmed"]);

                          return Card(
                            margin: EdgeInsets.all(8),
                            child:ExpansionTile(
                              initiallyExpanded: false,
                              title: Row(
                                children: [
                                  Expanded(
                                    child: Text(
                                      " Order ID: ${order['orderNumber']}",
                                      style: TextStyle(
                                        color: order['order_confirmed'] == "1" ? Colors.green : Colors.yellow,
                                      ),
                                    ),
                                  ),
                                  Text("${order['order_main_status']??""}",style: TextStyle(fontSize: 7),)
                                ],
                              ),
                              subtitle:Column(
                                mainAxisAlignment: MainAxisAlignment.start,
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                      "Customer: ${order['customer_name']}\nUser Name: ${order['user_name']} \n ${formatDate(order['orderDate'])}"),
                                  Row(
                                    children: [
                                      IconButton(
                                        icon: Icon(Icons.download, color: Colors.blue),
                                        onPressed: () {
                                          printPDF(order['order_url']);
                                        },
                                      ),
                                      IconButton(
                                        icon: Icon(Icons.share, color: Colors.blue),
                                        onPressed: () {
                                          sharePDF(order['order_url']);
                                        },
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                              children: [
                                Column(
                                  children: order['products'].map<Widget>((product) {
                                    return Column(
                                      children: [
                                        ListTile(
                                          title: Text(product['name']),
                                          subtitle: Text(
                                            "Size: ${product['size']}, Color: ${product['color']}, Rate: ${product['rate']}",
                                          ),
                                        /*  trailing: Text("Qty: ${product['quantity']}"),*/
                                        ),
                                        Padding(
                                          padding: const EdgeInsets.all(8.0),
                                          child: Table(
                                            border: TableBorder.all(color: Colors.black),
                                            columnWidths: {
                                              0: FlexColumnWidth(1.5), // Particular
                                              1: FlexColumnWidth(1), // Qty
                                              2: FlexColumnWidth(1), // Rate
                                              3: FlexColumnWidth(1), // Discount
                                              4: FlexColumnWidth(1), // Status
                                            },
                                            children: [
                                              // Table Header
                                              TableRow(

                                                decoration: BoxDecoration(color: Colors.grey[300]),
                                                children: [
                                                  TableCell(child: Padding(padding: EdgeInsets.all(8), child: Text("Particular", style: TextStyle(fontWeight: FontWeight.bold,fontSize: 8)))),
                                                  TableCell(child: Padding(padding: EdgeInsets.all(8), child: Text("Qty", style: TextStyle(fontWeight: FontWeight.bold,fontSize: 8)))),
                                                  TableCell(child: Padding(padding: EdgeInsets.all(8), child: Text("Rate", style: TextStyle(fontWeight: FontWeight.bold,fontSize: 8)))),
                                                  TableCell(child: Padding(padding: EdgeInsets.all(8), child: Text("Discount", style: TextStyle(fontWeight: FontWeight.bold,fontSize: 8)))),
                                                  TableCell(child: Padding(padding: EdgeInsets.all(8), child: Text("Status", style: TextStyle(fontWeight: FontWeight.bold,fontSize: 8)))),
                                                ],
                                              ),

                                              // Product Rows


                                              // Additional row for Mobile
                                              TableRow(
                                                children: [
                                                  TableCell(child: Padding(padding: EdgeInsets.all(8), child: Text("Mobile", style: TextStyle(fontWeight: FontWeight.bold,fontSize: 8)))),
                                                  TableCell(child: Padding(padding: EdgeInsets.all(8), child: Text("${product['mobile_quantity'] ?? 'N/A'}",style:TextStyle(fontSize: 8),))),
                                                  TableCell(child: Padding(padding: EdgeInsets.all(8), child: Text("${product['mobile_rate'] ?? 'N/A'}",style:TextStyle(fontSize: 8),))),
                                                  TableCell(child: Padding(padding: EdgeInsets.all(8), child: Text("${product['mobile_discount'] ?? 'N/A'}",style:TextStyle(fontSize: 8),))),
                                                  TableCell(child: Padding(padding: EdgeInsets.all(8), child: Text("${product['status'] ?? 'N/A'}",style:TextStyle(fontSize: 8),))),
                                                ],
                                              ),

                                              // Additional row for Application
                                              TableRow(
                                                children: [
                                                  TableCell(child: Padding(padding: EdgeInsets.all(8), child: Text("Application", style: TextStyle(fontWeight: FontWeight.bold,fontSize:8)))),
                                                  TableCell(child: Padding(padding: EdgeInsets.all(8), child: Text("${product['system_quantity'] ?? 'N/A'}",style:TextStyle(fontSize: 8),))),
                                                  TableCell(child: Padding(padding: EdgeInsets.all(8), child: Text("${product['system_rate'] ?? 'N/A'}",style:TextStyle(fontSize: 8),))),
                                                  TableCell(child: Padding(padding: EdgeInsets.all(8), child: Text("${product['system_discount'] ?? 'N/A'}",style:TextStyle(fontSize:8),))),
                                                  TableCell(child: Padding(padding: EdgeInsets.all(8), child: Text("${product['status'] ?? 'N/A'}",style:TextStyle(fontSize: 8),))),
                                                ],
                                              ),
                                            ],
                                          ),
                                        ),
                                      ],
                                    );
                                  }).toList(),
                                ),

                                // Table with Particular, Qty, Rate, Discount, and Status

                              ],
                            ),
                          );
                        },
                      ),
                    ],
                  ),
                  SizedBox(height: 10,),
                  controller.myOrdersData==null?SizedBox():controller.myOrdersData['draft_orders'].isEmpty?SizedBox():Column(
                    mainAxisAlignment: MainAxisAlignment.start,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Padding(
                        padding: const EdgeInsets.only(left: 5),
                        child: RichText(
                          text: TextSpan(
                            text: "Draft Orders (", // Text before count
                            style: TextStyle(fontWeight: FontWeight.bold, color: Colors.black),
                            children: <TextSpan>[
                              TextSpan(
                                text: "${controller.myOrdersData['draft_orders'].length}", // The count
                                style: TextStyle(fontWeight: FontWeight.bold, color: Colors.blue),
                              ),
                              TextSpan(
                                text: ")", // Closing parenthesis
                                style: TextStyle(fontWeight: FontWeight.bold, color: Colors.black),
                              ),
                            ],
                          ),
                        ),
                      ),

                      ListView.builder(
                        physics: NeverScrollableScrollPhysics(),
                        shrinkWrap: true,
                        itemCount: controller.myOrdersData['draft_orders'].length,
                        itemBuilder: (context, index) {
                          var order = controller.myOrdersData['draft_orders'][index];
                          print(order["order_confirmed"]);

                          return Card(
                            margin: EdgeInsets.all(8),
                            child: ExpansionTile(
                              initiallyExpanded: false,
                              title: Text(" Order ID: ${order['orderNumber']}",style: TextStyle(color:order['order_confirmed']=="1"?Colors.green:Colors.yellow),),
                              subtitle: Text(" Customer: ${order['customer_name']}\n User Name: ${order['user_name']} \n ${formatDate(order['orderDate'])}"),
                              children: [
                                Column(
                                  children: order['products'].map<Widget>((product) {
                                    return ListTile(
                                      title: Text(product['name']),
                                      subtitle: Text(
                                        "Size: ${product['size']}, Color: ${product['color']}, Rate: ${product['rate']}",),
                                      trailing: Text("Qty: ${product['quantity']}"),
                                    );
                                  }).toList(),
                                ),

                                /*order['order_confirmed']!="1"? ButtonBar(
                          alignment: MainAxisAlignment.end,
                          children: [
                            ElevatedButton.icon(
                              icon: Icon(Icons.edit),
                              label: Text("Edit"),
                              onPressed: () {
                                Get.to(() => EditOrderScreen(orderId: order['order_id'].toString()));
                              },
                            ),
                          ],
                        ):SizedBox()*/
                              ],
                            ),
                          );
                        },
                      ),
                    ],
                  ),


                ],
              ),
            ),
          );
        },
      ),
    );
  }
}

class OrderCard extends StatelessWidget {
  final String title;
  final Color color;
  final String titleValue;

  OrderCard({required this.title, required this.color,required this.titleValue});

  @override
  Widget build(BuildContext context) {
    return Material(
      elevation: 8,
      borderRadius: BorderRadius.circular(12),
      child: Container(
        decoration: BoxDecoration(
          color: color.withOpacity(0.9),
          borderRadius: BorderRadius.circular(12),
        ),
        padding: EdgeInsets.all(16),
        alignment: Alignment.center,
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Text(
              title,
              style: TextStyle(
                color: Colors.black,
                fontSize: title=="New Order"?16:10,
                fontWeight: FontWeight.bold,
              ),
              textAlign: TextAlign.center,
            ),
            title=="New Order"?SizedBox():Text(
              titleValue,
              style: TextStyle(
                color: Colors.blue,
                fontSize: 10,
                fontWeight: FontWeight.bold,
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
}
