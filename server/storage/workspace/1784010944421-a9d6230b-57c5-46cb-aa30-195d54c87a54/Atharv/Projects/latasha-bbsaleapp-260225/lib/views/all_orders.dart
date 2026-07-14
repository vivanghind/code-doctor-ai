import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:newbillingapp/controllers/new_dashboard_controller.dart';


class AllOrders extends StatefulWidget {
  @override
  State<AllOrders> createState() => _AllOrdersState();
}

class _AllOrdersState extends State<AllOrders> {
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
          itemCount: controller.myOrdersData['all_orders'].length,
          itemBuilder: (context, index) {
            var order = controller.myOrdersData['all_orders'][index];
            print(order["order_confirmed"]);

            return Card(
              margin: EdgeInsets.all(8),
              child: ExpansionTile(
                title: Text("Order ID: ${order['orderNumber']}",style: TextStyle(color:order['order_confirmed']=="1"?Colors.green:Colors.yellow),),
                subtitle: Text("Customer: ${order['customer_name']} \n ${formatDate(order['orderDate'])}"),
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
      );
    });
  }
}
