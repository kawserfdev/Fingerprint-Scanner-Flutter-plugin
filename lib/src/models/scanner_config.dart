/// Configuration options for the fingerprint scanner
class ScannerConfig {
  /// Timeout for scanning operations in milliseconds
  final int timeoutMs;
  
  /// Minimum quality threshold (0-100)
  final int qualityThreshold;
  
  /// Whether to capture image data
  final bool captureImage;
  
  /// Whether to generate template data
  final bool generateTemplate;
  
  /// Image resolution width
  final int? imageWidth;
  
  /// Image resolution height  
  final int? imageHeight;
  
  /// Image DPI setting
  final int? imageDpi;
  
  /// Scanner device type/vendor
  final ScannerType scannerType;
  
  /// Additional vendor-specific options
  final Map<String, dynamic>? vendorOptions;

  const ScannerConfig({
    this.timeoutMs = 30000,
    this.qualityThreshold = 60,
    this.captureImage = true,
    this.generateTemplate = true,
    this.imageWidth,
    this.imageHeight,
    this.imageDpi,
    this.scannerType = ScannerType.auto,
    this.vendorOptions,
  });

  /// Creates ScannerConfig from a map
  factory ScannerConfig.fromMap(Map<String, dynamic> map) {
    return ScannerConfig(
      timeoutMs: map['timeoutMs'] ?? 30000,
      qualityThreshold: map['qualityThreshold'] ?? 60,
      captureImage: map['captureImage'] ?? true,
      generateTemplate: map['generateTemplate'] ?? true,
      imageWidth: map['imageWidth'],
      imageHeight: map['imageHeight'],
      imageDpi: map['imageDpi'],
      scannerType: ScannerType.fromString(map['scannerType'] ?? 'auto'),
      vendorOptions: map['vendorOptions'],
    );
  }

  /// Converts ScannerConfig to a map
  Map<String, dynamic> toMap() {
    return {
      'timeoutMs': timeoutMs,
      'qualityThreshold': qualityThreshold,
      'captureImage': captureImage,
      'generateTemplate': generateTemplate,
      'imageWidth': imageWidth,
      'imageHeight': imageHeight,
      'imageDpi': imageDpi,
      'scannerType': scannerType.name,
      'vendorOptions': vendorOptions,
    };
  }
}

/// Supported scanner types
enum ScannerType {
  /// Auto-detect scanner type
  auto,
  
  /// Aratek scanner devices
  aratek,
  
  /// Generic Android biometric scanner
  androidBiometric,
  
  /// Custom/generic scanner
  generic,
}

/// Extension for ScannerType
extension ScannerTypeExtension on ScannerType {
  String get name {
    switch (this) {
      case ScannerType.auto:
        return 'auto';
      case ScannerType.aratek:
        return 'aratek';
      case ScannerType.androidBiometric:
        return 'android_biometric';
      case ScannerType.generic:
        return 'generic';
    }
  }

  static ScannerType fromString(String type) {
    switch (type) {
      case 'auto':
        return ScannerType.auto;
      case 'aratek':
        return ScannerType.aratek;
      case 'android_biometric':
        return ScannerType.androidBiometric;
      case 'generic':
        return ScannerType.generic;
      default:
        return ScannerType.auto;
    }
  }
}