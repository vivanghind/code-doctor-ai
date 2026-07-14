import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:newbillingapp/views/home_screen.dart';
import 'package:newbillingapp/views/new_dashboard.dart';
import '../controllers/product_controller.dart';

class ProductDetailPage extends StatelessWidget {
  final ProductController controller = Get.find<ProductController>();
  String formatDate(String dateTimeString) {
    DateTime dateTime = DateTime.parse(dateTimeString);
    return "${dateTime.year}-${dateTime.month.toString().padLeft(2, '0')}-${dateTime.day.toString().padLeft(2, '0')}";
  }
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text("Order Details"),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Obx(() {
          return SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text("Order No: ${controller.orderNumber.value}",
                    style: TextStyle(fontWeight: FontWeight.bold)),
                SizedBox(height: 10),
                Text("Order Date: ${formatDate(controller.orderDate.value)}",
                    style: TextStyle(fontWeight: FontWeight.bold)),
                SizedBox(height: 10),
                Text("Customer: ${controller.selectedCustomer.value}",
                    style: TextStyle(fontWeight: FontWeight.bold)),
                SizedBox(height: 20),

                Text("Product Details", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                SizedBox(height: 10),

                _buildProductTable(),

            Padding(
              padding: const EdgeInsets.all(16.0),
              child: Align(
                alignment: Alignment.center,
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    ElevatedButton(
                      onPressed: () {
                       Get.offAll(NewDashBoard());
                       // controller.confirmOrder();
                        // Handle confirmation action
                        //Get.snackbar("Confirmed", "Order has been confirmed successfully.");
                      },
                      child: Text("Cancel"),
                    ),
                    SizedBox(width: 10,),
                    ElevatedButton(
                      onPressed: () {
                        controller.confirmOrder();
                        // Handle confirmation action
                        //Get.snackbar("Confirmed", "Order has been confirmed successfully.");
                      },
                      child: Text("Confirm"),
                    ),
                  ],
                ),
              )),
              ],
            ),
          );
        }),
      ),
    );
  }

  Widget _buildProductTable() {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: DataTable(
        columnSpacing: 15,
        horizontalMargin: 0,
        headingRowHeight: 28, // Reduced heading row height
        dataRowHeight: 35,
        columns: [
          DataColumn(label: Text("Sr. No", style: TextStyle(fontSize: 10))),
          DataColumn(label: Text("Product Name", style: TextStyle(fontSize: 10))),
          DataColumn(label: Text("Size", style: TextStyle(fontSize: 10))),
          DataColumn(label: Text("Color", style: TextStyle(fontSize: 10))),
          DataColumn(label: Text("Discount", style: TextStyle(fontSize: 10))),
          DataColumn(label: Text("Quantity", style: TextStyle(fontSize: 10))),
          DataColumn(label: Text("Rate", style: TextStyle(fontSize: 10))),
        ],
        rows: controller.productEntries.asMap().entries.map((entry) {
          int index = entry.key;
          ProductEntry product = entry.value;

          return DataRow(
            cells: [
              DataCell(Text((index + 1).toString())),
              DataCell(Text(product.nameController.text,style: TextStyle(fontSize: 10),)),
              DataCell(Text(product.selectedSize.value,style: TextStyle(fontSize: 10),)),
              DataCell(Text(product.selectedColor.value,style: TextStyle(fontSize: 10),)),
              DataCell(Text(product.discountController.text,style: TextStyle(fontSize: 10),),),
              DataCell(Text(product.quantityController.text,style: TextStyle(fontSize: 10),)),
              DataCell(Text(product.rateController.text,style: TextStyle(fontSize: 10),)),
            ],
          );
        }).toList(),
      ),
    );
  }
}
