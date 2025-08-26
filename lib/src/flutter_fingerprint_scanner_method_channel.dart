import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

import 'models/fingerprint_result.dart';
import 'models/scanner_status.dart';
import 'models/scanner_config.dart';
import 'flutter_fingerprint_scanner_platform_interface.dart';

/// An implementation of [FlutterFingerprintScannerPlatform] that uses method channels.
class MethodChannelFlutterFingerprintScanner extends FlutterFingerprintScannerPlatform {
  /// The method channel used to interact with the native platform.
  @visibleForTesting
  static const MethodChannel methodChannel = MethodChannel('flutter_fingerprint_scanner');

  @override
  Future<bool> initialize(ScannerConfig config) async {
    try {
      final result = await methodChannel.invokeMethod<bool>(
        'initialize',
        config.toMap(),
      );
      return result ?? false;
    } catch (e) {
      debugPrint('Error initializing scanner: $e');
      return false;
    }
  }

  @override
  Future<ScannerStatus> getStatus() async {
    try {
      final result = await methodChannel.invokeMethod<String>('getStatus');
      return ScannerStatusExtension.fromString(result ?? 'error');
    } catch (e) {
      debugPrint('Error getting scanner status: $e');
      return ScannerStatus.error;
    }
  }

  @override
  Future<FingerprintResult> scanFingerprint() async {
    try {
      final result = await methodChannel.invokeMethod<Map<Object?, Object?>>(
        'scanFingerprint',
      );
      
      if (result != null) {
        return FingerprintResult.fromMap(Map<String, dynamic>.from(result));
      }
      
      return const FingerprintResult(
        success: false,
        errorMessage: 'No result received from platform',
      );
    } catch (e) {
      debugPrint('Error scanning fingerprint: $e');
      return FingerprintResult(
        success: false,
        errorMessage: 'Scan failed: ${e.toString()}',
      );
    }
  }

  @override
  Future<bool> stopScanning() async {
    try {
      final result = await methodChannel.invokeMethod<bool>('stopScanning');
      return result ?? false;
    } catch (e) {
      debugPrint('Error stopping scan: $e');
      return false;
    }
  }

  @override
  Future<bool> dispose() async {
    try {
      final result = await methodChannel.invokeMethod<bool>('dispose');
      return result ?? false;
    } catch (e) {
      debugPrint('Error disposing scanner: $e');
      return false;
    }
  }

  @override
  Future<bool> isBiometricAvailable() async {
    try {
      final result = await methodChannel.invokeMethod<bool>('isBiometricAvailable');
      return result ?? false;
    } catch (e) {
      debugPrint('Error checking biometric availability: $e');
      return false;
    }
  }

  @override
  Future<List<String>> getAvailableDevices() async {
    try {
      final result = await methodChannel.invokeMethod<List<Object?>>('getAvailableDevices');
      if (result != null) {
        return result.cast<String>();
      }
      return [];
    } catch (e) {
      debugPrint('Error getting available devices: $e');
      return [];
    }
  }

  @override
  Future<double> compareTemplates(String template1, String template2) async {
    try {
      final result = await methodChannel.invokeMethod<double>(
        'compareTemplates',
        {
          'template1': template1,
          'template2': template2,
        },
      );
      return result ?? 0.0;
    } catch (e) {
      debugPrint('Error comparing templates: $e');
      return 0.0;
    }
  }

  @override
  Future<bool> setConfig(ScannerConfig config) async {
    try {
      final result = await methodChannel.invokeMethod<bool>(
        'setConfig',
        config.toMap(),
      );
      return result ?? false;
    } catch (e) {
      debugPrint('Error setting config: $e');
      return false;
    }
  }

  @override
  Future<Map<String, dynamic>> getDeviceInfo() async {
    try {
      final result = await methodChannel.invokeMethod<Map<Object?, Object?>>('getDeviceInfo');
      if (result != null) {
        return Map<String, dynamic>.from(result);
      }
      return {};
    } catch (e) {
      debugPrint('Error getting device info: $e');
      return {};
    }
  }
}