import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:flutter_typeahead/flutter_typeahead.dart';
import 'package:newbillingapp/controllers/product_controller.dart';
import 'package:newbillingapp/views/product_page.dart';

class ProductSearchPage extends StatefulWidget {
  @override
  State<ProductSearchPage> createState() => _ProductSearchPageState();
}

class _ProductSearchPageState extends State<ProductSearchPage> {
  final controller = Get.put(ProductController());

  TextEditingController nameController=TextEditingController();
  String productId="";

  String selectedText="";
  List<String> colorCode=[];
  List<String> colorId=[];
  List<String> sizeCode=[];
  List<String> sizeId=[];
  String highlightTedColor="";
  String highlightTedColorId="";
  String highlightTedSize="";
  String highlightTedSizeId="";
@override
  void initState() {
    // TODO: implement initState
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      controller.removeEmptyProductEntries();
      // Your code here (e.g., show dialog, call setState, etc.)
      print("Executed after first frame!");
    });
 // controller.removeEmptyProductEntries();

  }
  @override
  Widget build(BuildContext context) {
    return WillPopScope(
      onWillPop: () async {
        controller.addProductEntry(); // Call your function
        return true; // Allows back navigation
      },
      child: Scaffold(
        appBar: AppBar(
            title: Text('Products'),
          leading: InkWell(
            onTap: (){
              Get.back();
              controller.addProductEntry();

            },
            child: Icon(Icons.arrow_back),
          ),
        ),
        body: SingleChildScrollView(
          child: Padding(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                TypeAheadField<Product>(

                  textFieldConfiguration: TextFieldConfiguration(
                    controller: nameController,
                   /* enabled: selectedText.isEmpty,*/
                    decoration: InputDecoration(
                      labelText: 'Search Products',
                      border: OutlineInputBorder(),
                      contentPadding: EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                    ),
                  ),
                  suggestionsCallback: (pattern) async {
                    await controller.fetchProductSuggestions(pattern);
                    return controller.productSuggestions;
                  },
                  itemBuilder: (context, Product product) {
                    return ListTile(
                      title: Text(product.name),
                     /* subtitle: Text(product.description),*/
                    );
                  },
                  onSuggestionSelected: (Product product) async {

                  setState(() {
                    selectedText=product.name;
                    sizeCode.clear();
                    sizeId.clear();
                    colorCode.clear();
                    colorId.clear();
                    highlightTedSize="";
                    highlightTedSizeId="";
                    highlightTedColor="";
                    highlightTedColorId="";
                    controller.selectedProduct.value = product.name;
                  });
                    nameController.text=product.name;
                    productId=product.id;
                    var colors=await controller.fetchProductColors(product.id);

                    for(var i=0;i<colors.length;i++){
                    setState(() {
                      colorCode.add(colors[i]['color_code']);
                      colorId.add(colors[i]['color_id'].toString());
                    });
                    }
                    /*ProductEntry entry = ProductEntry();
                    entry.nameController.text = product.name;
                    entry.id = product.id;
                    entry.quantityController.text="1";
                    controller.productEntries.add(entry);
                    await controller.fetchProductDetails(product.id, controller.productEntries.last);*/
                  },
                ),

                SizedBox(height: 24),

                // Available Colors Section
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Available Colors',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    SizedBox(height: 8),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: colorCode
                          .asMap()
                          .entries
                          .map((entry) {
                        int index = entry.key;
                        String color = entry.value;
                        print("my color is ${color}");
                        return ElevatedButton(
                          onPressed: () async {
                            highlightTedColor=colorCode[index];
                            highlightTedColorId=colorId[index];
                            setState(() {
                              highlightTedSizeId="";
                              highlightTedSize="";
                            });
                            sizeCode.clear();
                            sizeId.clear();
                           var sizes= await controller.fetchSizesForColorsAnother(
                              productId,
                             colorId[index],


                            );
                           for(var i=0;i<sizes.length;i++){
                             setState(() {
                               sizeCode.add(sizes[i]['size_value']);
                               sizeId.add(sizes[i]['size_id'].toString());
                             });
                           }
                            if (sizeCode.length > 1) {
                              sizeCode.insert(0, 'All');
                              sizeId.insert(0, '0');
                            }

                           /* controller.productEntries.last.selectedColor.value = color;
                            controller.productEntries.last.selectedColorId.value =
                            controller.productEntries.last.availableColorsIds[index];

                            // Initialize controllers for the new selection
                            controller.productEntries.last.quantityController.text = '';
                            controller.productEntries.last.rateController.text = '';
                            controller.productEntries.last.discountController.text = '';*/
                          },
                          style: ElevatedButton.styleFrom(
                            backgroundColor: highlightTedColorId==colorId[index]?Colors.green:Colors.grey[300],
                            padding: EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                          ),
                          child: Text(
                            color,
                            style: TextStyle(
                              color:highlightTedColorId==colorId[index]?Colors.white:Colors.black,
                            ),
                          ),
                        );
                      }).toList(),
                    ),
                  ],
                ),

                SizedBox(height: 24),

                // Available Sizes Section
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Available Roll Sizes',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    SizedBox(height: 8),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: sizeCode
                          .asMap()
                          .entries
                          .map((entry) {
                        int index = entry.key;
                        String size = entry.value;
                        return ElevatedButton(
                          onPressed: () {
                            setState(() {
                              highlightTedSize = sizeCode[index];
                              highlightTedSizeId=sizeId[index];
                            });

      // Check if an entry with the same size and color already exists
                            ProductEntry? existingEntry = controller.productEntries.firstWhereOrNull(
                                  (entry) => entry.selectedSize.value == size && entry.selectedColor.value == highlightTedColor,
                            );

                            if (existingEntry != null) {
                              // If found, update the quantity
                              var currentQuantity = double.tryParse(existingEntry.quantityController.text) ?? 0;
                              existingEntry.quantityController.text = (currentQuantity + 1).toString();
                            } else {
                              // If not found, create a new entry
                              ProductEntry newEntry = ProductEntry();
                              newEntry.nameController.text = selectedText;
                              newEntry.id = productId;
                              newEntry.selectedSize.value = size;
                              newEntry.selectedColor.value = highlightTedColor;
                              newEntry.selectedColorId.value = highlightTedColorId;
                              newEntry.selectedSizeId.value=highlightTedSizeId;
                              newEntry.quantityController.text = "1.0";
                              newEntry.rateController.text = "0";
                              newEntry.discountController.text = "0";
                              newEntry.availableSizesIds.assignAll(sizeId);
                              newEntry.availableSizes.assignAll(sizeCode);
                              newEntry.availableColors.assignAll(colorCode);
                              newEntry.availableColorsIds.assignAll(colorId);

                              /* newEntry.selectedSizeId.value = currentEntry.availableSizesIds[index];
        newEntry.availableColors.assignAll(currentEntry.availableColors);
        newEntry.availableColorsIds.assignAll(currentEntry.availableColorsIds); */

                              controller.productEntries.add(newEntry);
                            }

                          },
                          style: ElevatedButton.styleFrom(
                            backgroundColor: highlightTedSizeId==sizeId[index]?Colors.green:Colors.grey[300],
                            padding: EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                          ),
                          child: Text(
                            size,
                            style: TextStyle(
                              color:   highlightTedSizeId==sizeId[index]?Colors.white:Colors.black,
                            ),
                          ),
                        );
                      }).toList(),
                    ),
                  ],
                ),

                SizedBox(height: 24),

                // Details Table Section
                Obx(() {
                  if (controller.productEntries.isEmpty) return SizedBox();

                  // Group product entries by product name
                  Map<String, List<ProductEntry>> groupedEntries = {};
                  for (var entry in controller.productEntries) {
                    groupedEntries.putIfAbsent(entry.nameController.text, () => []).add(entry);
                  }

                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: groupedEntries.entries.map((productGroup) {
                      return Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            "Selected Products Details For ${productGroup.key}", // Product Name as Section Header
                            style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                          ),
                          SizedBox(height: 8),
                          SingleChildScrollView(
                            scrollDirection: Axis.horizontal,
                            child: DataTable(
                              columnSpacing: 15,
                              horizontalMargin: 0,
                              headingRowHeight: 28,
                              dataRowHeight: 35,
                              columns: [
                                DataColumn(label: Text('Color', style: TextStyle(fontSize: 10))),
                                DataColumn(label: Text('Size', style: TextStyle(fontSize: 10))),
                                DataColumn(label: Text('Discount', style: TextStyle(fontSize: 10))),
                                DataColumn(label: Text('Quantity', style: TextStyle(fontSize: 10))),
                                DataColumn(label: Text('Rate', style: TextStyle(fontSize: 10))),

                                DataColumn(label: Text('Remove', style: TextStyle(fontSize: 10))),
                              ],
                              rows: productGroup.value.map((entry) {
                                return DataRow(cells: [
                                  DataCell(Text(entry.selectedColor.value, style: TextStyle(fontSize: 10))),
                                  DataCell(Text(entry.selectedSize.value, style: TextStyle(fontSize: 10))),
                                  DataCell(
                                    SizedBox(
                                      width: 50,
                                      child: TextField(
                                        controller: entry.discountController,
                                        keyboardType: TextInputType.number,
                                        style: TextStyle(fontSize: 10),
                                        decoration: InputDecoration(
                                          hintText: 'Discount',
                                          hintStyle: TextStyle(fontSize: 10),
                                          contentPadding: EdgeInsets.symmetric(horizontal: 8),
                                        ),
                                      ),
                                    ),
                                  ),
                                  DataCell(
                                    SizedBox(
                                      width: 80,
                                      child: Row(
                                        mainAxisAlignment: MainAxisAlignment.center,
                                        crossAxisAlignment: CrossAxisAlignment.center,
                                        children: [
                                          InkWell(
                                            onTap: () {
                                              if (entry.quantityController.text != "1.0") {
                                                entry.quantityController.text =
                                                    (double.parse(entry.quantityController.text) - 1).toString();
                                              }
                                            },
                                            child: Icon(Icons.remove, size: 15),
                                          ),
                                          SizedBox(
                                            width: 40,
                                            child: TextField(
                                              controller: entry.quantityController,
                                              keyboardType: TextInputType.number,
                                              style: TextStyle(fontSize: 10),
                                              decoration: InputDecoration(
                                                hintText: 'Qty',
                                                hintStyle: TextStyle(fontSize: 10),
                                                contentPadding: EdgeInsets.symmetric(horizontal: 8),
                                              ),
                                            ),
                                          ),
                                          InkWell(
                                            onTap: () {
                                              entry.quantityController.text =
                                                  (double.parse(entry.quantityController.text) + 1).toString();
                                            },
                                            child: Icon(Icons.add, size: 15),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ),
                                  DataCell(
                                    TextField(
                                      controller: entry.rateController,
                                      keyboardType: TextInputType.number,
                                      style: TextStyle(fontSize: 10),
                                      decoration: InputDecoration(
                                        hintText: 'Rate',
                                        hintStyle: TextStyle(fontSize: 10),
                                        contentPadding: EdgeInsets.symmetric(horizontal: 8),
                                      ),
                                    ),
                                  ),

                                  DataCell(
                                    IconButton(
                                      icon: Icon(Icons.delete, color: Colors.red),
                                      onPressed: () {
                                        controller.productEntries.remove(entry);
                                      },
                                    ),
                                  ),
                                ]);
                              }).toList(),
                            ),
                          ),
                          SizedBox(height: 16),
                        ],
                      );
                    }).toList(),
                  );
                }),


                SizedBox(height: 24),
               Center(
                  child: ElevatedButton(onPressed: (){
                    Get.back();
                    controller.addProductEntry();
                  }, child: Text("OK")),
                )
                // Action Buttons
               /* Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    TextButton(
                      onPressed: () => Get.back(),
                      child: Text('Cancel'),
                      style: TextButton.styleFrom(
                        padding: EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                      ),
                    ),
                    ElevatedButton(
                      onPressed: () async {
                        if (controller.productEntries.isEmpty) {
                          Get.snackbar(
                            'Error',
                            'Please select a product first',
                            backgroundColor: Colors.red.withOpacity(0.1),
                            colorText: Colors.red,
                          );
                          return;
                        }

                        final currentEntry = controller.productEntries.last;
                        if (currentEntry.selectedSize.value.isEmpty ||
                            currentEntry.selectedColor.value.isEmpty) {
                          Get.snackbar(
                            'Error',
                            'Please select both color and size',
                            backgroundColor: Colors.red.withOpacity(0.1),
                            colorText: Colors.red,
                          );
                          return;
                        }

                        if (currentEntry.quantityController.text.isEmpty ||
                            currentEntry.rateController.text.isEmpty) {
                          Get.snackbar(
                            'Error',
                            'Please enter quantity and rate',
                            backgroundColor: Colors.red.withOpacity(0.1),
                            colorText: Colors.red,
                          );
                          return;
                        }

                        await controller.processOrder();
                        Navigator.push(
                          context,
                          MaterialPageRoute(builder: (context) => ProductView()),
                        );
                      },
                      child: Text('Submit'),
                      style: ElevatedButton.styleFrom(
                        padding: EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                      ),
                    ),
                  ],
                ),*/
              ],
            ),
          ),
        ),
      ),
    );
  }
}