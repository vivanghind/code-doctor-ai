import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import 'package:newbillingapp/views/home_screen.dart';
import 'package:newbillingapp/views/new_dashboard.dart';

import '../config/app_config.dart';
import '../database/db_helper.dart';
import '../utils/device_info.dart';
import 'package:http/http.dart' as http;

class OrderController extends GetxController {
  final TextEditingController customerNameController = TextEditingController();
  final TextEditingController mobileNumberController = TextEditingController();
  final TextEditingController businessNameController = TextEditingController();

  final List<String> sizes = ["Small", "Medium", "Large", "X-Large"];
  final List<String> colors = ["Red", "Blue", "Green", "Black", "White"];

  var customers = <Customer>[].obs;
  RxBool isLoading = false.obs;
  RxString selectedCustomer = "".obs;
  RxString selectedCustomerId = "".obs;
  RxString selectedProduct = "".obs;

  RxString orderDate = "".obs;
  RxString orderNumber = "".obs;

  RxList<ProductEntry> productEntries = <ProductEntry>[].obs;
  RxList<Customer> customerSuggestions = <Customer>[].obs;
  RxList<Product> productSuggestions = <Product>[].obs;
  RxList<String> availableColors = <String>[].obs;
  RxString selectedColor = "".obs;
  RxList<String> availableSizes = <String>[].obs;
  RxString selectedSize = "".obs;
  RxMap<String, List<String>> colorToSizeMapping = <String, List<String>>{}.obs;

