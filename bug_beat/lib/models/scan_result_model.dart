import '../utils/pest_info.dart';

class ScanResult {
  final String id;
  final String userId;
  final List<DetectedPest> detectedPests;
  final DateTime timestamp;
  final double? latitude;
  final double? longitude;
  final String? address;
  final double recordingDuration;
  final String? preventionTips;

  ScanResult({
    required this.id,
    required this.userId,
    required this.detectedPests,
    required this.timestamp,
    this.latitude,
    this.longitude,
    this.address,
    required this.recordingDuration,
    this.preventionTips,
  });

  factory ScanResult.fromJson(Map<String, dynamic> json) {
    return ScanResult(
      id: json['_id'] ?? json['id'] ?? '',
      userId: json['userId'] ?? '',
      detectedPests: (json['detectedPests'] as List?)
              ?.map((pest) => DetectedPest.fromJson(pest))
              .toList() ??
          [],
      timestamp: json['timestamp'] != null
          ? DateTime.parse(json['timestamp'])
          : DateTime.now(),
      latitude: json['latitude']?.toDouble(),
      longitude: json['longitude']?.toDouble(),
      address: json['address'],
      recordingDuration: json['recordingDuration']?.toDouble() ?? 0.0,
      preventionTips: json['preventionTips'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'userId': userId,
      'detectedPests': detectedPests.map((pest) => pest.toJson()).toList(),
      'timestamp': timestamp.toIso8601String(),
      'latitude': latitude,
      'longitude': longitude,
      'address': address,
      'recordingDuration': recordingDuration,
      'preventionTips': preventionTips,
    };
  }

  // Get the primary detected pest (highest confidence)
  DetectedPest? get primaryPest {
    if (detectedPests.isEmpty) return null;
    return detectedPests.reduce((a, b) => a.confidence > b.confidence ? a : b);
  }
}

class DetectedPest {
  final String pestType;
  final double confidence;
  final String displayName;

  DetectedPest({
    required this.pestType,
    required this.confidence,
    String? displayName,
  }) : displayName = displayName ?? _formatPestName(pestType);

  factory DetectedPest.fromJson(Map<String, dynamic> json) {
    return DetectedPest(
      pestType: json['pestType'] ?? '',
      confidence: json['confidence']?.toDouble() ?? 0.0,
      displayName: json['displayName'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'pestType': pestType,
      'confidence': confidence,
      'displayName': displayName,
    };
  }

  // Format pest name for display (capitalize first letter)
  static String _formatPestName(String pestType) {
    if (pestType.isEmpty) return 'Unknown';
    return pestType[0].toUpperCase() + pestType.substring(1);
  }

  // Get confidence percentage as string
  String get confidencePercentage => '${(confidence * 100).toStringAsFixed(1)}%';
  
  // Get localized name (requires pest_info.dart import)
  String getLocalizedName(String language) {
    try {
      final info = PestDatabase.getInfo(pestType);
      if (info != null) {
        return info.getName(language);
      }
    } catch (e) {
      // Fallback if pest_info not imported
    }
    return displayName;
  }
  
  // Check if beneficial
  bool get isBeneficial {
    try {
      return PestDatabase.isBeneficial(pestType);
    } catch (e) {
      return false;
    }
  }
  
  // Get warning message
  String getWarningMessage(String language) {
    try {
      final info = PestDatabase.getInfo(pestType);
      if (info != null) {
        return info.getWarningMessage(language);
      }
    } catch (e) {
      // Fallback
    }
    return isBeneficial 
        ? '⚠️ This is a beneficial insect! Do NOT kill.'
        : '🚨 This is a harmful pest. Control needed.';
  }
}
