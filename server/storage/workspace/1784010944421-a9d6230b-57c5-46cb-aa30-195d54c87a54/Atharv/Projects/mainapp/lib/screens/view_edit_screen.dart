import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:mainapp/screens/edit_product_screen.dart';
import 'package:mainapp/screens/home_screen.dart';
import '../services/database_service.dart';
import '../constants/api.dart';
import '../utils/device_info.dart';

class ViewEditScreen extends StatefulWidget {
  final String userId;

  const ViewEditScreen({super.key, required this.userId});

  @override
  _ViewEditScreenState createState() => _ViewEditScreenState();
}

class _ViewEditScreenState extends State<ViewEditScreen> {
  List<Map<String, dynamic>> productDetails = [];
  String? deviceId;
  bool isLoading = true; // ✅ Added loading indicator

  @override
  void initState() {
    super.initState();
    fetchDeviceId();
    fetchStoredProductDetails();
  }

  /// **✅ Fetch Device ID**
  Future<void> fetchDeviceId() async {
    String? id = await DeviceInfo.getDeviceId();
    setState(() {
      deviceId = id;
    });
  }

  /// **🔹 Fetch Stored Product Details (`is_confirm = 0`)**
  Future<void> fetchStoredProductDetails() async {
    setState(() => isLoading = true); // ✅ Show loading indicator

    List<Map<String, dynamic>> details =
        await DatabaseService.instance.fetchAllProductDetails();

    print("🔍 Fetched Product Details: ${details.length} items");

    if (details.isNotEmpty) {
      List<Map<String, dynamic>> mutableDetails =
          List<Map<String, dynamic>>.from(details);

      mutableDetails.sort((a, b) => a['color_code'].compareTo(b['color_code']));

      setState(() {
        productDetails = mutableDetails;
        isLoading = false; // ✅ Hide loading indicator
      });
    } else {
      print("❌ No Product Details Found!");
      setState(() => isLoading = false);
    }
  }

  /// **✅ Remove Product from SQLite**
  Future<void> removeProduct(String productNo) async {
    await DatabaseService.instance.deleteProductDetails(productNo);
    setState(() {
      productDetails.removeWhere((item) => item['product_no'] == productNo);
    });
  }

  /// **✅ Send All Products to API in One Go**
  Future<void> confirmProduct() async {
    if (deviceId == null) {
      print("❌ Device ID is null, waiting for it...");
      await fetchDeviceId();
    }

    Map<String, List<Map<String, dynamic>>> groupedProducts = {};

    // ✅ Group products by `product_token_number`
    for (var detail in productDetails) {
      String productNo = detail['product_no'].toString();
      if (!groupedProducts.containsKey(productNo)) {
        groupedProducts[productNo] = [];
      }
      groupedProducts[productNo]!.add(detail);
    }

    for (var productNo in groupedProducts.keys) {
      // ✅ Fetch details from the first entry (Assuming same for all rows)
      var firstEntry = groupedProducts[productNo]!.first;

      final payload = {
        "user_id": widget.userId,
        "device_id": deviceId,
        "size_name": firstEntry['size_code'],
        "is_confirm": 1, // ✅ Final Confirmation
        "product_token_number": productNo,
        "location_id": firstEntry['location_id'].toString(),
        "category_id": firstEntry['category_id'].toString(),
        "subcategory_id": firstEntry['subcategory_id'].toString(),
        "product_name": firstEntry['product_name'].toString(),
        "colors": groupedProducts[productNo]!.map((detail) {
          return {
            "color_id": detail['color_id'],
            "color_code": detail['color_code'],
            "size_id": detail['size_id'],
            "size_code": detail['size_code'],
            "purchase_rate":
                int.tryParse(detail['purchase_rate'].toString().trim()) ?? 0,
            "selling_rate":
                int.tryParse(detail['selling_rate'].toString().trim()) ?? 0,
            "number_of_rolls":
                int.tryParse(detail['roll_quantity'].toString().trim()) ?? 0,
          };
        }).toList()
      };

      try {
        var response = await http.post(
          Uri.parse(apis.productInsert),
          body: jsonEncode(payload),
          headers: {"Content-Type": "application/json"},
        );

        if (response.statusCode == 200 || response.statusCode == 201) {
          await removeProduct(productNo);
          print("✅ Product $productNo Confirmed Successfully!");
        } else {
          print("❌ API request failed for Product $productNo.");
        }
      } catch (e) {
        print("❌ Error confirming product: $e");
      }
    }

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text("✅ All Products Confirmed Successfully!")),
    );

    await Future.delayed(Duration(milliseconds: 500));

    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute(builder: (context) => HomeScreen()),
      (route) => false,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("View & Edit Products")),
      body: isLoading
          ? const Center(
              child: CircularProgressIndicator()) // ✅ Show Loading Indicator
          : Column(
              children: [
                Expanded(
                  child: SingleChildScrollView(
                    child: Column(
                      children: [
                        // ✅ Wrap with SingleChildScrollView for both horizontal and vertical scrolling
                        SingleChildScrollView(
                          scrollDirection: Axis.horizontal,
                          child: DataTable(
                            columnSpacing: 16.0,
                            columns: const [
                              DataColumn(label: Text("Product No")),
                              DataColumn(label: Text("Color")),
                              DataColumn(label: Text("Size")),
                              DataColumn(label: Text("PR")),
                              DataColumn(label: Text("SR")),
                              DataColumn(label: Text("Roll Qty")),
                              DataColumn(label: Text("Actions")),
                            ],
                            rows: productDetails.map((detail) {
                              return DataRow(cells: [
                                DataCell(Text(detail['product_no'].toString())),
                                DataCell(Text(detail['color_code'])),
                                DataCell(Text(detail['size_code'])),
                                DataCell(
                                    Text(detail['purchase_rate'].toString())),
                                DataCell(
                                    Text(detail['selling_rate'].toString())),
                                DataCell(
                                    Text(detail['roll_quantity'].toString())),

                                /// **✅ Actions - Edit & Delete**
                                DataCell(Row(
                                  children: [
                                    IconButton(
                                      icon: const Icon(Icons.edit,
                                          color: Colors.blue),
                                      onPressed: () {
                                        print(
                                            "📌 Editing Product: ${detail['product_no']}"); // ✅ Debugging Log

                                        Navigator.push(
                                          context,
                                          MaterialPageRoute(
                                            builder: (context) =>
                                                EditProductScreen(
                                              userId: widget.userId,
                                              productNo: detail['product_no']
                                                  .toString(),
                                            ),
                                          ),
                                        );
                                      },
                                    ),
                                    IconButton(
                                      icon: const Icon(Icons.delete,
                                          color: Colors.red),
                                      onPressed: () => removeProduct(
                                          detail['product_no'].toString()),
                                    ),
                                  ],
                                )),
                              ]);
                            }).toList(),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 20),

                /// **✅ Confirm Button**
                ElevatedButton(
                  onPressed: confirmProduct,
                  child: const Text("Confirm"),
                ),
              ],
            ),
    );
  }
}
