import 'package:get/get.dart';
import 'package:newbillingapp/views/home_screen.dart';
import '../database/db_helper.dart';
import '../services/api_services.dart';

class AuthController extends GetxController {
  Rx<Map<String, dynamic>?> currentUser = Rx<Map<String, dynamic>?>(null);

  @override
  void onInit() {
    super.onInit();
    checkUserSession();
  }

  // Check if there is a saved user session
  Future<void> checkUserSession() async {
    var userData = await DBHelper.getUser();
    print("saved user data $userData");
    if (userData != null) {
      currentUser.value = userData;
      Get.offAllNamed('/home');
    } else {
      Get.offAllNamed('/login');
    }
  }

  // Login function
  Future<void> login(String email, String password) async {
    try {
      // Call the login API
      var data = await ApiService.login(email, password);

      if (data != null && data['status'] == true) {
        // If login is successful, save user data to SQLite
        await DBHelper.saveUser({
          'id': data['user']['id'],
          'first_name': data['user']['first_name'],
          'last_name': data['user']['last_name'],
          'email': data['user']['email'],
          'token': data['token'],
          'resetmobile': data['user']['reset_mobile_data'],
        });

        // Set the current user data directly
        currentUser.value = {
          'id': data['user']['id'],
          'first_name': data['user']['first_name'],
          'last_name': data['user']['last_name'],
          'email': data['user']['email'],
          'token': data['token'],
          'resetmobile': data['user']['reset_mobile_data'],
        };
        print("reset value ${data['user']['reset_mobile_data'].toString()}");
        if(data['user']['reset_mobile_data'].toString()=="1"){

          resetUserSo();
        }

        // Navigate to home screen

      } else {
        // Handle invalid credentials or any error in the response
        Get.snackbar('Error', data != null ? 'Invalid credentials' : 'Something went wrong');
      }
    } catch (e) {
      // Handle unexpected errors (e.g., network issues)
      print("Login error: $e");
      Get.snackbar('Error', 'An error occurred. Please try again.');
    }
  }

  // Logout function
 /* Future<void> logout() async {
    if (currentUser.value != null) {
      // If user is logged in, call logout API
      await ApiService.logout(currentUser.value!['token']);
    }
    await DBHelper.deleteUser();  // Delete user from local database
    currentUser.value = null;  // Set current user to null
    Get.offAllNamed('/login');  // Redirect to login screen
  }*/
  Future<void> resetUserSo() async {
    //await ApiService.loadData(currentUser.value!['token'],currentUser.value!['id'].toString());
     ApiService.resetUserso(currentUser.value!['token']);
     ApiService.resetorderso(currentUser.value!['token'],currentUser.value!['id'].toString());
     ApiService.resetAllusermainProcessor(currentUser.value!['token']);
}}
