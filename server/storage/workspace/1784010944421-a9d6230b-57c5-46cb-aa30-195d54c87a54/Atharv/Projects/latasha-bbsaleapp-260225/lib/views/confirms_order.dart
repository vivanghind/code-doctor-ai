import 'dart:io';

import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:path_provider/path_provider.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';
import 'package:pdf/pdf.dart';
import 'package:newbillingapp/controllers/new_dashboard_controller.dart';
import 'package:http/http.dart' as http;
import 'package:share_plus/share_plus.dart';

class ConfirmOrder extends StatefulWidget {
  @override
  State<ConfirmOrder> createState() => _ConfirmOrderState();
}

class _ConfirmOrderState extends State<ConfirmOrder> {
  final DashboardController controller = Get.put(DashboardController());

  @override
  void initState() {
    super.initState();
  }

  String formatDate(String dateTimeString) {
    DateTime dateTime = DateTime.parse(dateTimeString);
    return "${dateTime.year}-${dateTime.month.toString().padLeft(2, '0')}-${dateTime.day.toString().padLeft(2, '0')}";
  }

  void printPDF(String pdfUrl) async {
    try {
      final response = await Dio().get(pdfUrl, options: Options(responseType: ResponseType.bytes));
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

  @override
  Widget build(BuildContext context) {
    return GetBuilder<DashboardController>(builder: (controller) {
      return Scaffold(
        appBar: AppBar(
          title: Text("Confirm Order"),

        ),
        body: ListView.builder(
          itemCount: controller.myOrdersData['confirm_orders'].length,
          itemBuilder: (context, index) {
            var order = controller.myOrdersData['confirm_orders'][index];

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
                              color: order['order_confirmed'] == "1" ? Colors.green : Colors.yellow),
                        )),
                    Text("${order['order_main_status'] ?? ""}", style: TextStyle(fontSize: 7))
                  ],
                ),
                subtitle: Column(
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
                            subtitle: Text("Size: ${product['size']}, Color: ${product['color']}, Rate: ${product['rate']}"),
                          ),
                          Padding(
                            padding: const EdgeInsets.all(8.0),
                            child: Table(
                              border: TableBorder.all(color: Colors.black),
                              columnWidths: {
                                0: FlexColumnWidth(1.5),
                                1: FlexColumnWidth(1),
                                2: FlexColumnWidth(1),
                                3: FlexColumnWidth(1),
                                4: FlexColumnWidth(1),
                              },
                              children: [
                                TableRow(
                                  decoration: BoxDecoration(color: Colors.grey[300]),
                                  children: [
                                    TableCell(child: Padding(padding: EdgeInsets.all(8), child: Text("Particular", style: TextStyle(fontWeight: FontWeight.bold, fontSize: 8)))),
                                    TableCell(child: Padding(padding: EdgeInsets.all(8), child: Text("Qty", style: TextStyle(fontWeight: FontWeight.bold, fontSize: 8)))),
                                    TableCell(child: Padding(padding: EdgeInsets.all(8), child: Text("Rate", style: TextStyle(fontWeight: FontWeight.bold, fontSize: 8)))),
                                    TableCell(child: Padding(padding: EdgeInsets.all(8), child: Text("Discount", style: TextStyle(fontWeight: FontWeight.bold, fontSize: 8)))),
                                    TableCell(child: Padding(padding: EdgeInsets.all(8), child: Text("Status", style: TextStyle(fontWeight: FontWeight.bold, fontSize: 8)))),
                                  ],
                                ),
                                TableRow(
                                  children: [
                                    TableCell(child: Padding(padding: EdgeInsets.all(8), child: Text("Mobile", style: TextStyle(fontWeight: FontWeight.bold, fontSize: 8)))),
                                    TableCell(child: Padding(padding: EdgeInsets.all(8), child: Text("${product['mobile_quantity'] ?? 'N/A'}", style: TextStyle(fontSize: 8)))),
                                    TableCell(child: Padding(padding: EdgeInsets.all(8), child: Text("${product['mobile_rate'] ?? 'N/A'}", style: TextStyle(fontSize: 8)))),
                                    TableCell(child: Padding(padding: EdgeInsets.all(8), child: Text("${product['mobile_discount'] ?? 'N/A'}", style: TextStyle(fontSize: 8)))),
                                    TableCell(child: Padding(padding: EdgeInsets.all(8), child: Text("${product['status'] ?? 'N/A'}", style: TextStyle(fontSize: 8)))),
                                  ],
                                ),
                              ],
                            ),
                          ),
                        ],
                      );
                    }).toList(),
                  ),
                ],
              ),
            );
          },
        ),
      );
    });
  }
}
