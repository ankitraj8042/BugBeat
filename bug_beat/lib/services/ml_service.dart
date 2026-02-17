import 'dart:convert';
import 'dart:io';
import 'package:flutter/services.dart';
import 'package:http/http.dart' as http;
import '../models/scan_result_model.dart';
import '../config/api_config.dart';

class MLService {
  static String get baseUrl => ApiConfig.baseUrl;
  List<String>? _classNames;
  bool _isModelLoaded = false;

  bool get isModelLoaded => _isModelLoaded;

  // Load class names from backend
  Future<bool> loadModel() async {
    try {
      // Load class names from JSON (local fallback)
      final classNamesJson = await rootBundle.loadString('assets/ml/class_names.json');
      _classNames = List<String>.from(jsonDecode(classNamesJson));
      print('✓ Class names loaded: ${_classNames!.length} classes');

      // Check if backend ML model is available
      try {
        final response = await http.get(Uri.parse('$baseUrl/model/info'));
        if (response.statusCode == 200) {
          final data = jsonDecode(response.body);
          print('✓ Backend ML model: ${data['status']}');
        }
      } catch (e) {
        print('⚠ Backend ML check failed: $e (will use API anyway)');
      }

      _isModelLoaded = true;
      return true;
    } catch (e) {
      print('✗ Error loading model: $e');
      _isModelLoaded = false;
      return false;
    }
  }

  // Process audio file and run inference via backend API
  Future<List<DetectedPest>> predictFromAudio(String audioFilePath) async {
    if (!_isModelLoaded) {
      print('Model not loaded');
      return [];
    }

    try {
      // Prepare multipart request
      final request = http.MultipartRequest(
        'POST',
        Uri.parse('$baseUrl/predict'),
      );
      
      // No authentication needed in offline mode
      
      // Add audio file
      final audioFile = File(audioFilePath);
      if (!await audioFile.exists()) {
        print('❌ Audio file not found: $audioFilePath');
        return [];
      }

      request.files.add(
        await http.MultipartFile.fromPath('audio_file', audioFilePath),
      );

      print('📤 Sending audio to backend for prediction...');
      
      // Send request
      final streamedResponse = await request.send();
      final response = await http.Response.fromStream(streamedResponse);

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        print('✅ Prediction received: ${data['predictions'].length} results');
        
        // Parse predictions
        final predictions = data['predictions'] as List;
        return predictions.map((p) => DetectedPest(
          pestType: p['pestType'] as String,
          confidence: (p['confidence'] as num).toDouble(),
        )).toList();
      } else if (response.statusCode == 400) {
        // Backend error
        final errorData = jsonDecode(response.body);
        final errorDetail = errorData['detail'];
        
        print('⚠️ Backend error: $errorDetail');
        throw Exception('Error: $errorDetail');
      } else {
        print('❌ Prediction failed: ${response.statusCode} - ${response.body}');
        throw Exception('Prediction failed with status ${response.statusCode}');
      }
    } catch (e) {
      print('❌ Error during inference: $e');
      rethrow; // Re-throw to let UI handle it
    }
  }

  // Dispose resources
  void dispose() {
    _isModelLoaded = false;
  }
}
