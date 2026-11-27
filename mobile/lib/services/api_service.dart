
import 'dart:convert';
import 'package:http/http.dart' as http;

class ApiService {
  // Android emulator accesses the computer through 10.0.2.2
  static const String baseUrl = 'http://10.0.2.2:5000/api';

  // Common GET request
  static Future<Map<String, dynamic>> getData(String endpoint) async {
    final response = await http.get(
      Uri.parse('$baseUrl/$endpoint'),
    );

    if (response.statusCode == 200) {
      return jsonDecode(response.body) as Map<String, dynamic>;
    }

    throw Exception('API Error: ${response.statusCode}');
  }

  // Common PUT request
  static Future<Map<String, dynamic>> updateData(
    String endpoint,
    Map<String, dynamic> body,
  ) async {
    final response = await http.put(
      Uri.parse('$baseUrl/$endpoint'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode(body),
    );

    if (response.statusCode >= 200 &&
        response.statusCode < 300) {
      return jsonDecode(response.body) as Map<String, dynamic>;
    }

    throw Exception('API Error: ${response.statusCode}');
  }

  // Dashboard information
  static Future<Map<String, dynamic>> getDashboard() {
    return getData('dashboard');
  }

  // Energy consumption
  static Future<Map<String, dynamic>> getEnergy() {
    return getData('energy');
  }

  // Project settings
  static Future<Map<String, dynamic>> getSettings() {
    return getData('settings');
  }

  // Update project settings
  static Future<Map<String, dynamic>> updateSettings(
    Map<String, dynamic> settings,
  ) {
    return updateData('settings', settings);
  }

  // Common POST request
  static Future<Map<String, dynamic>> postData(
    String endpoint,
    Map<String, dynamic> body,
  ) async {
    final response = await http.post(
      Uri.parse('$baseUrl/$endpoint'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode(body),
    );

    if (response.statusCode >= 200 &&
        response.statusCode < 300) {
      return jsonDecode(response.body) as Map<String, dynamic>;
    }

    throw Exception('API Error: ${response.statusCode}');
  }

  // Send simulated sensor readings
  static Future<Map<String, dynamic>> sendSensorReading({
    required bool motionDetected,
    required double lightIntensity,
  }) {
    return postData('sensors', {
      'motionDetected': motionDetected,
      'lightIntensity': lightIntensity,
    });
  }

}
