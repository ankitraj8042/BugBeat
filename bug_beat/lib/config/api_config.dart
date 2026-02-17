/// API Configuration for Bug Beat
///
/// This file contains the API base URL configuration.
/// When running on physical device, the app will connect to your PC's backend.

class ApiConfig {
  /// Your PC's IP Address (from ipconfig)
  static const String pcIpAddress = '10.140.3.147';

  /// Base URL for API requests
  static String get baseUrl => 'http://$pcIpAddress:5000';

  /// For debugging - prints current API configuration
  static void printConfig() {
    print('🌐 API Base URL: $baseUrl');
  }
}
