import 'dart:async';
import 'package:flutter/foundation.dart';
import 'models/fingerprint_result.dart';
import 'models/scanner_status.dart';
import 'models/scanner_config.dart';
import 'flutter_fingerprint_scanner_platform_interface.dart';

/// Main class for fingerprint scanning operations
/// 
/// Provides a simple, high-level API for fingerprint scanning functionality
/// including initialization, scanning, and device management.
class FingerprintScanner {
  static final FingerprintScanner _instance = FingerprintScanner._internal();
  
  /// Get the singleton instance of FingerprintScanner
  factory FingerprintScanner() => _instance;
  
  FingerprintScanner._internal();

  /// Stream controller for status changes
  final StreamController<ScannerStatus> _statusController = 
      StreamController<ScannerStatus>.broadcast();

  /// Stream of scanner status changes
  Stream<ScannerStatus> get statusStream => _statusController.stream;

  ScannerStatus _currentStatus = ScannerStatus.notInitialized;
  ScannerConfig? _currentConfig;

  /// Get the current scanner status
  ScannerStatus get currentStatus => _currentStatus;

  /// Get the current scanner configuration
  ScannerConfig? get currentConfig => _currentConfig;

  /// Initialize the fingerprint scanner
  /// 
  /// [config] - Configuration options for the scanner
  /// Returns true if initialization was successful
  Future<bool> initialize({ScannerConfig? config}) async {
    _updateStatus(ScannerStatus.initializing);
    
    final scannerConfig = config ?? const ScannerConfig();
    _currentConfig = scannerConfig;
    
    try {
      final result = await FlutterFingerprintScannerPlatform.instance
          .initialize(scannerConfig);
      
      if (result) {
        _updateStatus(ScannerStatus.ready);
      } else {
        _updateStatus(ScannerStatus.error);
      }
      
      return result;
    } catch (e) {
      _updateStatus(ScannerStatus.error);
      return false;
    }
  }

  /// Check if biometric authentication is available on the device
  Future<bool> isAvailable() async {
    try {
      return await FlutterFingerprintScannerPlatform.instance
          .isBiometricAvailable();
    } catch (e) {
      debugPrint('Error checking biometric availability: $e');
      return false;
    }
  }

  /// Get list of available scanner devices
  Future<List<String>> getAvailableDevices() async {
    try {
      return await FlutterFingerprintScannerPlatform.instance
          .getAvailableDevices();
    } catch (e) {
      debugPrint('Error getting available devices: $e');
      return [];
    }
  }

  /// Start fingerprint scanning
  /// 
  /// Returns a [FingerprintResult] containing scan results or error information
  Future<FingerprintResult> scanFingerprint() async {
    if (_currentStatus != ScannerStatus.ready) {
      return const FingerprintResult(
        success: false,
        errorMessage: 'Scanner not ready. Please initialize first.',
      );
    }

    _updateStatus(ScannerStatus.scanning);
    
    try {
      final result = await FlutterFingerprintScannerPlatform.instance
          .scanFingerprint();
      
      _updateStatus(ScannerStatus.ready);
      return result;
    } catch (e) {
      _updateStatus(ScannerStatus.error);
      return FingerprintResult(
        success: false,
        errorMessage: 'Scan failed: ${e.toString()}',
      );
    }
  }

  /// Stop the current scanning operation
  Future<bool> stopScanning() async {
    try {
      final result = await FlutterFingerprintScannerPlatform.instance
          .stopScanning();
      
      if (result && _currentStatus == ScannerStatus.scanning) {
        _updateStatus(ScannerStatus.ready);
      }
      
      return result;
    } catch (e) {
      debugPrint('Error stopping scan: $e');
      return false;
    }
  }

  /// Compare two fingerprint templates
  /// 
  /// Returns a similarity score between 0.0 and 1.0
  /// Higher scores indicate better matches
  Future<double> compareTemplates(String template1, String template2) async {
    try {
      return await FlutterFingerprintScannerPlatform.instance
          .compareTemplates(template1, template2);
    } catch (e) {
      debugPrint('Error comparing templates: $e');
      return 0.0;
    }
  }

  /// Update scanner configuration
  Future<bool> setConfig(ScannerConfig config) async {
    try {
      final result = await FlutterFingerprintScannerPlatform.instance
          .setConfig(config);
      
      if (result) {
        _currentConfig = config;
      }
      
      return result;
    } catch (e) {
      debugPrint('Error setting config: $e');
      return false;
    }
  }

  /// Get scanner device information
  Future<Map<String, dynamic>> getDeviceInfo() async {
    try {
      return await FlutterFingerprintScannerPlatform.instance
          .getDeviceInfo();
    } catch (e) {
      debugPrint('Error getting device info: $e');
      return {};
    }
  }

  /// Get the current scanner status from the platform
  Future<ScannerStatus> refreshStatus() async {
    try {
      final status = await FlutterFingerprintScannerPlatform.instance
          .getStatus();
      _updateStatus(status);
      return status;
    } catch (e) {
      _updateStatus(ScannerStatus.error);
      return ScannerStatus.error;
    }
  }

  /// Dispose of scanner resources and cleanup
  Future<bool> dispose() async {
    try {
      final result = await FlutterFingerprintScannerPlatform.instance
          .dispose();
      
      if (result) {
        _updateStatus(ScannerStatus.notInitialized);
      }
      _statusController.close();
      return result;
    } catch (e) {
      debugPrint('Error disposing scanner: $e');
      return false;
    }
  }

  /// Update the scanner status and notify listeners
  void _updateStatus(ScannerStatus newStatus) {
    if (_currentStatus != newStatus) {
      _currentStatus = newStatus;
      _statusController.add(newStatus);
    }
  }

}