import 'package:flutter/material.dart';
import 'package:flutter_typeahead/flutter_typeahead.dart';
import 'package:get/get.dart';
import 'package:newbillingapp/views/product_edit_detail.dart';
import '../controllers/order_controller.dart';

import '../controllers/order_edit_controller.dart';


class EditOrderScreen extends StatefulWidget {
  final String orderId;
  EditOrderScreen({required this.orderId});

  @override
  State<EditOrderScreen> createState() => _EditOrderScreenState();
}

class _EditOrderScreenState extends State<EditOrderScreen> {
  Widget _buildCustomerDropdown() {
    return TypeAheadField<Customer>(
      textFieldConfiguration: TextFieldConfiguration(
        controller: TextEditingController(text: controller.selectedCustomer.value),
        style: TextStyle(fontSize: 10),
        decoration: InputDecoration(
          labelText: 'Search Customer',
          hintStyle: TextStyle(fontSize: 10),
          labelStyle: TextStyle(fontSize: 10),

          border: OutlineInputBorder(),
          suffixIcon: IconButton(
            icon: Icon(Icons.add),
            onPressed: () {
              // Show the popup to add a new customer
              _showAddCustomerPopup(controller);
            },
          ),

        ),
      ),
      suggestionsCallback: (query) async {
        await controller.fetchCustomerSuggestions(query);
        return controller.customerSuggestions;
      },
      itemBuilder: (context, Customer customer) {
        return ListTile(
          title: Text(customer.name,style: TextStyle(fontSize: 8),),
          subtitle: Text('${customer.businessName} • ${customer.mobileNumber}',style: TextStyle(fontSize: 8),),
        );
      },
      onSuggestionSelected: (Customer customer) {
        controller.selectedCustomer.value = customer.name;
        controller.selectedCustomerId.value=customer.id;
        Get.snackbar("Selected", "You selected ${customer.name}");
      },
    );
  }

