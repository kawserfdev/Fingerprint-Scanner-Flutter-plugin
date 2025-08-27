import 'package:equatable/equatable.dart';

/// Represents the result of a fingerprint scanning operation
class FingerprintResult extends Equatable {
  /// Whether the scan was successful
  final bool success;
  
  /// Error message if scan failed
  final String? errorMessage;
  
  /// Base64 encoded fingerprint image data
  final String? imageData;
  
  /// Template data for comparison/storage
  final String? templateData;
  
  /// Quality score of the fingerprint (0-100)
  final int? qualityScore;
  
  /// Unique identifier for the scan
  final String? scanId;
  
  /// Raw sensor data (if available)
  final Map<String, dynamic>? rawData;

  const FingerprintResult({
    required this.success,
    this.errorMessage,
    this.imageData,
    this.templateData,
    this.qualityScore,
    this.scanId,
    this.rawData,
  });

  /// Creates a FingerprintResult from a map
factory FingerprintResult.fromMap(Map<String, dynamic> map) {
  return FingerprintResult(
    success: map['success'] ?? false,
    errorMessage: map['errorMessage'] as String?,
    imageData: map['imageData'] as String?,
    templateData: map['templateData'] as String?,
    qualityScore: map['qualityScore'] as int?,
    scanId: map['scanId'] as String?,
    rawData: (map['rawData'] as Map?)?.cast<String, dynamic>(),
  );
}

  /// Converts the FingerprintResult to a map
  Map<String, dynamic> toMap() {
    return {
      'success': success,
      'errorMessage': errorMessage,
      'imageData': imageData,
      'templateData': templateData,
      'qualityScore': qualityScore,
      'scanId': scanId,
      'rawData': rawData,
    };
  }

  FingerprintResult copyWith({
    bool? success,
    String? errorMessage,
    String? imageData,
    String? templateData,
    int? qualityScore,
    String? scanId,
    Map<String, dynamic>? rawData,
  }) {
    return FingerprintResult(
      success: success ?? this.success,
      errorMessage: errorMessage ?? this.errorMessage,
      imageData: imageData ?? this.imageData,
      templateData: templateData ?? this.templateData,
      qualityScore: qualityScore ?? this.qualityScore,
      scanId: scanId ?? this.scanId,
      rawData: rawData ?? this.rawData,
    );
  }

  @override
  List<Object?> get props => [
        success,
        errorMessage,
        imageData,
        templateData,
        qualityScore,
        scanId,
        rawData,
      ];

  @override
  String toString() {
    return 'FingerprintResult{success: $success, errorMessage: $errorMessage, qualityScore: $qualityScore}';
  }
}