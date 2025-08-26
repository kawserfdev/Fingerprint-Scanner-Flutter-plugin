import 'package:plugin_platform_interface/plugin_platform_interface.dart';
import 'models/fingerprint_result.dart';
import 'models/scanner_status.dart';
import 'models/scanner_config.dart';
import 'flutter_fingerprint_scanner_method_channel.dart';

/// The interface that implementations of flutter_fingerprint_scanner must implement.
abstract class FlutterFingerprintScannerPlatform extends PlatformInterface {
  /// Constructs a FlutterFingerprintScannerPlatform.
  FlutterFingerprintScannerPlatform() : super(token: _token);

  static final Object _token = Object();

  static FlutterFingerprintScannerPlatform _instance = 
      MethodChannelFlutterFingerprintScanner();

  /// The default instance of [FlutterFingerprintScannerPlatform] to use.
  static FlutterFingerprintScannerPlatform get instance => _instance;

  /// Platform-specific implementations should set this with their own
  /// platform-specific class that extends [FlutterFingerprintScannerPlatform] when
  /// they register themselves.
  static set instance(FlutterFingerprintScannerPlatform instance) {
    PlatformInterface.verifyToken(instance, _token);
    _instance = instance;
  }

  /// Initialize the fingerprint scanner with the given configuration
  Future<bool> initialize(ScannerConfig config) {
    throw UnimplementedError('initialize() has not been implemented.');
  }

  /// Get the current status of the scanner
  Future<ScannerStatus> getStatus() {
    throw UnimplementedError('getStatus() has not been implemented.');
  }

  /// Start a fingerprint scan
  Future<FingerprintResult> scanFingerprint() {
    throw UnimplementedError('scanFingerprint() has not been implemented.');
  }

  /// Stop the current scanning operation
  Future<bool> stopScanning() {
    throw UnimplementedError('stopScanning() has not been implemented.');
  }

  /// Release scanner resources
  Future<bool> dispose() {
    throw UnimplementedError('dispose() has not been implemented.');
  }

  /// Check if biometric authentication is available on the device
  Future<bool> isBiometricAvailable() {
    throw UnimplementedError('isBiometricAvailable() has not been implemented.');
  }

  /// Get list of available scanner devices
  Future<List<String>> getAvailableDevices() {
    throw UnimplementedError('getAvailableDevices() has not been implemented.');
  }

  /// Compare two fingerprint templates
  Future<double> compareTemplates(String template1, String template2) {
    throw UnimplementedError('compareTemplates() has not been implemented.');
  }

  /// Set scanner configuration
  Future<bool> setConfig(ScannerConfig config) {
    throw UnimplementedError('setConfig() has not been implemented.');
  }

  /// Get scanner device information
  Future<Map<String, dynamic>> getDeviceInfo() {
    throw UnimplementedError('getDeviceInfo() has not been implemented.');
  }
}