  @override
  void onInit() {
    super.onInit();
   // generateBillNo();
    // _generateOrderNumber();
    _setCurrentDate();
   // addProductEntry();
  }
  removeEmptyProductEntries() {
    productEntries.removeWhere((product) =>
    product.nameController.text.trim().isEmpty &&
        product.selectedColor.value.isEmpty &&
        product.selectedSize.value.isEmpty

    );
  }
  // Fetch customer suggestions based on input
  Future<void> loadOrderDetails(String orderId) async {

    isLoading.value = true;
    var orderData = await DBHelper.getOrder(orderId);
    print("order data ${orderData}");

    if (orderData != null) {
      var parsedOrder = jsonDecode(orderData["order_data"]);

      // this.orderId.value = orderData["orderNumber"];
      selectedCustomer.value = parsedOrder["customer_name"];
      selectedCustomerId.value =parsedOrder["customer_id"];
      customerNameController.text = parsedOrder["customer_name"];

      productEntries.clear();

      for (var product in parsedOrder["products"]) {
        ProductEntry entry = ProductEntry();
        entry.nameController.text = product["name"];
        entry.id = product["product_id"];
        entry.discountController.text = product["discount"];
        entry.quantityController.text = product["quantity"];
        entry.rateController.text = product["rate"];
        entry.selectedSize.value = product['size'];
        entry.selectedColor.value = product['color'];
        entry.selectedColorId.value = product['color_id'];
        entry.selectedSizeId.value = product['size_id'];

        entry.availableSizesIds.assignAll(List<String>.from(product['sizesid'] ?? []));
        entry.availableSizes.assignAll(List<String>.from(product['sizes'] ?? []));

        // Ensure colors are treated as a list
        entry.availableColors.assignAll((product['colors'] is List)
            ? List<String>.from(product['colors'])
            : [product['colors'].toString()]);

        entry.availableColorsIds.assignAll((product['colorsid'] is List)
            ? List<String>.from(product['colorsid'])
            : [product['colorsid'].toString()]);

        productEntries.add(entry);
      }
    }
    isLoading.value = false;
    addProductEntry();
  }
  Future<void> fetchCustomerSuggestions(String query) async {
    print("my query $query");
    if (query.isEmpty) {
      customerSuggestions.clear();
      return;
    }
    var userData = await DBHelper.getUser();


    final response = await http.post(
      Uri.parse('${AppConfig.baseUrl}/ap_customer_search_so'),
      body: {"data": query, "user_id": userData!['id'].toString()},
    );

    if (response.statusCode == 200) {
      var data = json.decode(response.body)['customers'];
      print("my response ${data}");
      List<Customer> customers = [];

      for (var customerData in data) {
        customers.add(Customer(
          name: customerData['name']??"",
          mobileNumber: customerData['mobile']??"",
          businessName: customerData['supplier_business_name']??"",
          id: customerData['id'].toString()??"",
        ));
      }

      customerSuggestions.assignAll(customers);
    } else {
      Get.snackbar('Error', 'Failed to load suggestions');
    }

  }
  Future<void> fetchProductSuggestions(String query) async {
    print("my query $query");
    if (query.isEmpty) {
      productSuggestions.clear();
      return;
    }
    var userData = await DBHelper.getUser();


    final response = await http.post(
      Uri.parse('${AppConfig.baseUrl}/ap_product_search_so'),
      body: {"searched_text": query,},
    );

    if (response.statusCode == 200) {
      var data = json.decode(response.body)['products'];
      print("my response ${data}");
      List<Product> customers = [];

      for (var customerData in data) {
        customers.add(Product(
          name: customerData['product_name']??"",
          id: customerData['product_id'].toString()??"",
          description: customerData['product_description'].toString()??"",
        ));
      }

      productSuggestions.assignAll(customers);
    } else {
      Get.snackbar('Error', 'Failed to load suggestions');
    }

  }
  fetchProductColors(String product_id) async {
    final response = await http.post(
      Uri.parse('${AppConfig.baseUrl}/ap_s_product_color_select_so'),
      body: {"product_id": product_id,},
    );
    print("response data ${response.body}");
    var map=jsonDecode(response.body);
    var data=map['colors'];
    return data;



  }
  Future<void> fetchProductDetails(String id, ProductEntry product) async {
    final response = await http.post(
      Uri.parse('${AppConfig.baseUrl}/ap_product_detail_for_search_so'),
      body: {"product_id": id},
    );
    debugPrint("product details ${response.body}",wrapWidth: 1024);

    if (response.statusCode == 200) {
      var data = json.decode(response.body)['product'];
      Map<String, dynamic> sizesMap = data['sizes'];

      // List<String> colors = sizesMap.keys.toList();
      //Map<String, List<String>> colorSizes = {};
      var colors=await fetchProductColors(id);
      List<String> colorCode=[];
      List<String> colorId=[];
      for(var i=0;i<colors.length;i++){
        colorCode.add(colors[i]['color_code']);
        colorId.add(colors[i]['color_id'].toString());
      }
      product.availableColors.assignAll(colorCode);
      product.availableColorsIds.assignAll(colorId);
      //product.selectedColor.value = colorCode.isNotEmpty ? colorCode.first : "";
      //   product.selectedColorId.value = colorId.isNotEmpty ? colorId.first : "";
      /*sizesMap.forEach((color, sizes) {
        colorSizes[color] = List<String>.from(sizes);
      });

      // Update the specific product entry instead of global variables
      product.selectedProduct.value = data['name'];
      product.availableColors.assignAll(colors);
      product.colorToSizeMapping.assignAll(colorSizes);

      product.selectedColor.value = colors.isNotEmpty ? colors.first : "";
      product.availableSizes.assignAll(product.colorToSizeMapping[product.selectedColor.value] ?? []);
      product.selectedSize.value = product.availableSizes.isNotEmpty ? product.availableSizes.first : "";
      print( product.availableSizes);*/
      //print()
    } else {
      Get.snackbar("Error", "Failed to fetch product details");
    }
  }
  Future<void> fetchSizesForColors(String id, ProductEntry product,String color_id) async {
    final response = await http.post(
      Uri.parse('${AppConfig.baseUrl}/ap_s_product_color_select_size_so'),
      body: {"product_id": id,"color_id":color_id},
    );
    debugPrint("product details ${response.body}",wrapWidth: 1024);

    if (response.statusCode == 200) {
      var data = json.decode(response.body)['sizes'];

      // var colors=await fetchProductColors(id);
      List<String> sizeCode=[];
      List<String> sizeId=[];
      for(var i=0;i<data.length;i++){
        sizeCode.add(data[i]['size_value']);
        sizeId.add(data[i]['size_id'].toString());
      }
      product.availableSizes.assignAll(sizeCode);
      product.availableSizesIds.assignAll(sizeId);
      //product.selectedSize.value = sizeCode.isNotEmpty ? sizeCode.first : "";
      // product.selectedSizeId.value = sizeId.isNotEmpty ? sizeId.first : "";
      /*sizesMap.forEach((color, sizes) {
        colorSizes[color] = List<String>.from(sizes);
      });

      // Update the specific product entry instead of global variables
      product.selectedProduct.value = data['name'];
      product.availableColors.assignAll(colors);
      product.colorToSizeMapping.assignAll(colorSizes);

      product.selectedColor.value = colors.isNotEmpty ? colors.first : "";
      product.availableSizes.assignAll(product.colorToSizeMapping[product.selectedColor.value] ?? []);
      product.selectedSize.value = product.availableSizes.isNotEmpty ? product.availableSizes.first : "";
      print( product.availableSizes);*/
      //print()
    } else {
      Get.snackbar("Error", "Failed to fetch product details");
    }
  }

