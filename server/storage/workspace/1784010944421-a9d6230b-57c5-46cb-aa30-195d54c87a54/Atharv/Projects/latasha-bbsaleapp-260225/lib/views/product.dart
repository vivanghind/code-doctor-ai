import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:flutter_typeahead/flutter_typeahead.dart';
import 'package:newbillingapp/controllers/product_controller.dart';
import 'package:newbillingapp/views/product_page.dart';

class addDual extends StatefulWidget {
  @override
  State<addDual> createState() => _addDualState();
}

class _addDualState extends State<addDual> {
  final controller = Get.put(ProductController());
  TextEditingController productNameController=TextEditingController();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
          title: Text('Products')
      ),
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Product Search Field
              TypeAheadField<Product>(
                textFieldConfiguration: TextFieldConfiguration(
                  controller: productNameController,
                  decoration: InputDecoration(
                    labelText: 'Search Product',

                    prefixIcon: Icon(Icons.search),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                  ),
                ),
                suggestionsCallback: (query) async {
                  await controller.fetchProductSuggestions(query);
                  return controller.productSuggestions;
                },
                itemBuilder: (context, Product product) {
                  return ListTile(
                    title: Text(product.name),
                  );
                },
                onSuggestionSelected: (Product product) async {
                  productNameController.text=product.name;
                  ProductEntry newEntry = ProductEntry();
                  newEntry.nameController.text = product.name;
                  newEntry.id = product.id;
                  controller.productEntries.add(newEntry);
                  await controller.fetchProductDetails(product.id.toString(), newEntry);
                  controller.selectedProduct.value = product.name;
                },
              ),

              SizedBox(height: 24),

              // Colors Dropdown Section
              Obx(() {
                if (controller.productEntries.isEmpty) return SizedBox();

                return Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Select Color',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    SizedBox(height: 8),
                    Container(
                      width: double.infinity,
                      child: DropdownButtonFormField<String>(
                        decoration: InputDecoration(
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(8),
                          ),
                          contentPadding: EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                        ),
                        value: controller.productEntries.last.selectedColor.value.isEmpty
                            ? null
                            : controller.productEntries.last.selectedColor.value,
                        hint: Text('Select a color'),
                        items: controller.productEntries.last.availableColors
                            .asMap()
                            .entries
                            .map((entry) {
                          int index = entry.key;
                          String color = entry.value;
                          return DropdownMenuItem<String>(
                            value: color,
                            child: Text(color),
                          );
                        }).toList(),
                        onChanged: (String? color) async {
                          if (color != null) {
                            int index = controller.productEntries.last.availableColors.indexOf(color);
                            await controller.fetchSizesForColors(
                              controller.productEntries.last.id,
                              controller.productEntries.last,
                              controller.productEntries.last.availableColorsIds[index],
                            );
                            controller.productEntries.last.selectedColor.value = color;
                            controller.productEntries.last.selectedColorId.value =
                            controller.productEntries.last.availableColorsIds[index];
                          }
                        },
                      ),
                    ),
                  ],
                );
              }),

              SizedBox(height: 24),

              // Sizes Dropdown Section
              Obx(() {
                if (controller.productEntries.isEmpty) return SizedBox();

                final currentEntry = controller.productEntries.last;
                if (currentEntry.selectedColor.value.isEmpty) return SizedBox();

                return Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Select Roll Size',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    SizedBox(height: 8),
                    Container(
                      width: double.infinity,
                      child: DropdownButtonFormField<String>(
                        decoration: InputDecoration(
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(8),
                          ),
                          contentPadding: EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                        ),
                        value: currentEntry.selectedSize.value.isEmpty
                            ? null
                            : currentEntry.selectedSize.value,
                        hint: Text('Select a size'),
                        items: currentEntry.availableSizes
                            .asMap()
                            .entries
                            .map((entry) {
                          int index = entry.key;
                          String size = entry.value;
                          return DropdownMenuItem<String>(
                            value: size,
                            child: Text(size),
                          );
                        }).toList(),
                        onChanged: (String? size) {
                          if (size != null) {
                            int index = currentEntry.availableSizes.indexOf(size);
                            currentEntry.selectedSize.value = size;
                            currentEntry.selectedSizeId.value =
                            currentEntry.availableSizesIds[index];
                          }
                        },
                      ),
                    ),
                  ],
                );
              }),

              SizedBox(height: 24),

              // Rate, Quantity, and Discount Fields
              Obx(() {
                if (controller.productEntries.isEmpty) return SizedBox();

                final currentEntry = controller.productEntries.last;
                if (currentEntry.selectedSize.value.isEmpty) return SizedBox();

                return Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Product Details',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    SizedBox(height: 16),
                    // Rate Field
                    TextField(
                      controller: currentEntry.rateController,
                      keyboardType: TextInputType.numberWithOptions(decimal: true),
                      decoration: InputDecoration(
                        labelText: 'Rate',
                        prefixIcon: Icon(Icons.currency_rupee),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(8),
                        ),
                      ),
                    ),
                    SizedBox(height: 16),
                    // Quantity Field
                    TextField(
                      controller: currentEntry.quantityController,
                      keyboardType: TextInputType.number,
                      decoration: InputDecoration(
                        labelText: 'Quantity',
                        prefixIcon: Icon(Icons.shopping_cart),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(8),
                        ),
                      ),
                    ),
                    SizedBox(height: 16),
                    // Discount Field
                    TextField(
                      controller: currentEntry.discountController,
                      keyboardType: TextInputType.numberWithOptions(decimal: true),
                      decoration: InputDecoration(
                        labelText: 'Discount (%)',
                        prefixIcon: Icon(Icons.discount),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(8),
                        ),
                      ),
                    ),
                  ],
                );
              }),

              SizedBox(height: 24),

              // Action Buttons
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  TextButton(
                    onPressed: () {
                      Get.back();
                      controller.deleteProductEntry(controller.productEntries.length-1);

      },
                    child: Text('Cancel'),
                    style: TextButton.styleFrom(
                      padding: EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                    ),
                  ),
                  ElevatedButton(
                    onPressed: () async {
                     Get.back();
                    },
                    child: Text('Submit'),
                    style: ElevatedButton.styleFrom(
                      padding: EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _saveProducts() async {
    try {
      // Validate input before saving
      if (controller.productEntries.isEmpty) {
        Get.snackbar(
          'Error',
          'No products to save',
          backgroundColor: Colors.red.withOpacity(0.1),
          colorText: Colors.red,
        );
        return;
      }

      // Validate each product entry
      for (var product in controller.productEntries) {
        if (product.nameController.text.isEmpty ||
            product.selectedColor.value.isEmpty ||
            product.selectedSize.value.isEmpty ||
            product.quantityController.text.isEmpty ||
            product.rateController.text.isEmpty) {
          Get.snackbar(
            'Validation Error',
            'Please fill in all details for each product',
            backgroundColor: Colors.red.withOpacity(0.1),
            colorText: Colors.red,
          );
          return;
        }
      }

      // Prepare products list with additional order information
      List<Map<String, dynamic>> products = controller.productEntries.map((product) {
        return {
          "order_number": controller.orderNumber.value, // Add order number
          "order_date": DateTime.now().toIso8601String(), // Add order date
          "customer_id": controller.selectedCustomerId.value, // Add customer ID
          "customer_name": controller.selectedCustomer.value, // Add customer name
          "name": product.nameController.text,
          "product_id": product.id,
          "color": product.selectedColor.value,
          "color_id": product.selectedColorId.value,
          "size": product.selectedSize.value,
          "size_id": product.selectedSizeId.value,
          "discount": product.discountController.text,
          "quantity": product.quantityController.text,
          "rate": product.rateController.text,
          // Calculate total for each product entry
        };
      }).toList();

      // Save to local database
      //await _saveToDatabase(products);

      // Clear product entries after successful save
      controller.productEntries.clear();

      // Show success message
      Get.snackbar(
        'Success',
        'Order saved successfully',
        backgroundColor: Colors.green.withOpacity(0.1),
        colorText: Colors.green,
      );
      //
      // // Navigate to product detail page or refresh the view
      // Get.to(() => ProductView());

    } catch (e) {
      // Detailed error handling
      Get.snackbar(
        'Error',
        'Failed to save order: ${e.toString()}',
        backgroundColor: Colors.red.withOpacity(0.1),
        colorText: Colors.red,
        duration: Duration(seconds: 3),
      );

      // Log the error (you can use a logging service)
      print('Order Save Error: $e');
    }
  }
}