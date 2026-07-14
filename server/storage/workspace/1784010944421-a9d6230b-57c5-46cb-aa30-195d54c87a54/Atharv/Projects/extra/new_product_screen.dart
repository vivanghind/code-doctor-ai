// ignore_for_file: library_private_types_in_public_api

import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:flutter/material.dart';
import 'package:mainapp/constants/api.dart';
import 'package:mainapp/screens/ViewProductScreen.dart';
import 'package:mainapp/utils/device_info.dart';
import '../mainapp/lib/models/product_model.dart';
import '../mainapp/lib/services/api_service.dart';
import '../mainapp/lib/services/database_service.dart';

class NewProductScreen extends StatefulWidget {
  final String token;
  final String userId;

  const NewProductScreen(
      {super.key, required this.token, required this.userId});

  @override
  _NewProductScreenState createState() => _NewProductScreenState();
}

class _NewProductScreenState extends State<NewProductScreen> {
  List<Company> companies = [];
  List<Category> categories = [];
  List<Subcategory> subcategories = [];
  List<Map<String, dynamic>> colors = [];
  List<Map<String, dynamic>> sizes = [];
  List<Map<String, dynamic>> productDetails = [];

  Company? selectedCompany;
  Category? selectedCategory;
  Subcategory? selectedSubcategory;
  String? selectedColor;
  String? selectedSize;
  String? deviceId;

  bool isLoading = false;

  late final TextEditingController productNameController;
  final Map<int, TextEditingController> purchaseRateControllers = {};
  final Map<int, TextEditingController> sellingRateControllers = {};
  final Map<int, TextEditingController> rollQuantityControllers = {};

  @override
  void initState() {
    super.initState();
    productNameController = TextEditingController();
    _initializeScreen();
  }

  Future<void> _initializeScreen() async {
    setState(() => isLoading = true);
    deviceId = await DeviceInfo.getDeviceId();
    await fetchCompanies();

    // ✅ Fetch stored product details if they exist
    List<Map<String, dynamic>> storedDetails =
        await DatabaseService.instance.fetchProductDetailsByNo(widget.token);

    if (storedDetails.isNotEmpty) {
      setState(() {
        productDetails = storedDetails;
        _initializeControllers();
      });
    }

    setState(() => isLoading = false);
  }

  void _initializeControllers() {
    for (int i = 0; i < productDetails.length; i++) {
      purchaseRateControllers[i] =
          TextEditingController(text: productDetails[i]['purchase_rate']);
      sellingRateControllers[i] =
          TextEditingController(text: productDetails[i]['selling_rate']);
      rollQuantityControllers[i] =
          TextEditingController(text: productDetails[i]['roll_quantity']);
    }
  }

  Future<void> fetchCompanies() async {
    if (deviceId == null) return;
    var response = await ApiService.fetchCompanies(widget.userId, deviceId!);
    if (response != null && response.isNotEmpty) {
      companies = response.map((c) => Company.fromJson(c)).toList();
      setState(() {});
    }
  }

  Future<void> fetchCategories() async {
    if (selectedCompany == null || deviceId == null) return;
    var response = await ApiService.fetchCategories(
        deviceId!, selectedCompany!.id.toString());
    if (response != null) {
      categories = response.map((c) => Category.fromJson(c)).toList();
      setState(() {});
    }
  }

  Future<void> fetchSubcategories() async {
    if (selectedCategory == null || selectedCompany == null || deviceId == null)
      return;
    var response = await ApiService.fetchSubcategories(
      deviceId!,
      widget.userId,
      selectedCategory!.id.toString(),
      selectedCompany!.id.toString(),
    );
    if (response != null) {
      subcategories = response;
      setState(() {});
    }
  }

  Future<void> fetchSizes() async {
    var response = await ApiService.fetchSizes(widget.userId, deviceId!);
    if (response != null) {
      sizes = response.take(10).toList();
      setState(() {});
    }
  }

