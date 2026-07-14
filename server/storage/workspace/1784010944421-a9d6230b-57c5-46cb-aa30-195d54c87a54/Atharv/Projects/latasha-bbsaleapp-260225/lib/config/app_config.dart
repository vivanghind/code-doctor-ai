class AppConfig {
  // Base URL for the API
  static const String baseUrl = "https://latasha.reyank.in/api";

  // Authentication Endpoints
  static const String loginEndpoint = "$baseUrl/ap_user_login_so";
  static const String logoutEndpoint = "$baseUrl/ap_user_logout_so";
  static const String resetUser = "$baseUrl/ap_user_reset_so";
  static const String resetOrder = "$baseUrl/ap_s_all_user_order_so";
  static const String resetAllOrderMainShow = "$baseUrl/ap_s_all_user_main_order_processor_so";
  static const String insertCustomer = "$baseUrl/ap_customer_insert_so";
  static const String generateBill = "$baseUrl/ap_bill_no_generator_so";

  // Product Endpoints
  static const String newProductEndpoint = "$baseUrl/products/new";
  static const String orderListEndpoint = "$baseUrl/products/orders";

  // Other Common Configurations
  static const int requestTimeout = 30; // API timeout in seconds
}
