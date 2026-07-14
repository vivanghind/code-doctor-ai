import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:newbillingapp/controllers/new_dashboard_controller.dart';


class PendingOrders extends StatefulWidget {
  @override
  State<PendingOrders> createState() => _PendingOrdersState();
}

class _PendingOrdersState extends State<PendingOrders> {
  final DashboardController controller = Get.put(DashboardController());
  @override
  void initState() {
    //controller.fetchOrders();
    // TODO: implement initState
    super.initState();
  }
  String formatDate(String dateTimeString) {
    DateTime dateTime = DateTime.parse(dateTimeString);
    return "${dateTime.year}-${dateTime.month.toString().padLeft(2, '0')}-${dateTime.day.toString().padLeft(2, '0')}";
  }
  @override
  Widget build(BuildContext context) {
    return GetBuilder<DashboardController>(builder: (controller){
      return Scaffold(
        appBar: AppBar(title: Text("Order List")),
        body: ListView.builder(
          itemCount: controller.pendingData['pending_orders'].length,
          itemBuilder: (context, index) {
            var order = controller.pendingData['pending_orders'][index];
            print(order["order_confirmed"]);

            return Card(
              margin: EdgeInsets.all(8),
              child: ExpansionTile(
                initiallyExpanded: false,
                title: Row(
                  children: [
                    Expanded(
                      child: Text(
                        "Order ID: ${order['orderNumber']}",
                        style: TextStyle(
                          color: order['order_confirmed'] == "1" ? Colors.green : Colors.yellow,
                        ),
                      ),
                    ),
                    Text("${order['order_main_status']??""}",style: TextStyle(fontSize: 9),)
                  ],
                ),
                subtitle: Text("Customer: ${order['customer_name']} \n ${formatDate(order['orderDate'])}"),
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
      );
    });
  }
}
