import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/scan_result_model.dart';
import 'auth_service.dart';
import '../config/api_config.dart';

class ScanService {
  // Backend API URL from config (uses your PC's IP: 172.21.88.178)
  static String get baseUrl => ApiConfig.baseUrl;
  final AuthService _authService = AuthService();

  // Save scan result to MongoDB
  Future<Map<String, dynamic>> saveScanResult({
    required List<DetectedPest> detectedPests,
    required double latitude,
    required double longitude,
    String? address,
    required double recordingDuration,
  }) async {
    try {
      final token = await _authService.getToken();
      if (token == null) {
        return {'success': false, 'message': 'Not authenticated'};
      }

      final response = await http.post(
        Uri.parse('$baseUrl/scans'),
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token',
        },
        body: jsonEncode({
          'detectedPests': detectedPests.map((pest) => pest.toJson()).toList(),
          'latitude': latitude,
          'longitude': longitude,
          'address': address,
          'recordingDuration': recordingDuration,
          'timestamp': DateTime.now().toIso8601String(),
        }),
      );

      final data = jsonDecode(response.body);

      if (response.statusCode == 200 || response.statusCode == 201) {
        return {
          'success': true,
          'message': 'Scan saved successfully',
          'scan': data['scan'],
        };
      } else {
        return {'success': false, 'message': data['message'] ?? 'Failed to save scan'};
      }
    } catch (e) {
      return {'success': false, 'message': 'Network error: $e'};
    }
  }

  // Get all scan history for current user
  Future<List<ScanResult>> getScanHistory() async {
    try {
      final token = await _authService.getToken();
      if (token == null) {
        print('Not authenticated');
        return [];
      }

      final response = await http.get(
        Uri.parse('$baseUrl/scans'),
        headers: {
          'Authorization': 'Bearer $token',
        },
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        final scans = (data['scans'] as List)
            .map((scan) => ScanResult.fromJson(scan))
            .toList();
        
        // Sort by timestamp (most recent first)
        scans.sort((a, b) => b.timestamp.compareTo(a.timestamp));
        
        return scans;
      } else {
        print('Failed to fetch scan history');
        return [];
      }
    } catch (e) {
      print('Error fetching scan history: $e');
      return [];
    }
  }

  // Get a single scan by ID
  Future<ScanResult?> getScanById(String scanId) async {
    try {
      final token = await _authService.getToken();
      if (token == null) {
        return null;
      }

      final response = await http.get(
        Uri.parse('$baseUrl/scans/$scanId'),
        headers: {
          'Authorization': 'Bearer $token',
        },
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        return ScanResult.fromJson(data['scan']);
      } else {
        return null;
      }
    } catch (e) {
      print('Error fetching scan: $e');
      return null;
    }
  }

  // Delete a scan
  Future<bool> deleteScan(String scanId) async {
    try {
      final token = await _authService.getToken();
      if (token == null) {
        return false;
      }

      final response = await http.delete(
        Uri.parse('$baseUrl/scans/$scanId'),
        headers: {
          'Authorization': 'Bearer $token',
        },
      );

      return response.statusCode == 200;
    } catch (e) {
      print('Error deleting scan: $e');
      return false;
    }
  }
}