  void _showAddCustomerPopup(OrderController controller) {


    showDialog(
      context: Get.context!,
      builder: (context) {
        return AlertDialog(
          title: Text("Add Customer"),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: controller.customerNameController,
                decoration: InputDecoration(labelText: "Name"),
              ),
              TextField(
                controller: controller.mobileNumberController,
                decoration: InputDecoration(labelText: "Mobile Number"),
                keyboardType: TextInputType.phone,
              ),
              TextField(
                controller: controller.businessNameController,
                decoration: InputDecoration(labelText: "Business Name"),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () {
                controller.addCustomer();
              },
              child: Text("Save"),
            ),
          ],
        );
      },
    );
  }

  void _showEditPopup(int index, ProductEntry product) {
    ProductEntry oldProduct=product;
    // Fresh controllers to avoid stale values
    TextEditingController nameController = TextEditingController(text: product.nameController.text);
    TextEditingController discountController = TextEditingController(text: product.discountController.text);
    TextEditingController quantityController = TextEditingController(text: product.quantityController.text);
    TextEditingController rateController = TextEditingController(text: product.rateController.text);

    String selectedColor = product.selectedColor.value;
    String selectedSize = product.selectedSize.value;
    String selectedProductName="";

    showDialog(
      context: context,
      builder: (BuildContext context) {
        return StatefulBuilder( // Use StatefulBuilder to update the UI inside the dialog
          builder: (context, setState) {
            return AlertDialog(
              title: Text("Edit Product Entry"),
              content: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    // Product Name Field
                    TypeAheadField<Product>(
                      textFieldConfiguration: TextFieldConfiguration(
                        controller: nameController,
                        style: TextStyle(fontSize: 12),
                        decoration: InputDecoration(labelText: "Product Name"),
                      ),
                      suggestionsCallback: (query) async {
                        await controller.fetchProductSuggestions(query);
                        return controller.productSuggestions;
                      },
                      itemBuilder: (context, Product suggestion) {
                        return ListTile(title: Text(suggestion.name, style: TextStyle(fontSize: 12)));
                      },
                      onSuggestionSelected: (Product selectedProduct) async {
                        product.availableColors.clear();
                        product.selectedColorId.value="";
                        product.availableColorsIds.clear();
                        selectedColor="";
                        nameController.text = selectedProduct.name;
                        product.id = selectedProduct.id;
                        await controller.fetchProductDetails(selectedProduct.id.toString(), product);
                        selectedProductName=selectedProduct.name;
                        // product.nameController.text = selectedProduct.name;
                        setState(() {}); // Refresh UI inside the popup
                      },
                    ),
                    SizedBox(height: 10),

                    // Color Dropdown
                    DropdownButtonFormField<String>(
                      value: selectedColor.isNotEmpty ? selectedColor : null,
                      decoration: InputDecoration(labelText: "Select Color"),
                      items: product.availableColors
                          .map((color) => DropdownMenuItem(value: color, child: Text(color)))
                          .toList(),
                      onChanged: (value) async {
                        product.availableSizes.clear();
                        product.selectedSizeId.value="";
                        product.availableSizesIds.clear();
                        selectedSize="";
                        if (value != null) {
                          int selectedIndex = product.availableColors.indexOf(value);
                          await controller.fetchSizesForColors(product.id, product, product.availableColorsIds[selectedIndex]);
                          setState(() {
                            selectedColor = value;
                            // product.selectedColor.value = value;
                            product.selectedColorId.value = product.availableColorsIds[selectedIndex];
                          });
                        }
                      },
                    ),
                    SizedBox(height: 10),

                    // Size Dropdown
                    DropdownButtonFormField<String>(
                      value: selectedSize.isNotEmpty ? selectedSize : null,
                      decoration: InputDecoration(labelText: "Select Size"),
                      items: product.availableSizes
                          .map((size) => DropdownMenuItem(value: size, child: Text(size)))
                          .toList(),
                      onChanged: (value) {
                        if (value != null) {
                          int selectedIndex = product.availableSizes.indexOf(value);
                          setState(() {
                            selectedSize = value;
                            // product.selectedSize.value = value;
                            product.selectedSizeId.value = product.availableSizesIds[selectedIndex];
                          });
                        }
                      },
                    ),
                    SizedBox(height: 10),

                    // Discount Field
                    TextField(
                      controller: discountController,
                      keyboardType: TextInputType.number,
                      style: TextStyle(fontSize: 12),
                      decoration: InputDecoration(labelText: "Discount"),
                      onChanged: (value) {
                        setState(() {
                          product.discountController.text = value;
                        });
                      },
                    ),
                    SizedBox(height: 10),

                    // Quantity Field
                    TextField(
                      controller: quantityController,
                      keyboardType: TextInputType.number,
                      style: TextStyle(fontSize: 12),
                      decoration: InputDecoration(labelText: "Quantity"),
                      onChanged: (value) {
                        /* setState(() {
                          product.quantityController.text = value;
                        });*/
                      },
                    ),
                    SizedBox(height: 10),

                    // Rate Field
                    TextField(
                      controller: rateController,
                      keyboardType: TextInputType.number,
                      style: TextStyle(fontSize: 12),
                      decoration: InputDecoration(labelText: "Rate"),
                      onChanged: (value) {
                        /*  setState(() {
                          product.rateController.text = value;
                        });*/
                      },
                    ),
                  ],
                ),
              ),
              actions: [
                TextButton(
                  onPressed: () {
                    //product=oldProduct;
                    Navigator.of(context).pop();
                  },
                  child: Text("Cancel"),
                ),
                TextButton(
                  onPressed: () {
                    setState(() {
                      product.nameController.text = selectedProductName;
                      product.selectedColor.value = selectedColor;
                      product.selectedSize.value = selectedSize;
                      product.discountController.text = discountController.text;
                      product.quantityController.text = quantityController.text;
                      product.rateController.text = rateController.text;
                    });
                    Navigator.of(context).pop();
                    setState(() {}); // Ensure UI updates in the main screen
                  },
                  child: Text("Save"),
                ),
              ],
            );
          },
        );
      },
    );
  }

  final OrderController controller = Get.put(OrderController());

  Widget _buildProductTable() {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal, // Enable horizontal scroll
      child: DataTable(
        columnSpacing: 15,
        horizontalMargin: 0,
        headingRowHeight: 28, // Reduced heading row height
        dataRowHeight: 35,
        columns: [
          DataColumn(label: Text("Sr. No",style: TextStyle(fontSize: 10),)),
          DataColumn(label: Text("Product Name",style: TextStyle(fontSize: 10),)),
          DataColumn(label: Text("Color",style: TextStyle(fontSize: 10),)),
          DataColumn(label: Text("Size",style: TextStyle(fontSize: 10),)),

          DataColumn(label: Text("Discount",style: TextStyle(fontSize: 10),)),
          DataColumn(label: Text("Quantity",style: TextStyle(fontSize: 10),)),
          DataColumn(label: Text("Rate",style: TextStyle(fontSize: 10),)),
          DataColumn(label: Text("Actions",style: TextStyle(fontSize: 10),)),
        ],
        rows: controller.productEntries.asMap().entries.map((entry) {
          int index = entry.key;
          ProductEntry product = entry.value;

          return DataRow(
            cells: [
              DataCell(GestureDetector(
                  onDoubleTap: (){
                    _showEditPopup(index, product);
                  },
                  child: Text((index + 1).toString(),style: TextStyle(fontSize: 10),))), // Serial Number
              DataCell(Container(
                width: 80,
                child: TypeAheadField<Product>(
                  textFieldConfiguration: TextFieldConfiguration(
                    controller: product.nameController,
                    style: TextStyle(fontSize: 10),

                  ),
                  suggestionsCallback: (query) async {

                    await controller.fetchProductSuggestions(query);
                    return controller.productSuggestions;
                  },
                  itemBuilder: (context, Product product) {
                    return ListTile(
                      title: Text(product.name,style: TextStyle(fontSize: 8),),
                      //subtitle: Text('${product.description}'),
                    );
                  },
                  onSuggestionSelected: (Product product1) async{
                    controller.addProductEntry();
                    /*product.selectedColorId.value="";
                    product.selectedColor.value="";
                  product.availableColorsIds.clear();
                  product.availableColors.clear();
                    product.selectedSizeId.value="";
                    product.selectedSize.value="";
                    product.availableSizesIds.clear();
                    product.availableSizes.clear();*/
                    // controller.addProductEntry(index);
                    product.selectedColorId.value="";
                    product.selectedColor.value="";
                    product.availableColorsIds.clear();
                    product.availableColors.clear();
                    product.selectedSizeId.value="";
                    product.selectedSize.value="";
                    product.availableSizesIds.clear();
                    product.availableSizes.clear();
                    await controller.fetchProductDetails(product1.id.toString(),product);
                    controller.selectedProduct.value = product1.name;
                    product.nameController.text = product1.name;
                    product.id=product1.id;
                    if (product.nameController.text != controller.productEntries[index-1].nameController.text) {
                      product.quantityController.clear();
                      product.rateController.clear();
                      product.discountController.clear();
                      // Empty all fields of the current product
                      //  product.nameController.clear();
                      // product.id = null; // Or any default value if required
                      // Reset other fields as needed (e.g., product.descriptionController.clear() if you have a description field)
                    }

                    Get.snackbar("Selected", "You selected ${product1.name}");
                  },
                ),
              )),
              DataCell(
                Obx(() => DropdownButtonFormField<String>(
                  value: product.selectedColor.value.isNotEmpty
                      ? product.selectedColor.value
                      : null,
                  hint: Text("Select Color",style: TextStyle(fontSize: 10),),
                  style: TextStyle(fontSize: 10,color: Colors.black),
                  items: product.availableColors
                      .map((color) => DropdownMenuItem(
                    value: color,
                    child: Text(color),
                  ))
                      .toList(),
                  onChanged: (value)async {
                    product.availableSizes.clear();
                    product.availableSizesIds.clear();
                    product.selectedSize.value="";
                    product.selectedSizeId.value="";
                    int selectedIndex = product.availableColors.indexOf(value);
                    await controller.fetchSizesForColors(product.id,product,product.availableColorsIds[selectedIndex]);
                    if (value != null && value != product.selectedColor.value) {
                      product.selectedColor.value = value;
                      //int selectedIndex = product.availableColors.indexOf(value);
                      product.selectedColorId.value=product.availableColorsIds[selectedIndex];

                      // Refresh available sizes based on the selected color
                      /* product.availableSizes.assignAll(
                          product.colorToSizeMapping[value] ?? []);

                      // Automatically select the first available size if any exist
                      product.selectedSize.value =
                      product.availableSizes.isNotEmpty
                          ? product.availableSizes.first
                          : "";*/
                    }
                  },
                )),
              ),

              DataCell(
                Obx(() => DropdownButtonFormField<String>(
                  value: product.selectedSize.value.isNotEmpty
                      ? product.selectedSize.value
                      : null,
                  hint: Text("Select Size",style: TextStyle(fontSize: 10),),
                  style: TextStyle(fontSize: 10,color: Colors.black),
                  items: product.availableSizes
                      .map((size) => DropdownMenuItem(
                    value: size,
                    child: Text(size),
                  ))
                      .toList(),
                  onChanged: (value) {
                    if (value != null && value != product.selectedSize.value) {
                      product.selectedSize.value = value;
                      int selectedIndex = product.availableSizes.indexOf(value);
                      product.selectedSizeId.value=product.availableSizesIds[selectedIndex];
                    }
                  },
                )),
              ),


              DataCell(TextField(
                controller: product.discountController,
                keyboardType: TextInputType.number,
                style: TextStyle(fontSize: 10),
                decoration: InputDecoration(
                  hintText: 'Discount',
                  hintStyle: TextStyle(fontSize: 10),
                ),

              )),
              DataCell(TextField(
                controller: product.quantityController,
                keyboardType: TextInputType.number,
                style: TextStyle(fontSize: 10),
                decoration: InputDecoration(hintText: 'Quantity',hintStyle: TextStyle(fontSize: 10),),
              )),
              DataCell(TextField(
                controller: product.rateController,
                keyboardType: TextInputType.number,
                style: TextStyle(fontSize: 10),
                decoration: InputDecoration(hintText: 'Rate',hintStyle: TextStyle(fontSize: 10),),
              )),
              DataCell(
                Padding(
                  padding:  EdgeInsets.only(top: 10),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.start,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      InkWell(
                          onTap: (){
                            controller.duplicateProductEntry(index);
                          },
                          child: Icon(Icons.copy, color: Colors.blue,size: 15,)),
                      InkWell(
                          onTap: (){
                            controller.deleteProductEntry(index);
                          },
                          child: InkWell(child: Icon(Icons.delete, color: Colors.red,size: 15,)))
                      /*IconButton(
                        icon: Icon(Icons.copy, color: Colors.blue),
                        onPressed: () => controller.duplicateProductEntry(index),
                      ),
                      IconButton(
                        icon: Icon(Icons.delete, color: Colors.red),
                        onPressed: () => controller.deleteProductEntry(index),
                      ),*/
                    ],
                  ),
                ),
              ),
            ],
          );
        }).toList(),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    controller.loadOrderDetails(widget.orderId);
    controller.orderNumber.value=widget.orderId;

    return Scaffold(
      appBar: AppBar(title: Text("Edit Order")),
      body: Obx(() {
        if (controller.isLoading.value) {
          return Center(child: CircularProgressIndicator());
        }

        return Padding(
          padding: const EdgeInsets.only(left: 10,right: 10),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text("Order No: ${widget.orderId}",
                  style: TextStyle(fontWeight: FontWeight.bold,fontSize: 10)),
              SizedBox(height: 10),
              _buildCustomerDropdown(),
              SizedBox(height: 10),

              // Customer Dropdown



                Column(

                  children: [
                    _buildProductTable(),
                    SizedBox(height: 20),
                  ],
                ),

              ElevatedButton(
                onPressed: ()async{
                  if(controller.productEntries.length>1){
                    await controller.removeEmptyProductEntries();
                  }
                  if (controller.selectedCustomer.value.isNotEmpty){
                    for (var product in controller.productEntries) {
                      if (product.selectedSize.value.isEmpty || product.selectedColor.value.isEmpty) {
                        Get.snackbar("Validation Error", "Please fill all product details (Size and Color).");
                        return; // Stop execution if any product has missing details
                      }
                    }
                    controller.processOrder();
                    Get.to(ProductEditDetailPage());
                  }else{
                    Get.snackbar('Error', 'Please Select Customer');
                  }

                },
                child: Text("Process",style: TextStyle(fontSize: 10),),
              ),
            ],
          ),
        );
      }),
    );
  }
}
