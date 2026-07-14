// // ignore_for_file: library_private_types_in_public_api

// import 'package:flutter/material.dart';
// import 'package:mainapp/utils/device_info.dart';
// import '../mainapp/lib/models/product_model.dart';
// import '../mainapp/lib/services/api_service.dart';
// import '../mainapp/lib/services/database_service.dart';

// class NewProductScreen extends StatefulWidget {
//   final String token;
//   final String userId;

//   const NewProductScreen(
//       {super.key, required this.token, required this.userId});

//   @override
//   _NewProductScreenState createState() => _NewProductScreenState();
// }

// class _NewProductScreenState extends State<NewProductScreen> {
//   List<Company> companies = [];
//   List<Category> categories = [];
//   List<Subcategory> subcategories = [];
//   List<Map<String, dynamic>> colors = [];
//   List<Map<String, dynamic>> sizes = [];
//   List<Map<String, dynamic>> productDetails = [];

//   Company? selectedCompany;
//   Category? selectedCategory;
//   Subcategory? selectedSubcategory;
//   String? selectedColor;
//   String? selectedSize;
//   String? deviceId;

//   bool isLoading = false;
//   final TextEditingController productNameController = TextEditingController();

//   @override
//   void initState() {
//     super.initState();
//     _initializeScreen();
//   }

//   Future<void> _initializeScreen() async {
//     setState(() => isLoading = true);
//     deviceId = await DeviceInfo.getDeviceId();
//     await fetchCompanies();
//     setState(() => isLoading = false);
//   }

//   Future<void> fetchCompanies() async {
//     if (deviceId == null) return;
//     var response = await ApiService.fetchCompanies(widget.userId, deviceId!);
//     if (response != null && response.isNotEmpty) {
//       setState(() {
//         companies = response.map((c) => Company.fromJson(c)).toList();
//       });
//     }
//   }

//   Future<void> fetchCategories() async {
//     if (selectedCompany == null || deviceId == null) return;
//     var response = await ApiService.fetchCategories(
//         deviceId!, selectedCompany!.id.toString());
//     if (response != null) {
//       setState(() {
//         categories = response.map((c) => Category.fromJson(c)).toList();
//       });
//     }
//   }

//   Future<void> fetchSubcategories() async {
//     if (selectedCategory == null ||
//         selectedCompany == null ||
//         deviceId == null) {
//       return;
//     }
//     var response = await ApiService.fetchSubcategories(
//       deviceId!,
//       widget.userId,
//       selectedCategory!.id.toString(),
//       selectedCompany!.id.toString(),
//     );
//     if (response != null) {
//       setState(() {
//         subcategories = response;
//       });
//     }
//   }

//   Future<void> fetchSizes() async {
//     var response = await ApiService.fetchSizes(widget.userId, deviceId!);
//     if (response != null) {
//       setState(() {
//         sizes = response.take(10).toList();
//       });
//     }
//   }

//   Future<void> fetchColors() async {
//     var response = await ApiService.fetchColors(widget.userId, deviceId!);
//     if (response != null) {
//       setState(() {
//         colors = response;
//       });
//     }
//   }

//   /// **Automatically Adds Product When Size is Selected**
//   void addProductDetails() {
//     if (selectedColor != null && selectedSize != null) {
//       setState(() {
//         productDetails.add({
//           'product_name': productNameController.text,
//           'color_code': selectedColor,
//           'size_code': selectedSize,
//           'purchase_rate': '',
//           'selling_rate': '',
//           'roll_quantity': '',
//         });

//         // ✅ Clear only color & size selection for adding next combination
//         selectedColor = null;
//         selectedSize = null;
//       });
//     }
//   }

//   void deleteProductDetail(int index) {
//     setState(() {
//       productDetails.removeAt(index);
//     });
//   }

//   Future<void> sendDataToAPI() async {
//     bool success = await ApiService.insertNewProduct({
//       "product_no": widget.token,
//       "data": productDetails,
//     });

//     if (success) {
//       await DatabaseService.instance.deleteProductSo(widget.token);
//       await DatabaseService.instance.deleteProductDetails(widget.token);
//     }
//   }

//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       appBar: AppBar(title: Text("New Product - Token: ${widget.token}")),
//       body: SingleChildScrollView(
//         padding: const EdgeInsets.all(16.0),
//         child: Column(
//           crossAxisAlignment: CrossAxisAlignment.start,
//           children: [
//             // ✅ Company Dropdown
//             DropdownButtonFormField<Company>(
//               value: selectedCompany,
//               hint: const Text("Select Company"),
//               items: companies.map((company) {
//                 return DropdownMenuItem(
//                     value: company, child: Text(company.name));
//               }).toList(),
//               onChanged: (value) {
//                 setState(() {
//                   selectedCompany = value;
//                   categories.clear();
//                   subcategories.clear();
//                   selectedCategory = null;
//                   selectedSubcategory = null;
//                   productNameController.clear();
//                   selectedColor = null;
//                   selectedSize = null;
//                   productDetails.clear();
//                 });
//                 fetchCategories();
//               },
//             ),
//             const SizedBox(height: 16),

