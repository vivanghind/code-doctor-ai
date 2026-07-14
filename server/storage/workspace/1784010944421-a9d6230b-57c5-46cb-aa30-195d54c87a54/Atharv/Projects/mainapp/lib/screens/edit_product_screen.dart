// ignore_for_file: library_private_types_in_public_api

import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:mainapp/models/product_model.dart';
import 'package:mainapp/services/api_service.dart';
import '../services/database_service.dart';
import '../constants/api.dart';
import '../utils/device_info.dart';

class EditProductScreen extends StatefulWidget {
  final String userId;
  final String productNo; // ✅ Specific Product Number

  const EditProductScreen(
      {super.key, required this.userId, required this.productNo});

  @override
  _EditProductScreenState createState() => _EditProductScreenState();
}

class _EditProductScreenState extends State<EditProductScreen> {
  List<Map<String, dynamic>> productDetails = [];
  String? deviceId;

  List<Map<String, dynamic>> companies = [];
  List<Map<String, dynamic>> categories = [];
  List<Map<String, dynamic>> subcategories = [];
  List<Map<String, dynamic>> colors = [];
  List<Map<String, dynamic>> sizes = [];

  String? selectedCompany;
  String? selectedCategory;
  String? selectedSubcategory;
  late TextEditingController productNameController; // ✅ Editable Product Name

  @override
  void initState() {
    super.initState();
    productNameController = TextEditingController();
    fetchDeviceId();
    fetchStoredProducts();
  }

  /// **✅ Fetch Device ID**
  Future<void> fetchDeviceId() async {
    String? id = await DeviceInfo.getDeviceId();
    setState(() {
      deviceId = id;
    });
  }

  /// **🔹 Fetch Selected Product Details (`is_confirm = 0`)**
  Future<void> fetchStoredProducts() async {
    List<Map<String, dynamic>> details = await DatabaseService.instance
        .fetchProductDetailsByNo(widget.productNo);

    if (details.isNotEmpty) {
      setState(() {
        productDetails = List<Map<String, dynamic>>.from(details);
        selectedCompany = details.first['location_id'].toString();
        selectedCategory = details.first['category_id'].toString();
        selectedSubcategory = details.first['subcategory_id'].toString();
        productNameController.text = details.first['product_name'].toString();
      });
    }

    await fetchCompanies();
  }

  /// **🔹 Fetch API Data for Selection**
  Future<void> fetchCompanies() async {
    var response = await ApiService.fetchCompanies(widget.userId, deviceId!);
    if (response != null) {
      setState(() {
        companies = response;
      });
      await fetchCategories();
    }
  }

  Future<void> fetchCategories() async {
    var response =
        await ApiService.fetchCategories(deviceId!, selectedCompany!);
    if (response != null) {
      setState(() {
        categories = response;
      });
      await fetchSubcategories();
    }
  }

  Future<void> fetchSubcategories() async {
    List<Subcategory>? response = await ApiService.fetchSubcategories(
        deviceId!, widget.userId, selectedCategory!, selectedCompany!);

    if (response != null) {
      setState(() {
        subcategories = response
            .map((subcategory) => {
                  "id": subcategory.id.toString(),
                  "name": subcategory.name,
                })
            .toList();
      });
    }
  }

  Future<void> fetchColors() async {
    var response = await ApiService.fetchColors(widget.userId, deviceId!);
    if (response != null) {
      setState(() {
        colors = response;
      });
    }
  }

  Future<void> fetchSizes() async {
    var response = await ApiService.fetchSizes(widget.userId, deviceId!);
    if (response != null) {
      setState(() {
        sizes = response;
      });
    }
  }

  /// **✅ Remove Product Row from SQLite & UI**
  void removeProductDetail(int index) async {
    String colorCode = productDetails[index]['color_code'].toString();
    String sizeCode = productDetails[index]['size_code'].toString();

    await DatabaseService.instance.deleteProductDetailByAttributes(
      productNo: widget.productNo,
      colorCode: colorCode,
      sizeCode: sizeCode,
    );

    setState(() {
      productDetails.removeAt(index);
    });

    print(
        "✅ Product Removed: ${widget.productNo} | Color: $colorCode | Size: $sizeCode");
  }

  /// **✅ Send Edited Data to API**
  Future<void> confirmEditedProducts() async {
    if (deviceId == null) {
      print("❌ Device ID not available.");
      return;
    }

    if (productDetails.isEmpty) {
      print("❌ No products left to confirm.");
      return;
    }

    var firstEntry = productDetails.first;

    final payload = {
      "user_id": widget.userId,
      "device_id": deviceId,
      "is_confirm": 1,
      "product_token_number": widget.productNo,
      "size_name": firstEntry['size_code'],
      "location_id": selectedCompany,
      "category_id": selectedCategory,
      "subcategory_id": selectedSubcategory,
      "product_name": productNameController.text, // ✅ Editable Product Name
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
        await DatabaseService.instance.deleteProductDetails(widget.productNo);
        await DatabaseService.instance.deleteProductSo(widget.productNo);
        print("✅ Product ${widget.productNo} Confirmed Successfully!");

        ScaffoldMessenger.of(context).showSnackBar(SnackBar(
            content: Text("✅ Product ${widget.productNo} Confirmed!")));

        Navigator.pop(context);
      } else {
        print("❌ API request failed for Product ${widget.productNo}.");
      }
    } catch (e) {
      print("❌ Error confirming product: $e");
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text("Edit Product - ${widget.productNo}")),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            TextField(
              controller: productNameController,
              decoration: const InputDecoration(labelText: "Product Name"),
            ),
            DropdownButtonFormField(
              value: selectedCompany,
              hint: const Text("Select Company"),
              items: companies.map((company) {
                return DropdownMenuItem(
                    value: company['id'].toString(),
                    child: Text(company['name']));
              }).toList(),
              onChanged: (value) {
                setState(() {
                  selectedCompany = value;
                  fetchCategories();
                });
              },
            ),
            Expanded(
              child: SingleChildScrollView(
                child: DataTable(
                  columnSpacing: 16.0,
                  columns: const [
                    DataColumn(label: Text("Color")),
                    DataColumn(label: Text("Size")),
                    DataColumn(label: Text("PR")),
                    DataColumn(label: Text("SR")),
                    DataColumn(label: Text("Roll Qty")),
                    DataColumn(label: Text("Actions")),
                  ],
                  rows: productDetails.map((detail) {
                    return DataRow(cells: [
                      DataCell(Text(detail['color_code'])),
                      DataCell(Text(detail['size_code'])),
                      DataCell(Text(detail['purchase_rate'].toString())),
                      DataCell(Text(detail['selling_rate'].toString())),
                      DataCell(Text(detail['roll_quantity'].toString())),
                      DataCell(
                        IconButton(
                          icon: const Icon(Icons.delete, color: Colors.red),
                          onPressed: () => removeProductDetail(
                              productDetails.indexOf(detail)),
                        ),
                      ),
                    ]);
                  }).toList(),
                ),
              ),
            ),
            ElevatedButton(
              onPressed: confirmEditedProducts,
              child: const Text("OK"),
            ),
          ],
        ),
      ),
    );
  }
}