  Future<void> fetchColors() async {
    var response = await ApiService.fetchColors(widget.userId, deviceId!);
    if (response != null) {
      colors = response;
      setState(() {});
    }
  }

  bool isProductSaved = false;
  void addProductDetails() async {
    if (selectedColor != null && selectedSize != null) {
      int index = productDetails.length;

      productDetails.add({
        'product_name': productNameController.text,
        'color_code': selectedColor,
        'size_code': selectedSize,
        'purchase_rate': '',
        'selling_rate': '',
        'roll_quantity': '',
      });

      purchaseRateControllers[index] = TextEditingController();
      sellingRateControllers[index] = TextEditingController();
      rollQuantityControllers[index] = TextEditingController();

      setState(() {
        selectedColor = null;
        selectedSize = null;
      });
    }
  }

  void deleteProductDetail(int index) {
    setState(() {
      productDetails.removeAt(index);
      purchaseRateControllers.remove(index);
      sellingRateControllers.remove(index);
      rollQuantityControllers.remove(index);
    });
  }

  Future<void> processAndNavigate() async {
    for (int i = 0; i < productDetails.length; i++) {
      productDetails[i]['purchase_rate'] =
          purchaseRateControllers[i]?.text.isNotEmpty == true
              ? purchaseRateControllers[i]!.text
              : "0";

      productDetails[i]['selling_rate'] =
          sellingRateControllers[i]?.text.isNotEmpty == true
              ? sellingRateControllers[i]!.text
              : "0";

      productDetails[i]['roll_quantity'] =
          rollQuantityControllers[i]?.text.isNotEmpty == true
              ? rollQuantityControllers[i]!.text
              : "0";

      print(
          "📝 Storing PR: ${productDetails[i]['purchase_rate']}, SR: ${productDetails[i]['selling_rate']}, Roll: ${productDetails[i]['roll_quantity']}");

      // ✅ Update SQLite before API call
      await DatabaseService.instance.updateProductDetailsValue(
        productNo: widget.token,
        colorId: getColorId(productDetails[i]['color_code']).toString(),
        sizeId: getSizeId(productDetails[i]['size_code']).toString(),
        purchaseRate: productDetails[i]['purchase_rate'],
        sellingRate: productDetails[i]['selling_rate'],
        rollQuantity: productDetails[i]['roll_quantity'],
      );
    }

    // ✅ Check data before sending
    print("✅ Updated productDetails before API: ${jsonEncode(productDetails)}");

    // ✅ Save to API with `is_confirm = 0`
    // await sendDataToAPI(isConfirm: 0);

    // ✅ Navigate to ViewProductScreen
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => ViewProductScreen(
          token: widget.token,
          userId: widget.userId,
        ),
      ),
    );
  }

  Future<void> sendDataToAPI({required int isConfirm}) async {
    // ✅ Update productDetails with latest input values
    for (int i = 0; i < productDetails.length; i++) {
      productDetails[i]['purchase_rate'] =
          purchaseRateControllers[i]?.text.isNotEmpty == true
              ? purchaseRateControllers[i]!.text
              : "0";

      productDetails[i]['selling_rate'] =
          sellingRateControllers[i]?.text.isNotEmpty == true
              ? sellingRateControllers[i]!.text
              : "0";

      productDetails[i]['roll_quantity'] =
          rollQuantityControllers[i]?.text.isNotEmpty == true
              ? rollQuantityControllers[i]!.text
              : "0";
    }
    bool success = await insertNewProductToAPI(
      isConfirm: isConfirm,
      userId: widget.userId,
      deviceId: deviceId ?? "",
      locationId: selectedCompany?.id.toString() ?? "",
      categoryId: selectedCategory?.id.toString() ?? "",
      subcategoryId: selectedSubcategory?.id.toString() ?? "",
    );
    if (success) {
      print("✅ Data successfully sent to API.");

      if (isConfirm == 1) {
        // ✅ Update `is_confirm` in SQLite
        await DatabaseService.instance.updateProductDetails(
          productNo: widget.token,
          isConfirm: true,
        );

        // ✅ Delete temporary stored data
        await DatabaseService.instance.deleteProductSo(widget.token);
        await DatabaseService.instance.deleteProductDetails(widget.token);

        // ✅ Clear UI selections
        setState(() {
          productDetails.clear();
          selectedCompany = null;
          categories.clear();
          subcategories.clear();
          selectedCategory = null;
          selectedSubcategory = null;
          productNameController.clear();
          selectedColor = null;
          selectedSize = null;
        });

        print("✅ Data Table & SQLite Cleared Successfully!");
      }
    } else {
      print("❌ API request failed.");
    }
  }

  Future<bool> insertNewProductToAPI({
    required int isConfirm,
    required String userId,
    required String deviceId,
    required String locationId,
    required String categoryId,
    required String subcategoryId,
  }) async {
    try {
      // ✅ Fetch stored product details from SQLite
      List<Map<String, dynamic>> storedDetails =
          await DatabaseService.instance.fetchProductDetailsByNo(widget.token);

      // ✅ Ensure PR, SR, and Roll Quantity are included
      final payload = {
        "user_id": userId,
        "device_id": deviceId,
        "size_name":
            storedDetails.isNotEmpty ? storedDetails[0]['size_code'] : "",
        "is_confirm": isConfirm,
        "product_token_number": widget.token,
        "location_id": locationId,
        "category_id": categoryId,
        "subcategory_id": subcategoryId,
        "product_name": storedDetails.isNotEmpty
            ? storedDetails[0]['product_name'] ?? "Unnamed Product"
            : "Unnamed Product",
        "colors": storedDetails.map((detail) {
          return {
            "color_id": getColorId(detail['color_code']), // ✅ Get Color ID
            "color_code": detail['color_code'],
            "size_id": getSizeId(detail['size_code']), // ✅ Get Size ID
            "size_code": detail['size_code'],
            "purchase_rate": int.tryParse(detail['purchase_rate'] ?? "0") ?? 0,
            "selling_rate": int.tryParse(detail['selling_rate'] ?? "0") ?? 0,
            "number_of_rolls":
                int.tryParse(detail['roll_quantity'] ?? "0") ?? 0,
          };
        }).toList(),
      };

      print("🔹 Sending Payload: ${jsonEncode(payload)}");

      var response = await http.post(
        Uri.parse(apis.productInsert),
        body: jsonEncode(payload),
        headers: {"Content-Type": "application/json"},
      );

      print("🔹 Insert Product Response Code: ${response.statusCode}");
      print("🔹 Insert Product Response Body: ${response.body}");

      if (response.statusCode == 200 || response.statusCode == 201) {
        final data = jsonDecode(response.body);
        if (data['message'] == "Product inserted successfully") {
          print("✅ Product successfully inserted!");
          return true;
        }
      }

      print("❌ API request failed.");
      return false;
    } catch (e) {
      print("❌ Error inserting product: $e");
      return false;
    }
  }

  /// **🔹 Helper Function to Get Color ID**
  int getColorId(String colorCode) {
    // You need a function that maps color names to their corresponding IDs.
    var color =
        colors.firstWhere((c) => c['name'] == colorCode, orElse: () => {});
    return color.isNotEmpty ? color['id'] : 0;
  }

  /// **🔹 Helper Function to Get Size ID**
  int getSizeId(String sizeCode) {
    var size = sizes.firstWhere((s) => s['name'] == sizeCode, orElse: () => {});
    return size.isNotEmpty ? size['id'] : 0;
  }

  void showAddColorDialog() {
    TextEditingController colorController = TextEditingController();

    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: const Text("Add New Color"),
          content: TextField(
            controller: colorController,
            decoration: const InputDecoration(labelText: "Enter Color Name"),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text("Cancel"),
            ),
            ElevatedButton(
              onPressed: () async {
                String newColor = colorController.text.trim();
                if (newColor.isNotEmpty) {
                  await addNewColor(newColor);
                  Navigator.pop(context); // Close the dialog after adding
                }
              },
              child: const Text("Add"),
            ),
          ],
        );
      },
    );
  }

  /// **🔹 API Call to Add New Color**
  Future<void> addNewColor(String colorName) async {
    final payload = {
      "user_id": widget.userId,
      "device_id": deviceId ?? "",
      "color_name": colorName,
    };

    try {
      var response = await http.post(
        Uri.parse("https://latasha.reyank.in/api/ap_i_color_crete_so"),
        body: jsonEncode(payload),
        headers: {"Content-Type": "application/json"},
      );

      final data = jsonDecode(response.body);

      if (response.statusCode == 200 && data["status"] == true) {
        int newColorId = data["color_id"];
        String newColorName = colorName;

        setState(() {
          colors.add({"id": newColorId, "name": newColorName});
        });

        print("✅ New Color Added: $newColorName (ID: $newColorId)");
      } else {
        print("❌ Failed to add color: ${data['message']}");
      }
    } catch (e) {
      print("❌ Error adding color: $e");
    }
  }

  void showAddSizeDialog() {
    TextEditingController sizeController = TextEditingController();

    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: const Text("Add New Size"),
          content: TextField(
            controller: sizeController,
            decoration: const InputDecoration(labelText: "Enter Size Name"),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text("Cancel"),
            ),
            ElevatedButton(
              onPressed: () async {
                String newSize = sizeController.text.trim();
                if (newSize.isNotEmpty) {
                  await addNewSize(newSize);
                  Navigator.pop(context); // Close the dialog after adding
                }
              },
              child: const Text("Add"),
            ),
          ],
        );
      },
    );
  }

  /// **🔹 API Call to Add New Size**
  Future<void> addNewSize(String sizeName) async {
    final payload = {
      "user_id": widget.userId,
      "device_id": deviceId ?? "",
      "size_name": sizeName,
    };

    try {
      var response = await http.post(
        Uri.parse("https://latasha.reyank.in/api/ap_i_size_crete_so"),
        body: jsonEncode(payload),
        headers: {"Content-Type": "application/json"},
      );

      final data = jsonDecode(response.body);

      if (response.statusCode == 200 && data["status"] == true) {
        int newSizeId = data["size_id"];
        String newSizeName = sizeName;

        setState(() {
          sizes.add({"id": newSizeId, "name": newSizeName});
        });

        print("✅ New Size Added: $newSizeName (ID: $newSizeId)");
      } else {
        print("❌ Failed to add size: ${data['message']}");
      }
    } catch (e) {
      print("❌ Error adding size: $e");
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text("New Product - Token: ${widget.token}")),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            DropdownButtonFormField<Company>(
              value: selectedCompany,
              hint: const Text("Select Company"),
              items: companies.map((company) {
                return DropdownMenuItem(
                    value: company, child: Text(company.name));
              }).toList(),
              onChanged: (value) {
                selectedCompany = value;
                categories.clear();
                subcategories.clear();
                selectedCategory = null;
                selectedSubcategory = null;
                productNameController.clear();
                selectedColor = null;
                selectedSize = null;
                productDetails.clear();
                fetchCategories();
                setState(() {});
              },
            ),
            const SizedBox(height: 16),
            if (selectedCompany != null && categories.isNotEmpty)
              DropdownButtonFormField<Category>(
                value: selectedCategory,
                hint: const Text("Select Category"),
                items: categories.map((category) {
                  return DropdownMenuItem(
                      value: category, child: Text(category.name));
                }).toList(),
                onChanged: (value) {
                  selectedCategory = value;
                  subcategories.clear();
                  selectedSubcategory = null;
                  productNameController.clear();
                  selectedColor = null;
                  selectedSize = null;
                  productDetails.clear();
                  fetchSubcategories();
                  setState(() {});
                },
              ),
            const SizedBox(height: 16),
            if (selectedCategory != null && subcategories.isNotEmpty)
              DropdownButtonFormField<Subcategory>(
                value: selectedSubcategory,
                hint: const Text("Select Subcategory"),
                items: subcategories.map((subcategory) {
                  return DropdownMenuItem(
                      value: subcategory, child: Text(subcategory.name));
                }).toList(),
                onChanged: (value) {
                  selectedSubcategory = value;
                  // fetchColors();
                  setState(() {});
                },
              ),
            const SizedBox(height: 16),
            if (selectedSubcategory != null)
              TextField(
                controller: productNameController,
                decoration:
                    const InputDecoration(labelText: "Enter Product Name"),
                onChanged: (value) {
                  fetchColors();
                },
              ),
            const SizedBox(height: 16),
            // Color Chips with (+) Button
            if (productNameController.text.isNotEmpty && colors.isNotEmpty)
              Wrap(
                spacing: 8,
                children: [
                  ...colors.map((color) {
                    return ChoiceChip(
                      label: Text(color['name'].toString()),
                      selected: selectedColor == color['name'],
                      onSelected: (selected) {
                        setState(() {
                          selectedColor = color['name'];
                          fetchSizes();
                        });
                      },
                    );
                  }),
                  GestureDetector(
                    onTap: showAddColorDialog,
                    child: Chip(
                      label: const Icon(Icons.add, color: Colors.white),
                      backgroundColor: Colors.blue,
                    ),
                  ),
                ],
              ),
            const SizedBox(height: 16),
// Size Chips with (+) Button
            if (selectedColor != null && sizes.isNotEmpty)
              Wrap(
                spacing: 8,
                children: [
                  ...sizes.map((size) {
                    return ChoiceChip(
                      label: Text(size['name'].toString()),
                      selected: selectedSize == size['name'],
                      onSelected: (selected) {
                        setState(() {
                          selectedSize = size['name'];
                          addProductDetails();
                        });
                      },
                    );
                  }),
                  GestureDetector(
                    onTap: showAddSizeDialog,
                    child: Chip(
                      label: const Icon(Icons.add, color: Colors.white),
                      backgroundColor: Colors.blue,
                    ),
                  ),
                ],
              ),
            const SizedBox(height: 16),

            // ✅ Product Details Table
            if (productDetails.isNotEmpty)
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: DataTable(
                  columnSpacing: 15,
                  horizontalMargin: 0,
                  headingRowHeight: 28,
                  headingRowColor: WidgetStateColor.resolveWith(
                      (states) => Colors.blueGrey.shade100),
                  columns: const [
                    DataColumn(label: Text("Color")),
                    DataColumn(label: Text("Size")),
                    DataColumn(label: Text("Purchase Rate")),
                    DataColumn(label: Text("Selling Rate")),
                    DataColumn(label: Text("Roll Qty")),
                    DataColumn(label: Text("Actions")),
                  ],
                  rows: List.generate(productDetails.length, (index) {
                    return DataRow(cells: [
                      DataCell(Text(productDetails[index]['color_code'])),
                      DataCell(Text(productDetails[index]['size_code'])),
                      DataCell(TextField(
                        controller: purchaseRateControllers[index],
                        keyboardType: TextInputType.number,
                      )),
                      DataCell(TextField(
                        controller: sellingRateControllers[index],
                        keyboardType: TextInputType.number,
                      )),
                      DataCell(TextField(
                        controller: rollQuantityControllers[index],
                        keyboardType: TextInputType.number,
                      )),
                      DataCell(IconButton(
                          icon: const Icon(Icons.delete),
                          onPressed: () => deleteProductDetail(index))),
                    ]);
                  }),
                ),
              ),

            const SizedBox(height: 20),

            // ✅ Process Button (Replaces OK)
            ElevatedButton(
              onPressed: processAndNavigate,
              child: const Text("Process"),
            ),
          ],
        ),
      ),
    );
  }
}
