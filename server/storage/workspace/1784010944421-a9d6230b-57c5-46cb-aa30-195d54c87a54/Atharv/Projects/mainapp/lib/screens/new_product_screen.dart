import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:mainapp/constants/api.dart';
import 'package:mainapp/screens/ViewProductScreen.dart';
import 'package:mainapp/utils/device_info.dart';
import '../models/product_model.dart';
import '../services/api_service.dart';
import '../services/database_service.dart';

class NewProductScreen extends StatefulWidget {
  final String token;
  final String userId;

  const NewProductScreen({
    super.key,
    required this.token,
    required this.userId,
  });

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
  String? selectedProductNo; // ✅ Store Selected Product Number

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
    try {
      deviceId = await DeviceInfo.getDeviceId();
      await fetchCompanies();
      final storedDetails =
          await DatabaseService.instance.fetchProductDetailsByNo(widget.token);
      if (storedDetails.isNotEmpty) {
        setState(() {
          productDetails = storedDetails;
        });
        print("Loaded stored product details from SQLite.");
      }
    } catch (e) {
      print("Error initializing screen: $e");
    } finally {
      setState(() => isLoading = false);
    }
  }

  Future<void> fetchCompanies() async {
    if (deviceId == null) return;
    try {
      final response =
          await ApiService.fetchCompanies(widget.userId, deviceId!);
      if (response != null && response.isNotEmpty) {
        setState(() {
          companies = response.map((c) => Company.fromJson(c)).toList();
        });
      }
    } catch (e) {
      print("Error fetching companies: $e");
    }
  }

  Future<void> fetchCategories() async {
    if (selectedCompany == null || deviceId == null) return;
    try {
      final response = await ApiService.fetchCategories(
          deviceId!, selectedCompany!.id.toString());
      if (response != null) {
        setState(() {
          categories = response.map((c) => Category.fromJson(c)).toList();
        });
      }
    } catch (e) {
      print("Error fetching categories: $e");
    }
  }

  Future<void> fetchSubcategories() async {
    if (selectedCategory == null ||
        selectedCompany == null ||
        deviceId == null) {
      return;
    }
    try {
      final response = await ApiService.fetchSubcategories(
        deviceId!,
        widget.userId,
        selectedCategory!.id.toString(),
        selectedCompany!.id.toString(),
      );
      if (response != null) {
        setState(() {
          subcategories = response;
        });
      }
    } catch (e) {
      print("Error fetching subcategories: $e");
    }
  }

  Future<void> fetchSizes() async {
    try {
      final response = await ApiService.fetchSizes(widget.userId, deviceId!);
      if (response != null) {
        setState(() {
          sizes = response.take(10).toList();
        });
      }
    } catch (e) {
      print("Error fetching sizes: $e");
    }
  }

  Future<void> fetchColors() async {
    try {
      final response = await ApiService.fetchColors(widget.userId, deviceId!);
      if (response != null) {
        setState(() {
          colors = response;
        });
      }
    } catch (e) {
      print("Error fetching colors: $e");
    }
  }

  void addProductDetails() async {
    if (selectedColor != null && selectedSize != null) {
      final index = productDetails.length;

      // ✅ Get Correct IDs
      int colorId = getColorId(selectedColor!);
      int sizeId = getSizeId(selectedSize!);

      print("🛠️ Adding Product Detail at Index [$index]");
      print("🔹 Color: $selectedColor (ID: $colorId)");
      print("🔹 Size: $selectedSize (ID: $sizeId)");

      productDetails.add({
        'product_name': productNameController.text,
        'color_id': colorId, // ✅ Store ID
        'color_code': selectedColor,
        'size_id': sizeId, // ✅ Store ID
        'size_code': selectedSize,
        'purchase_rate': '',
        'selling_rate': '',
        'roll_quantity': '',
      });

      await DatabaseService.instance.insertProductDetailsSo(
        productNo: widget.token,
        colorId: colorId.toString(),
        colorCode: selectedColor!,
        sizeId: sizeId.toString(),
        sizeCode: selectedSize!,
        purchaseRate: '',
        sellingRate: '',
        rollQuantity: '',
        isConfirm: false,
      );

      purchaseRateControllers[index] = TextEditingController();
      sellingRateControllers[index] = TextEditingController();
      rollQuantityControllers[index] = TextEditingController();

      setState(() {
        selectedColor = null;
        selectedSize = null;
      });

      print("✅ Added Product Detail Successfully!");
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

  void updateProductDetails(int index, String field, String value) {
    setState(() {
      productDetails[index][field] = value;
    });
  }

  Future<void> sendDataToAPI({required int isConfirm}) async {
    try {
      for (int i = 0; i < productDetails.length; i++) {
        productDetails[i]['purchase_rate'] =
            purchaseRateControllers[i]!.text.isNotEmpty
                ? purchaseRateControllers[i]!.text
                : "0";
        productDetails[i]['selling_rate'] =
            sellingRateControllers[i]!.text.isNotEmpty
                ? sellingRateControllers[i]!.text
                : "0";
        productDetails[i]['roll_quantity'] =
            rollQuantityControllers[i]!.text.isNotEmpty
                ? rollQuantityControllers[i]!.text
                : "0";
      }

      final success = await insertNewProductToAPI(
        isConfirm: isConfirm,
        userId: widget.userId,
        deviceId: deviceId ?? "",
        locationId: selectedCompany?.id.toString() ?? "",
        categoryId: selectedCategory?.id.toString() ?? "",
        subcategoryId: selectedSubcategory?.id.toString() ?? "",
      );

      if (success) {
        print("Data successfully sent to API.");

        if (isConfirm == 1) {
          await DatabaseService.instance.updateProductDetails(
            productNo: widget.token,
            isConfirm: true,
          );

          await DatabaseService.instance.deleteProductSo(widget.token);
          await DatabaseService.instance.deleteProductDetails(widget.token);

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

          print("Data Table & SQLite Cleared Successfully!");
        }
      } else {
        print("API request failed.");
      }
    } catch (e) {
      print("Error sending data to API: $e");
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
      final storedDetails =
          await DatabaseService.instance.fetchProductDetailsByNo(widget.token);
      print("Stored Details: $storedDetails");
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
        "product_name":
            storedDetails.isNotEmpty && storedDetails[0]['product_name'] != null
                ? storedDetails[0]['product_name']
                : "Unnamed Product",
        "colors": storedDetails.map((detail) {
          return {
            "color_id": getColorId(detail['color_code']),
            "color_code": detail['color_code'],
            "size_id": getSizeId(detail['size_code']),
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
        }).toList(),
      };

      print("Sending Payload: ${jsonEncode(payload)}");

      final response = await http.post(
        Uri.parse(apis.productInsert),
        body: jsonEncode(payload),
        headers: {"Content-Type": "application/json"},
      );

      print("Insert Product Response Code: ${response.statusCode}");
      print("Insert Product Response Body: ${response.body}");

      if (response.statusCode == 200 || response.statusCode == 201) {
        final data = jsonDecode(response.body);
        if (data['message'] == "Product inserted successfully") {
          print("Product successfully inserted!");
          return true;
        }
      }

      print("API request failed.");
      return false;
    } catch (e) {
      print("Error inserting product: $e");
      return false;
    }
  }

  int getColorId(String colorCode) {
    var color =
        colors.firstWhere((c) => c['name'] == colorCode, orElse: () => {});
    return color.isNotEmpty ? color['id'] : 0;
  }

  int getSizeId(String sizeCode) {
    var size = sizes.firstWhere((s) => s['name'] == sizeCode, orElse: () => {});
    return size.isNotEmpty ? size['id'] : 0;
  }

  void showAddColorDialog() {
    final colorController = TextEditingController();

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
                final newColor = colorController.text.trim();
                if (newColor.isNotEmpty) {
                  await addNewColor(newColor);
                  Navigator.pop(context);
                }
              },
              child: const Text("Add"),
            ),
          ],
        );
      },
    );
  }

  Future<void> addNewColor(String colorName) async {
    try {
      final payload = {
        "user_id": widget.userId,
        "device_id": deviceId ?? "",
        "color_name": colorName,
      };

      final response = await http.post(
        Uri.parse("https://latasha.reyank.in/api/ap_i_color_crete_so"),
        body: jsonEncode(payload),
        headers: {"Content-Type": "application/json"},
      );

      final data = jsonDecode(response.body);

      if (response.statusCode == 200 && data["status"] == true) {
        final newColorId = data["color_id"];
        final newColorName = colorName;

        setState(() {
          colors.add({"id": newColorId, "name": newColorName});
        });

        print("New Color Added: $newColorName (ID: $newColorId)");
      } else {
        print("Failed to add color: ${data['message']}");
      }
    } catch (e) {
      print("Error adding color: $e");
    }
  }

  void showAddSizeDialog() {
    final sizeController = TextEditingController();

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
                final newSize = sizeController.text.trim();
                if (newSize.isNotEmpty) {
                  await addNewSize(newSize);
                  Navigator.pop(context);
                }
              },
              child: const Text("Add"),
            ),
          ],
        );
      },
    );
  }

  Future<void> addNewSize(String sizeName) async {
    try {
      final payload = {
        "user_id": widget.userId,
        "device_id": deviceId ?? "",
        "size_name": sizeName,
      };

      final response = await http.post(
        Uri.parse("https://latasha.reyank.in/api/ap_i_size_crete_so"),
        body: jsonEncode(payload),
        headers: {"Content-Type": "application/json"},
      );

      final data = jsonDecode(response.body);

      if (response.statusCode == 200 && data["status"] == true) {
        final newSizeId = data["size_id"];
        final newSizeName = sizeName;

        setState(() {
          sizes.add({"id": newSizeId, "name": newSizeName});
        });

        print("New Size Added: $newSizeName (ID: $newSizeId)");
      } else {
        print("Failed to add size: ${data['message']}");
      }
    } catch (e) {
      print("Error adding size: $e");
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text("New Product - Token: ${widget.token}")),
      body: isLoading
          ? const Center(child: CircularProgressIndicator())
          : SingleChildScrollView(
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
                      setState(() {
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
                      });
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
                        setState(() {
                          selectedCategory = value;
                          subcategories.clear();
                          selectedSubcategory = null;
                          productNameController.clear();
                          selectedColor = null;
                          selectedSize = null;
                          productDetails.clear();
                          fetchSubcategories();
                        });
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
                        setState(() {
                          selectedSubcategory = value;
                        });
                      },
                    ),
                  const SizedBox(height: 16),
                  if (selectedSubcategory != null)
                    TextField(
                      controller: productNameController,
                      decoration: const InputDecoration(
                          labelText: "Enter Product Name"),
                      onChanged: (value) async {
                        // ✅ Ensure `selectedProductNo` is not null
                        await DatabaseService.instance.updateProductName(
                          productNo: widget.token, // ✅ Pass Product No
                          productName: value, // ✅ Save Entered Product Name
                        );
                        fetchColors(); // ✅ Fetch colors after updating product name
                      },
                    ),
                  const SizedBox(height: 16),
                  if (productNameController.text.isNotEmpty &&
                      colors.isNotEmpty)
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
                        rows: productDetails.map((detail) {
                          final index = productDetails.indexOf(detail);
                          return DataRow(cells: [
                            DataCell(Text(detail['color_code'])),
                            DataCell(Text(detail['size_code'])),
                            DataCell(TextField(
                              controller: purchaseRateControllers[index],
                              keyboardType: TextInputType.number,
                              onChanged: (value) async {
                                productDetails[index]['purchase_rate'] =
                                    value.isNotEmpty ? value : "0";

                                // ✅ Update SQLite immediately
                                await DatabaseService.instance
                                    .updateProductDetailsValue(
                                  productNo: widget.token,
                                  colorId: productDetails[index]['color_id']
                                      .toString(),
                                  sizeId: productDetails[index]['size_id']
                                      .toString(),
                                  purchaseRate: value.isNotEmpty ? value : "0",
                                  sellingRate: productDetails[index]
                                          ['selling_rate']
                                      .toString(),
                                  rollQuantity: productDetails[index]
                                          ['roll_quantity']
                                      .toString(),
                                );

                                print(
                                    "✅ Updated SQLite: PR=$value, SR=${productDetails[index]['selling_rate']}, Roll=${productDetails[index]['roll_quantity']}");
                              },
                            )),
                            DataCell(TextField(
                              controller: sellingRateControllers[index],
                              keyboardType: TextInputType.number,
                              onChanged: (value) async {
                                productDetails[index]['selling_rate'] =
                                    value.isNotEmpty ? value : "0";

                                // ✅ Update SQLite immediately
                                await DatabaseService.instance
                                    .updateProductDetailsValue(
                                  productNo: widget.token,
                                  colorId: productDetails[index]['color_id']
                                      .toString(),
                                  sizeId: productDetails[index]['size_id']
                                      .toString(),
                                  purchaseRate: productDetails[index]
                                          ['purchase_rate']
                                      .toString(),
                                  sellingRate: value.isNotEmpty ? value : "0",
                                  rollQuantity: productDetails[index]
                                          ['roll_quantity']
                                      .toString(),
                                );

                                print(
                                    "✅ Updated SQLite: PR=${productDetails[index]['purchase_rate']}, SR=$value, Roll=${productDetails[index]['roll_quantity']}");
                              },
                            )),
                            DataCell(TextField(
                              controller: rollQuantityControllers[index],
                              keyboardType: TextInputType.number,
                              onChanged: (value) async {
                                productDetails[index]['roll_quantity'] =
                                    value.isNotEmpty ? value : "0";

                                // ✅ Update SQLite immediately
                                await DatabaseService.instance
                                    .updateProductDetailsValue(
                                  productNo: widget.token,
                                  colorId: productDetails[index]['color_id']
                                      .toString(),
                                  sizeId: productDetails[index]['size_id']
                                      .toString(),
                                  purchaseRate: productDetails[index]
                                          ['purchase_rate']
                                      .toString(),
                                  sellingRate: productDetails[index]
                                          ['selling_rate']
                                      .toString(),
                                  rollQuantity: value.isNotEmpty ? value : "0",
                                );

                                print(
                                    "✅ Updated SQLite: PR=${productDetails[index]['purchase_rate']}, SR=${productDetails[index]['selling_rate']}, Roll=$value");
                              },
                            )),
                            DataCell(IconButton(
                                icon: Icon(Icons.delete),
                                onPressed: () => deleteProductDetail(
                                    productDetails.indexOf(detail)))),
                          ]);
                        }).toList(),
                      ),
                    ),
                  const SizedBox(height: 20),
                  ElevatedButton(
                    onPressed: () async {
                      await sendDataToAPI(
                          isConfirm: 0); // Save as temporary (is_confirm = 0)
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => ViewProductScreen(
                            token: widget.token,
                            userId: widget.userId,
                          ),
                        ),
                      );
                    },
                    child: const Text("Process"),
                  ),
                ],
              ),
            ),
    );
  }
}
