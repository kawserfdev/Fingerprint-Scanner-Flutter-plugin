/// Represents the result of a fingerprint scanning operation
class FingerprintResult {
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
      errorMessage: map['errorMessage'],
      imageData: map['imageData'],
      templateData: map['templateData'],
      qualityScore: map['qualityScore'],
      scanId: map['scanId'],
      rawData: map['rawData'],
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

  @override
  String toString() {
    return 'FingerprintResult{success: $success, errorMessage: $errorMessage, qualityScore: $qualityScore}';
  }
}