// ignore_for_file: avoid_print

import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:mainapp/constants/api.dart';
import 'package:mainapp/models/product_model.dart';

class ApiService {
  static const String loginUrl = apis.loginUrl;
  static const String productNo = apis.productNo;

  /// **🔹 Login User**
  static Future<Map<String, dynamic>?> loginUser(
      String username, String password) async {
    try {
      print("🔹 Sending Login Request...");

      var response = await http.post(
        Uri.parse(loginUrl),
        body: {'username': username, 'password': password},
      );

      print("🔹 Login Response Code: ${response.statusCode}");
      print("🔹 Login Response Body: ${response.body}");

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        if (data != null && data['status'] == true && data['user'] != null) {
          final user = data['user'];

          if (user['is_mobile_user'] == 1) {
            return {
              'id': user['id'] ?? '',
              'username': user['username'] ?? '',
              'token': data['token'] ?? '',
              'new_product_creation': user['new_product_creation'] ?? 0,
              'existing_product_edit': user['existing_product_edit'] ?? 0,
            };
          }
        }
      }
      return null;
    } catch (e) {
      print("❌ Login Error: $e");
      return null;
    }
  }

  /// **🔹 Fetch Product Token**
  static Future<String?> fetchProductToken(int userId, String deviceId) async {
    try {
      print("🔹 Fetching Product Token for User: $userId, Device: $deviceId");

      var response = await http.post(
        Uri.parse(apis.productNo),
        body: {'user_id': userId.toString(), 'device_id': deviceId},
      );

      print("🔹 Token Response Code: ${response.statusCode}");
      print("🔹 Token Response Body: ${response.body}");

      if (response.statusCode == 200 || response.statusCode == 201) {
        final data = jsonDecode(response.body);

        if (data['status'] == true && data.containsKey('token_number')) {
          print("✅ Returning Token Number: ${data['token_number']}");
          return data['token_number'].toString(); // Ensure it's a string
        } else {
          print("❌ API Response does not contain token_number.");
        }
      } else {
        print("❌ API Request Failed. Status Code: ${response.statusCode}");
      }

      return null;
    } catch (e) {
      print("❌ Error fetching product token: $e");
      return null;
    }
  }

  /// **🔹 Fetch Companies**
  static Future<List<Map<String, dynamic>>?> fetchCompanies(
      String userId, String deviceId) async {
    try {
      print("🔹 Fetching Companies for User ID: $userId, Device ID: $deviceId");

      var response = await http.post(
        Uri.parse(apis.companySelect),
        body: {'user_id': userId, 'device_id': deviceId},
      );

      print("🔹 Companies Response Code: ${response.statusCode}");
      print("🔹 Companies Response Body: ${response.body}");

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        if (data['status'] == true) {
          return List<Map<String, dynamic>>.from(data['locations']);
        }
      }
      return null;
    } catch (e) {
      print("❌ Error fetching companies: $e");
      return null;
    }
  }

  /// **🔹 Fetch Categories**
  static Future<List<Map<String, dynamic>>?> fetchCategories(
      String deviceId, String companyId) async {
    try {
      print(
          "🔹 Fetching Categories for Company: $companyId, Device: $deviceId");

      var response = await http.post(
        Uri.parse(apis.category),
        body: {'device_id': deviceId, 'company_id': companyId},
      );

      print("🔹 Categories Response Code: ${response.statusCode}");
      print("🔹 Categories Response Body: ${response.body}");

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        if (data['status'] == true) {
          return List<Map<String, dynamic>>.from(data['categories']);
        }
      }
      return null;
    } catch (e) {
      print("❌ Error fetching categories: $e");
      return null;
    }
  }

  /// **🔹 Fetch Subcategories**
  static Future<List<Subcategory>?> fetchSubcategories(String deviceId,
      String userId, String categoryId, String locationId) async {
    try {
      var response = await http.post(
        Uri.parse(apis.subCategory),
        body: {
          'device_id': deviceId,
          'user_id': userId,
          'category_id': categoryId,
          'location_id': locationId,
        },
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        if (data['status'] == true) {
          return (data['sub_categories'] as List<dynamic>)
              .map((subcategory) => Subcategory.fromJson(subcategory))
              .toList();
        }
      }
      return null;
    } catch (e) {
      print("❌ Error fetching subcategories: $e");
      return null;
    }
  }

  // /// **🔹 Fetch Products**
  // static Future<List<Product>?> fetchProducts(String deviceId, String userId,
  //     String subcategoryId, String locationId) async {
  //   try {
  //     print(
  //         "🔹 Fetching Products for Subcategory: $subcategoryId, Device: $deviceId, User: $userId, Location: $locationId");

  //     var response = await http.post(
  //       Uri.parse(apis.productNo),
  //       body: {
  //         'device_id': deviceId,
  //         'user_id': userId,
  //         'subcategory_id': subcategoryId,
  //         'location_id': locationId,
  //       },
  //     );

  //     print("🔹 Products Response Code: ${response.statusCode}");
  //     print("🔹 Products Response Body: ${response.body}");

  //     if (response.statusCode == 200) {
  //       final data = jsonDecode(response.body);
  //       if (data['status'] == true) {
  //         return (data['products'] as List<dynamic>)
  //             .map((p) => Product.fromJson(p))
  //             .toList();
  //       }
  //     }
  //     return null;
  //   } catch (e) {
  //     print("❌ Error fetching products: $e");
  //     return null;
  //   }
  // }

  /// **🔹 Fetch Colors**
  static Future<List<Map<String, dynamic>>?> fetchColors(
      String userId, String deviceId) async {
    try {
      print("🔹 Fetching Colors for User ID: $userId, Device ID: $deviceId");

      var response = await http.post(
        Uri.parse(apis.colorCode),
        body: {
          'user_id': userId,
          'device_id': deviceId,
        },
      );

      print("🎨 Colors API Response Code: ${response.statusCode}");
      print("🎨 Colors API Response Body: ${response.body}");

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        if (data['status'] == true) {
          List<Map<String, dynamic>> colorsList = (data['colors'] as List)
              .map((c) => {
                    'id': c['id'] ?? 0, // Default value 0 if null
                    'name': c['name'] ?? '', // Default empty string if null
                  })
              .toList();
          print("✅ Colors Fetched: ${colorsList.length}");
          return colorsList;
        }
      }
      return null;
    } catch (e) {
      print("❌ Error fetching colors: $e");
      return null;
    }
  }

  /// **🔹 Fetch Sizes**
  static Future<List<Map<String, dynamic>>?> fetchSizes(
      String userId, String deviceId) async {
    try {
      print("🔹 Fetching Sizes for User ID: $userId, Device ID: $deviceId");

      var response = await http.post(
        Uri.parse(apis.sizeCode),
        body: {
          'user_id': userId,
          'device_id': deviceId,
        },
      );

      print("📏 Sizes API Response Code: ${response.statusCode}");
      print("📏 Sizes API Response Body: ${response.body}");

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        if (data['status'] == true) {
          List<Map<String, dynamic>> sizesList = (data['sizes'] as List)
              .map((s) => {
                    'id': s['id'] ?? 0, // Default value 0 if null
                    'name': s['name'] ?? '', // Default empty string if null
                  })
              .toList();
          print("✅ Sizes Fetched: ${sizesList.length}");
          return sizesList;
        }
      }
      return null;
    } catch (e) {
      print("❌ Error fetching sizes: $e");
      return null;
    }
  }

  // /// **🔹 Insert New Product**
  // static Future<bool> insertNewProduct(Map<String, dynamic> productData) async {
  //   try {
  //     var response = await http.post(
  //       Uri.parse(apis.productInsert),
  //       body: jsonEncode(productData),
  //       headers: {"Content-Type": "application/json"},
  //     );

  //     print("🔹 Insert Product Response Code: ${response.statusCode}");
  //     print("🔹 Insert Product Response Body: ${response.body}");

  //     return response.statusCode == 200;
  //   } catch (e) {
  //     print("❌ Error inserting product: $e");
  //     return false;
  //   }
  // }

  // /// **🔹 Insert New Product to API**
  // static Future<bool> insertNewProduct({
  //   required String token,
  //   required List<Map<String, dynamic>> productData,
  //   required int isConfirm, // ✅ Add is_confirm flag
  // }) async {
  //   print("🔹 Using Token: ${token} with isConfirm = $isConfirm");
  //   // print("This token is sent from new prodcut screen:- $token");
  //   print("This productData is sent from new prodcut screen:- $productData");
  //   // print("This isConfirm is sent from new prodcut screen:- $isConfirm");
  //   try {
  //     final payload = {
  //       "product_no": token,
  //       "is_confirm": isConfirm, // ✅ Send flag to API
  //       "data": productData,
  //     };

  //     var response = await http.post(
  //       Uri.parse(apis.productInsert),
  //       body: jsonEncode(payload),
  //       headers: {"Content-Type": "application/json"},
  //     );

  //     print("🔹 Insert Product Response Code: ${response.statusCode}");
  //     print("🔹 Insert Product Response Body: ${response.body}");

  //     return response.statusCode == 200;
  //   } catch (e) {
  //     print("❌ Error inserting product: $e");
  //     return false;
  //   }
  // }
}
