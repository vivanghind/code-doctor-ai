import 'package:flutter/material.dart';
import 'package:mainapp/screens/login_screen.dart';
import 'package:mainapp/screens/view_edit_screen.dart';
import 'package:mainapp/services/api_service.dart';
import '../models/user_model.dart';
import '../services/database_service.dart';
import 'new_product_screen.dart';
// import 'edit_product_screen.dart';
import 'existing_product_screen.dart';
import 'package:mainapp/utils/device_info.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  _HomeScreenState createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  UserModel? user;
  String? productToken;
  String? deviceId;
  bool isLoading = true;

  @override
  void initState() {
    super.initState();
    _initializeData();
  }

  Future<void> _initializeData() async {
    print("🔹 Initializing HomeScreen Data...");
    await _loadUser();
    await _getDeviceId();
    // if (user != null && deviceId != null) {
    //   await _fetchProductToken();
    // }
    setState(() => isLoading = false);
  }

  Future<void> _loadUser() async {
    print("🔹 Loading user from database...");
    UserModel? storedUser = await DatabaseService.instance.getUser();

    if (storedUser != null) {
      print("✅ User Loaded: ${storedUser.username}, ID: ${storedUser.id}");
      setState(() {
        user = storedUser;
      });
    } else {
      print("❌ No user found in database.");
    }
  }

  Future<void> _getDeviceId() async {
    print("🔹 Fetching Device ID...");
    try {
      String? fetchedDeviceId = await DeviceInfo.getDeviceId();
      print("✅ Device ID Fetched: $fetchedDeviceId");
      setState(() {
        deviceId = fetchedDeviceId;
      });
    } catch (e) {
      print("❌ Error fetching device ID: $e");
    }
  }

  // Future<void> _fetchProductToken() async {
  //   if (user == null || deviceId == null) {
  //     print("⚠️ Skipping token fetch. User or Device ID is null.");
  //     return;
  //   }

  //   print(
  //       "🔹 Fetching Product Token for User ID: ${user!.id}, Device ID: $deviceId");

  //   String? token = await ApiService.fetchProductToken(user!.id, deviceId!);

  //   if (token != null) {
  //     print("✅ Product Token Fetched: $token");
  //     setState(() {
  //       productToken = token;
  //     });
  //   } else {
  //     print("❌ Token fetch failed, but API response was successful.");
  //   }
  // }

  Future<void> _logout() async {
    print("🔹 Logging out...");
    await DatabaseService.instance.logoutUser();
    print("✅ User logged out. Redirecting to login screen.");
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(builder: (context) => const LoginScreen()),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Home")),
      body: isLoading
          ? const Center(child: CircularProgressIndicator())
          : Padding(
              padding: const EdgeInsets.all(20.0),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  // if (user != null) ...[
                  //   Text("👤 Logged in as: ${user!.username}",
                  //       style: const TextStyle(
                  //           fontSize: 18, fontWeight: FontWeight.bold)),
                  //   Text("📱 Device ID: ${deviceId ?? 'Not Fetched'}",
                  //       style:
                  //           const TextStyle(fontSize: 16, color: Colors.grey)),
                  //   Text("🔑 Token: ${productToken ?? 'Fetching...'}",
                  //       style:
                  //           const TextStyle(fontSize: 16, color: Colors.green)),
                  // ],
                  // const SizedBox(height: 20),
                  if (user!.newProductCreation == 1)
                    _buildButton(
                      "New Product",
                      NewProductScreen(
                          token: productToken ?? "",
                          userId: user!.id.toString()),
                      requiresToken: true,
                    ),
                  if (user!.newProductCreation == 1)
                    _buildButton(
                      "Edit Product",
                      ViewEditScreen(userId: user!.id.toString()),
                    ),
                  if (user!.existingProductEdit == 1)
                    _buildButton("Existing Products", ExistingProductScreen()),
                  const SizedBox(height: 20),
                  _buildLogoutButton(),
                ],
              ),
            ),
    );
  }

  Widget _buildButton(String title, Widget screen,
      {bool requiresToken = false}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8.0, horizontal: 20),
      child: SizedBox(
        width: double.infinity,
        child: ElevatedButton(
          style: ElevatedButton.styleFrom(
            padding: const EdgeInsets.symmetric(vertical: 15),
            textStyle: const TextStyle(fontSize: 18),
          ),
          onPressed: () async {
            if (requiresToken) {
              print("🔹 Fetching new token for $title...");

              String? newToken =
                  await ApiService.fetchProductToken(user!.id, deviceId!);

              if (newToken != null) {
                print("✅ New Product Token Fetched: $newToken");

                Navigator.push(
                  context,
                  MaterialPageRoute(
                      builder: (context) => NewProductScreen(
                            token: newToken,
                            userId: user!.id.toString(),
                          )),
                );
              } else {
                print("❌ Failed to fetch new token.");
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                      content:
                          Text("Failed to fetch token. Please try again.")),
                );
              }
            } else {
              print("✅ Opening Screen: $title");
              Navigator.push(
                  context, MaterialPageRoute(builder: (context) => screen));
            }
          },
          child: Text(title),
        ),
      ),
    );
  }

  Widget _buildLogoutButton() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: SizedBox(
        width: double.infinity,
        child: ElevatedButton(
          style: ElevatedButton.styleFrom(
            backgroundColor: Colors.red,
            padding: const EdgeInsets.symmetric(vertical: 15),
            textStyle:
                const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
          ),
          onPressed: _logout,
          child: const Text("Logout"),
        ),
      ),
    );
  }
}