  Future<void> confirmOrder() async {
    var userData = await DBHelper.getUser();
    String deviceId = await DeviceInfo.getDeviceId();

    try {
      // Construct the JSON payload
      Map<String, dynamic> orderData = {
        "orderNumber": orderNumber.value,
        "orderDate": orderDate.value,
        "device_id":deviceId,
        "order_confirmed":"1",
        "user_id":userData!['id'].toString(),
        "customer_id": selectedCustomerId.value,
        "customer_name": selectedCustomer.value,
        "order_count":productEntries.length,
        "products": productEntries.map((product) {
          return {
            "name": product.nameController.text,
            "product_id":product.id,
            "size": product.selectedSize.value,
            "size_id":product.selectedSizeId.value,
            "color_id":product.selectedColorId.value,
            "colors":product.availableColors,
            "colorsid":product.availableColorsIds,
            "sizes":product.availableSizes,
            "sizesid":product.availableSizesIds,
            "color": product.selectedColor.value,
            "discount": product.discountController.text,
            "quantity": product.quantityController.text,
            "rate": product.rateController.text,
          };
        }).toList(),
      };

      // Convert to JSON
      String jsonBody = jsonEncode(orderData);
      await DBHelper.updateOrder(orderNumber.value, jsonBody);
      print("JSON Data: $jsonBody"); // Debugging

      // Send the request
      final response = await http.post(
        Uri.parse("${AppConfig.baseUrl}/ap_customer_order_processor_main_order_confirmed_so"),
        headers: {"Content-Type": "application/json"},
        body: jsonBody,
      );
      print("order confirm response ${response.body}");

      // Handle the response
      if (response.statusCode == 200) {
        Get.offAll(NewDashBoard());
        Get.snackbar("Success", "Order confirmed successfully!");
      } else {
        Get.snackbar("Error", "Failed to confirm order");
      }
    } catch (e) {
      Get.snackbar("Error", "Something went wrong: $e");
    }
  }
  Future<void> processOrder() async {
    var userData = await DBHelper.getUser();
    String deviceId = await DeviceInfo.getDeviceId();
    try {
      // Construct the JSON payload
      Map<String, dynamic> orderData = {
        "orderNumber": orderNumber.value,
        "orderDate": orderDate.value,
        "device_id":deviceId,
        "user_id":userData!['id'].toString(),
        "customer_id": selectedCustomerId.value,
        "customer_name": selectedCustomer.value,
        "order_count":productEntries.length,
        "order_confirmed":"0",
        "products": productEntries.map((product) {
          return {
            "name": product.nameController.text,
            "product_id":product.id,
            "size": product.selectedSize.value,
            "color": product.selectedColor.value,
            "color_id":product.selectedColorId.value,
            "colors":product.availableColors,
            "colorsid":product.availableColorsIds,
            "sizes":product.availableSizes,
            "sizesid":product.availableSizesIds,
            "size_id":product.selectedSizeId.value,
            "discount": product.discountController.text,
            "quantity": product.quantityController.text,
            "rate": product.rateController.text,
          };
        }).toList(),
      };

      // Convert to JSON
      String jsonBody = jsonEncode(orderData);
      await DBHelper.updateOrder(orderNumber.value, jsonBody);
      print("JSON Data: $jsonBody"); // Debugging

      // Send the request
      final response = await http.post(
        Uri.parse("${AppConfig.baseUrl}/ap_customer_order_processor_main_so"),
        headers: {"Content-Type": "application/json"},
        body: jsonBody,
      );
      print("order confirm response ${response.body}");
     // DBHelper.saveOrder(orderNumber.value, jsonBody);

      // Handle the response
      /* if (response.statusCode == 200) {
        Get.snackbar("Success", "Order confirmed successfully!");
      } else {
        Get.snackbar("Error", "Failed to confirm order");
      }*/
    } catch (e) {
      Get.snackbar("Error", "Something went wrong: $e");
    }
  }



  void _generateOrderNumber() {
    orderNumber.value = "${DateTime.now().millisecondsSinceEpoch}";
  }

  void _setCurrentDate() {
    orderDate.value = DateTime.now().toString();
  }

  void addProductEntry() {
    productEntries.add(ProductEntry());
  }

  void duplicateProductEntry(int index) {
    ProductEntry original = productEntries[index];


    productEntries.add(ProductEntry.from(productEntries[index]));
  }


  void deleteProductEntry(int index) {
    if (productEntries.length > 1 && index >= 0 && index < productEntries.length) {
      productEntries.removeAt(index);
    } else {
      Get.snackbar("Warning", "At least one product is required.");
    }
  }


