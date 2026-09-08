class ApiConstants {
  ApiConstants._();

  // Live backend (Render) -- used for the deployed web build.
  static const String baseUrl = "https://growthx-backend-2ihu.onrender.com";

  // Local dev alternatives -- swap the line above for one of these while
  // developing against your own machine's backend instead of the live one.

  // Windows / Chrome (local backend)
  // static const String baseUrl = "http://127.0.0.1:8000";

  // Android Emulator (local backend)
  // static const String baseUrl = "http://10.0.2.2:8000";

  // Physical Device (local backend)
  // static const String baseUrl = "http://YOUR_IP:8000";
}
