import 'dart:convert';

class Company {
  final int id;
  final String locationId;
  final String name;

  Company({required this.id, required this.locationId, required this.name});

  factory Company.fromJson(Map<String, dynamic> json) {
    return Company(
      id: json['id'] ?? 0,
      locationId: json['location_id'] ?? '',
      name: json['name'] ?? '',
    );
  }
}

class Category {
  final int id;
  final String name;

  Category({required this.id, required this.name});

  factory Category.fromJson(Map<String, dynamic> json) {
    return Category(
      id: json['id'] ?? 0,
      name: json['category_name'] ?? '',
    );
  }
}

class Subcategory {
  final int id;
  final String name;

  Subcategory({required this.id, required this.name});

  factory Subcategory.fromJson(Map<String, dynamic> json) {
    return Subcategory(
      id: json['id'] ?? 0,
      name: json['sub_category_name'] ?? '',
    );
  }
}

class Product {
  final int id;
  final String name;
  final List<ProductDetail> details;

  Product({
    required this.id,
    required this.name,
    required this.details,
  });

  factory Product.fromJson(Map<String, dynamic> json) {
    return Product(
      id: json['id'] ?? 0,
      name: json['product_name'] ?? '',
      details: (json['colors'] as List<dynamic>?)
              ?.map((detail) => ProductDetail.fromJson(detail))
              .toList() ??
          [],
    );
  }
}

class ProductDetail {
  final int colorId;
  final String colorCode;
  final int sizeId;
  final String sizeCode;
  final double purchaseRate;
  final double sellingRate;
  final int rollQuantity;
  final bool isConfirm;

  ProductDetail({
    required this.colorId,
    required this.colorCode,
    required this.sizeId,
    required this.sizeCode,
    required this.purchaseRate,
    required this.sellingRate,
    required this.rollQuantity,
    required this.isConfirm,
  });

  factory ProductDetail.fromJson(Map<String, dynamic> json) {
    return ProductDetail(
      colorId: json['color_id'] ?? 0,
      colorCode: json['color_code'] ?? '',
      sizeId: json['size_id'] ?? 0,
      sizeCode: json['size_code'] ?? '',
      purchaseRate: (json['purchase_rate'] ?? 0).toDouble(),
      sellingRate: (json['selling_rate'] ?? 0).toDouble(),
      rollQuantity: json['number_of_rolls'] ?? 0,
      isConfirm: json['is_confirm'] == 1,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      "color_id": colorId,
      "color_code": colorCode,
      "size_id": sizeId,
      "size_code": sizeCode,
      "purchase_rate": purchaseRate,
      "selling_rate": sellingRate,
      "number_of_rolls": rollQuantity,
      "is_confirm": isConfirm ? 1 : 0,
    };
  }
}

/// **✅ Function to Parse Companies from API Response**
List<Company> parseCompanies(String jsonData) {
  final data = jsonDecode(jsonData);
  if (data['status'] == true && data.containsKey('locations')) {
    return (data['locations'] as List<dynamic>)
        .map((company) => Company.fromJson(company))
        .toList();
  }
  return [];
}

/// **✅ Function to Parse Categories from API Response**
List<Category> parseCategories(String jsonData) {
  final data = jsonDecode(jsonData);
  if (data['status'] == true && data.containsKey('categories')) {
    return (data['categories'] as List<dynamic>)
        .map((category) => Category.fromJson(category))
        .toList();
  }
  return [];
}

/// **✅ Function to Parse Subcategories from API Response**
List<Subcategory> parseSubcategories(String jsonData) {
  final data = jsonDecode(jsonData);
  if (data['status'] == true && data.containsKey('sub_categories')) {
    return (data['sub_categories'] as List<dynamic>)
        .map((subcategory) => Subcategory.fromJson(subcategory))
        .toList();
  }
  return [];
}

/// **✅ Function to Parse Products from API Response**
List<Product> parseProducts(String jsonData) {
  final data = jsonDecode(jsonData);
  if (data['status'] == true && data.containsKey('products')) {
    return (data['products'] as List<dynamic>)
        .map((product) => Product.fromJson(product))
        .toList();
  }
  return [];
}
