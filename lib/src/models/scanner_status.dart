/// Represents the current status of the fingerprint scanner
enum ScannerStatus {
  /// Scanner is not initialized
  notInitialized,
  
  /// Scanner is initializing
  initializing,
  
  /// Scanner is ready for scanning
  ready,
  
  /// Scanner is currently scanning
  scanning,
  
  /// Scanner encountered an error
  error,
  
  /// Scanner is disconnected
  disconnected,
  
  /// Scanner is busy with another operation
  busy,
}

/// Extension to convert ScannerStatus to/from string
extension ScannerStatusExtension on ScannerStatus {
  String get name {
    switch (this) {
      case ScannerStatus.notInitialized:
        return 'not_initialized';
      case ScannerStatus.initializing:
        return 'initializing';
      case ScannerStatus.ready:
        return 'ready';
      case ScannerStatus.scanning:
        return 'scanning';
      case ScannerStatus.error:
        return 'error';
      case ScannerStatus.disconnected:
        return 'disconnected';
      case ScannerStatus.busy:
        return 'busy';
    }
  }

  static ScannerStatus fromString(String status) {
    switch (status) {
      case 'not_initialized':
        return ScannerStatus.notInitialized;
      case 'initializing':
        return ScannerStatus.initializing;
      case 'ready':
        return ScannerStatus.ready;
      case 'scanning':
        return ScannerStatus.scanning;
      case 'error':
        return ScannerStatus.error;
      case 'disconnected':
        return ScannerStatus.disconnected;
      case 'busy':
        return ScannerStatus.busy;
      default:
        return ScannerStatus.error;
    }
  }
}