//             if (selectedCompany != null && categories.isNotEmpty)
//               DropdownButtonFormField<Category>(
//                 value: selectedCategory,
//                 hint: const Text("Select Category"),
//                 items: categories.map((category) {
//                   return DropdownMenuItem(
//                       value: category, child: Text(category.name));
//                 }).toList(),
//                 onChanged: (value) {
//                   setState(() {
//                     selectedCategory = value;
//                     subcategories.clear();
//                     selectedSubcategory = null;
//                     productNameController.clear();
//                     selectedColor = null;
//                     selectedSize = null;
//                     productDetails.clear();
//                   });
//                   fetchSubcategories();
//                 },
//               ),
//             const SizedBox(height: 16),

//             if (selectedCategory != null && subcategories.isNotEmpty)
//               DropdownButtonFormField<Subcategory>(
//                 value: selectedSubcategory,
//                 hint: const Text("Select Subcategory"),
//                 items: subcategories.map((subcategory) {
//                   return DropdownMenuItem(
//                       value: subcategory, child: Text(subcategory.name));
//                 }).toList(),
//                 onChanged: (value) {
//                   setState(() {
//                     selectedSubcategory = value;
//                     productNameController.clear();
//                     selectedColor = null;
//                     selectedSize = null;
//                     productDetails.clear();
//                   });
//                 },
//               ),
//             const SizedBox(height: 16),

//             if (selectedSubcategory != null)
//               TextField(
//                 controller: productNameController,
//                 decoration: InputDecoration(labelText: "Enter Product Name"),
//                 onChanged: (value) {
//                   setState(() {
//                     selectedColor = null;
//                     selectedSize = null;
//                     productDetails.clear();
//                   });
//                   fetchColors();
//                 },
//               ),
//             const SizedBox(height: 16),

//             if (productNameController.text.isNotEmpty && colors.isNotEmpty)
//               Wrap(
//                 spacing: 8,
//                 children: colors.map((color) {
//                   return ChoiceChip(
//                     label: Text(color['name'].toString()),
//                     selected: selectedColor == color['name'],
//                     onSelected: (selected) {
//                       setState(() {
//                         selectedColor = color['name'];
//                         selectedSize = null;
//                       });
//                       fetchSizes();
//                     },
//                   );
//                 }).toList(),
//               ),
//             const SizedBox(height: 16),

//             if (selectedColor != null && sizes.isNotEmpty)
//               Wrap(
//                 spacing: 8,
//                 children: sizes.map((size) {
//                   return ChoiceChip(
//                     label: Text(size['name'].toString()),
//                     selected: selectedSize == size['name'],
//                     onSelected: (selected) {
//                       setState(() {
//                         selectedSize = size['name'];
//                         addProductDetails();
//                       });
//                     },
//                   );
//                 }).toList(),
//               ),
//             const SizedBox(height: 16),

//             // ✅ Scrollable Table View with Delete Button Fixed
//             SingleChildScrollView(
//               scrollDirection: Axis.horizontal,
//               child: DataTable(
//                 columnSpacing: 16.0,
//                 headingRowColor: WidgetStateColor.resolveWith(
//                     (states) => Colors.blueGrey.shade100),
//                 columns: const [
//                   DataColumn(label: Text("Color")),
//                   DataColumn(label: Text("Size")),
//                   DataColumn(label: Text("Purchase Rate")),
//                   DataColumn(label: Text("Selling Rate")),
//                   DataColumn(label: Text("Roll Qty")),
//                   DataColumn(label: Text("Actions")),
//                 ],
//                 rows: productDetails.map((detail) {
//                   return DataRow(cells: [
//                     DataCell(Text(detail['color_code'])),
//                     DataCell(Text(detail['size_code'])),
//                     DataCell(TextField(keyboardType: TextInputType.number)),
//                     DataCell(TextField(keyboardType: TextInputType.number)),
//                     DataCell(TextField(keyboardType: TextInputType.number)),
//                     DataCell(IconButton(
//                         icon: Icon(Icons.delete),
//                         onPressed: () => deleteProductDetail(
//                             productDetails.indexOf(detail)))),
//                   ]);
//                 }).toList(),
//               ),
//             ),
//             const SizedBox(height: 20),

//             // ✅ OK Button
//             Center(
//                 child: ElevatedButton(
//                     onPressed: sendDataToAPI, child: Text("OK"))),
//           ],
//         ),
//       ),
//     );
//   }
// }