  void addProduct() {
    if (selectedCustomer.value.isEmpty) {
      Get.snackbar("Error", "Please select a customer");
      return;
    }

    for (var product in productEntries) {
      if (product.nameController.text.trim().isEmpty ||
          product.discountController.text.trim().isEmpty ||
          product.quantityController.text.trim().isEmpty ||
          product.rateController.text.trim().isEmpty) {
        Get.snackbar("Error", "All product fields are required");
        return;
      }
    }

    Get.snackbar("Success", "Product(s) added successfully!");

    selectedCustomer.value = "";
    productEntries.clear();
    addProductEntry();
    //_generateOrderNumber();
    _setCurrentDate();
  }
  insertCustomer(String name, String businessName,String phone) async {
    var userData = await DBHelper.getUser();
    String deviceId = await DeviceInfo.getDeviceId();
    try {
      final response = await http.post(
        Uri.parse(AppConfig.insertCustomer),
        body: {'name': name, 'business_name': businessName,"device_id":deviceId,"mobile_number":phone,"user_id":userData!['id'].toString()},
      );

      print(AppConfig.insertCustomer);
      print("insert response response ${response.body}");
      return jsonDecode(response.body);
    } catch (e) {
      return null;
    }
  }
  generateBillNo() async {
    var userData = await DBHelper.getUser();
    String deviceId = await DeviceInfo.getDeviceId();
    try {
      final response = await http.post(
        Uri.parse(AppConfig.generateBill),
        body: {"device_id":deviceId,"user_id":userData!['id'].toString()},
      );

      print(AppConfig.insertCustomer);
      print("generate bill response ${response.body}");
      var map=jsonDecode(response.body);
      orderNumber.value = "${map['bill_number']}";

    } catch (e) {
      // return null;
    }
  }
  addCustomer()async {
    String customerName = customerNameController.text.trim();
    String mobileNumber = mobileNumberController.text.trim();
    String businessName = businessNameController.text.trim();

    if (customerName.isEmpty || mobileNumber.isEmpty || businessName.isEmpty) {
      Get.snackbar("Error", "All fields are required");
      return;
    }
    var customerResponse=await insertCustomer(customerName,businessName,mobileNumber);
    print("insert response response ${customerResponse}");
    customers.add(Customer(
      id: customerResponse['customer']['id'].toString(),
      name: customerResponse['customer']['name']??"",
      mobileNumber: customerResponse['customer']['mobile']??"",
      businessName: customerResponse['customer']['supplier_business_name']??"",
    ));


    customerNameController.clear();
    mobileNumberController.clear();
    businessNameController.clear();
    Get.snackbar("Success", "Customer added successfully!");
    Get.back();
  }
}

/// **Product Entry Model**
class ProductEntry {
  final TextEditingController serialNumberController = TextEditingController();
  final TextEditingController nameController = TextEditingController();
  final TextEditingController discountController = TextEditingController(text: "0");
  final TextEditingController quantityController = TextEditingController(text: "1.0");
  final TextEditingController rateController = TextEditingController(text: "0");

  RxString selectedProduct = "".obs;
  RxList<String> availableColors = <String>[].obs;
  RxList<String> availableColorsIds = <String>[].obs;
  RxString selectedColor = "".obs;
  RxString selectedColorId = "".obs;
  RxList<String> availableSizes = <String>[].obs;
  RxList<String> availableSizesIds = <String>[].obs;
  RxString selectedSize = "".obs;
  RxString selectedSizeId = "".obs;
  RxMap<String, List<String>> colorToSizeMapping = <String, List<String>>{}.obs;
  var id;

  ProductEntry();

  ProductEntry.from(ProductEntry other) {
    nameController.text=other.nameController.text;
    discountController.text=other.discountController.text;
    rateController.text=other.rateController.text;
    quantityController.text=other.quantityController.text;
    selectedProduct.value = other.selectedProduct.value;
    availableColors.assignAll(other.availableColors);
    availableSizes.assignAll(other.availableSizes);
    selectedColor.value = other.selectedColor.value;
    selectedSize.value = other.selectedSize.value;
    id=other.id;
    availableSizesIds=other.availableSizesIds;
    availableColorsIds=other.availableColorsIds;
    selectedColorId=other.selectedColorId;
    selectedSizeId=other.selectedSizeId;
  }
}

/// **Customer Model**
class Customer {
  final String name;
  final String mobileNumber;
  final String businessName;
  final String id;

  Customer({
    required this.name,
    required this.mobileNumber,
    required this.businessName,
    required this.id,
  });
}
class Product {
  final String name;
  final String id;
  final String description;

  Product({
    required this.name,

    required this.id,
    required this.description,
  });
}
