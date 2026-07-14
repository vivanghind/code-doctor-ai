// ignore_for_file: library_private_types_in_public_api

import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:mainapp/screens/home_screen.dart';
import '../services/database_service.dart';
import '../constants/api.dart';
import '../utils/device_info.dart';

class ViewProductScreen extends StatefulWidget {
  final String token;
  final String userId;

  const ViewProductScreen(
      {super.key, required this.token, required this.userId});

  @override
  _ViewProductScreenState createState() => _ViewProductScreenState();
}

class _ViewProductScreenState extends State<ViewProductScreen> {
  List<Map<String, dynamic>> productDetails = [];
  String? deviceId;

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

  /// **🔹 Fetch Stored Product Details (is_confirm = 0)**
  Future<void> fetchStoredProductDetails() async {
    List<Map<String, dynamic>> details =
        await DatabaseService.instance.fetchProductDetailsByNo(widget.token);

    if (details.isNotEmpty) {
      List<Map<String, dynamic>> mutableDetails =
          List<Map<String, dynamic>>.from(details);

      mutableDetails.sort((a, b) => a['color_code'].compareTo(b['color_code']));

      setState(() {
        productDetails = mutableDetails;
      });
    }
  }

  /// **✅ Send Data to API with is_confirm = 1**
  Future<void> confirmProduct() async {
    if (deviceId == null) {
      print("❌ Device ID not available.");
      return;
    }

    final payload = {
      "user_id": widget.userId,
      "device_id": deviceId,
      "is_confirm": 1,
      "product_token_number": widget.token,
      "colors": productDetails.map((detail) {
        return {
          "color_id": detail['color_id'],
          "color_code": detail['color_code'],
          "size_id": detail['size_id'],
          "size_code": detail['size_code'],
          "purchase_rate": detail['purchase_rate'].isNotEmpty
              ? int.parse(detail['purchase_rate'])
              : 0,
          "selling_rate": detail['selling_rate'].isNotEmpty
              ? int.parse(detail['selling_rate'])
              : 0,
          "number_of_rolls": detail['roll_quantity'].isNotEmpty
              ? int.parse(detail['roll_quantity'])
              : 0,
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
        await DatabaseService.instance.deleteProductDetails(widget.token);
        await DatabaseService.instance.deleteProductSo(widget.token);

        ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text("✅ Product Confirmed Successfully!")));

        Navigator.pop(context);
      } else {
        print("❌ API request failed.");
      }
    } catch (e) {
      print("❌ Error confirming product: $e");
    }
  }

  /// **✅ Save Draft (Keeps is_confirm = 0 and Redirects to Home)**
  Future<void> saveDraft() async {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text("✅ Draft Saved Successfully!")),
    );

    // ✅ Navigate using explicit widget
    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute(builder: (context) => HomeScreen()),
      (route) => false,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("View Product Details")),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            // **✅ Data Table (Sorted by Color Name)**
            if (productDetails.isNotEmpty)
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: DataTable(
                  columnSpacing: 16.0,
                  headingRowColor: WidgetStateColor.resolveWith(
                      (states) => Colors.blueGrey.shade100),
                  columns: const [
                    DataColumn(label: Text("Color")),
                    DataColumn(label: Text("Size")),
                    DataColumn(label: Text("Purchase Rate")),
                    DataColumn(label: Text("Selling Rate")),
                    DataColumn(label: Text("Roll Qty")),
                  ],
                  rows: productDetails.map((detail) {
                    return DataRow(cells: [
                      DataCell(Text(detail['color_code'])),
                      DataCell(Text(detail['size_code'])),
                      DataCell(Text(detail['purchase_rate'].toString())),
                      DataCell(Text(detail['selling_rate'].toString())),
                      DataCell(Text(detail['roll_quantity'].toString())),
                    ]);
                  }).toList(),
                ),
              ),
            const SizedBox(height: 20),

            // **✅ "OK" Button (Confirm Product)**
            ElevatedButton(
              onPressed: confirmProduct,
              child: const Text("OK"),
            ),

            const SizedBox(height: 10),

            // **💾 "Save Draft" Button**
            OutlinedButton(
              onPressed: saveDraft,
              child: const Text("Save Draft"),
            ),
          ],
        ),
      ),
    );
  }
}
