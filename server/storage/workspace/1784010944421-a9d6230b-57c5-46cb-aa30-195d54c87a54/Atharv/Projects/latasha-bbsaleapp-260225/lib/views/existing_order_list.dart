import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../controllers/order_controller.dart';
import 'edit_order.dart';

class OrderListPage extends StatefulWidget {
  @override
  State<OrderListPage> createState() => _OrderListPageState();
}

class _OrderListPageState extends State<OrderListPage> {
  final OrderListController controller = Get.put(OrderListController());
  @override
  void initState() {
controller.fetchOrders();
    // TODO: implement initState
    super.initState();
  }
  String formatDate(String dateTimeString) {
    DateTime dateTime = DateTime.parse(dateTimeString);
    return "${dateTime.year}-${dateTime.month.toString().padLeft(2, '0')}-${dateTime.day.toString().padLeft(2, '0')}";
  }
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text("Order List")),
      body: Obx(() {
        if (controller.orders.isEmpty) {
          return Center(child: Text("No orders found"));
        }
        return ListView.builder(
          itemCount: controller.orders.length,
          itemBuilder: (context, index) {
            var order = controller.orders[index];
            print(order["order_confirmed"]);

            return Card(
              margin: EdgeInsets.all(8),
              child: ExpansionTile(
                title: Text("Order ID: ${order['order_id']}",style: TextStyle(color:order['order_confirmed']=="1"?Colors.green:Colors.yellow),),
                subtitle: Text("Customer: ${order['customer_name']} \n ${formatDate(order['order_date'])}"),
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

                 order['order_confirmed']!="1"? ButtonBar(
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
                  ):SizedBox()
                ],
              ),
            );
          },
        );
      }),
    );
  }
}
