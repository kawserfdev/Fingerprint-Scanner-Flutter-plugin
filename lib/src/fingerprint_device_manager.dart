import 'dart:async';
import 'dart:io';
import 'package:flutter/services.dart';

enum FingerprintDeviceType {
  biometric,
  aratek,
  alternative,
  none
}

class FingerprintDeviceManager {
  // Using your existing channel for biometric
  static const MethodChannel _biometricChannel = MethodChannel('flutter_fingerprint_scanner');
  // New channels for additional devices
  static const MethodChannel _aratekChannel = MethodChannel('aratek_fingerprint');
  static const MethodChannel _alternativeChannel = MethodChannel('alternative_fingerprint');
  
  static FingerprintDeviceType? _currentDeviceType;
  static bool _isInitialized = false;
  static String _deviceInfo = '';

  /// Initialize and detect available fingerprint devices in priority order
  static Future<FingerprintDeviceType> initializeDevice() async {
    if (_isInitialized && _currentDeviceType != null) {
      print('Device already initialized: $_deviceInfo');
      return _currentDeviceType!;
    }

    print('Starting fingerprint device detection...');

    try {
      // 1. First Priority: Check BiometricFingerPrint Device
      print('Checking biometric device...');
      if (await _checkBiometricDevice()) {
        _currentDeviceType = FingerprintDeviceType.biometric;
        _deviceInfo = 'Built-in Biometric Fingerprint';
        _isInitialized = true;
        print('✅ Using: $_deviceInfo');
        return _currentDeviceType!;
      }

      // 2. Second Priority: Check Aratek Android POS Fingerprint Device
      print('Checking Aratek device...');
      if (await _checkAratekDevice()) {
        _currentDeviceType = FingerprintDeviceType.aratek;
        _deviceInfo = 'Aratek Android POS Fingerprint Device';
        _isInitialized = true;
        print('✅ Using: $_deviceInfo');
        return _currentDeviceType!;
      }

      // 3. Third Priority: Check Alternative Fingerprint Device
      print('Checking alternative device...');
      if (await _checkAlternativeDevice()) {
        _currentDeviceType = FingerprintDeviceType.alternative;
        _deviceInfo = 'Alternative Fingerprint Device';
        _isInitialized = true;
        print('✅ Using: $_deviceInfo');
        return _currentDeviceType!;
      }

      // No device found
      _currentDeviceType = FingerprintDeviceType.none;
      _deviceInfo = 'No Fingerprint Device Available';
      _isInitialized = true;
      print('❌ $_deviceInfo');
      return _currentDeviceType!;

    } catch (e) {
      print('❌ Error initializing fingerprint device: $e');
      _currentDeviceType = FingerprintDeviceType.none;
      _deviceInfo = 'Device initialization failed: $e';
      _isInitialized = true;
      return _currentDeviceType!;
    }
  }

  static Future<bool> _checkBiometricDevice() async {
    try {
      if (!Platform.isAndroid && !Platform.isIOS) {
        return false;
      }

      final result = await _biometricChannel.invokeMethod('getAvailableBiometrics');
      if (result != null && result is List && result.isNotEmpty) {
        print('Biometric types available: $result');
        return true;
      }
      return false;
    } catch (e) {
      print('Biometric device check failed: $e');
      return false;
    }
  }

  static Future<bool> _checkAratekDevice() async {
    try {
      if (!Platform.isAndroid) {
        print('Aratek device only supported on Android');
        return false;
      }

      final result = await _aratekChannel.invokeMethod('isDeviceAvailable');
      return result == true;
    } catch (e) {
      print('Aratek device check failed: $e');
      return false;
    }
  }

  static Future<bool> _checkAlternativeDevice() async {
    try {
      if (!Platform.isAndroid) {
        return false;
      }

      final result = await _alternativeChannel.invokeMethod('isDeviceAvailable');
      return result == true;
    } catch (e) {
      print('Alternative device check failed: $e');
      return false;
    }
  }

  /// Authenticate using the available device
  static Future<Map<String, dynamic>> authenticate({
    required String reason,
    bool useErrorDialogs = true,
    bool stickyAuth = false,
  }) async {
    if (!_isInitialized) {
      await initializeDevice();
    }

    if (!isDeviceAvailable) {
      return {
        'success': false,
        'error': 'No fingerprint device available',
        'deviceType': 'none'
      };
    }

    print('Authenticating with: $_deviceInfo');

    try {
      switch (_currentDeviceType!) {
        case FingerprintDeviceType.biometric:
          return await _authenticateWithBiometric(reason, useErrorDialogs, stickyAuth);
        case FingerprintDeviceType.aratek:
          return await _authenticateWithAratek(reason);
        case FingerprintDeviceType.alternative:
          return await _authenticateWithAlternative(reason);
        case FingerprintDeviceType.none:
          return {
            'success': false,
            'error': 'No fingerprint device available',
            'deviceType': 'none'
          };
      }
    } catch (e) {
      return {
        'success': false,
        'error': 'Authentication failed: $e',
        'deviceType': _currentDeviceType.toString().split('.').last
      };
    }
  }

  static Future<Map<String, dynamic>> _authenticateWithBiometric(
      String reason, bool useErrorDialogs, bool stickyAuth) async {
    try {
      final result = await _biometricChannel.invokeMethod('authenticate', {
        'localizedFallbackTitle': reason,
        'useErrorDialogs': useErrorDialogs,
        'stickyAuth': stickyAuth,
      });

      return {
        'success': result == true,
        'error': result == true ? null : 'Biometric authentication failed',
        'deviceType': 'biometric'
      };
    } catch (e) {
      return {
        'success': false,
        'error': 'Biometric authentication error: $e',
        'deviceType': 'biometric'
      };
    }
  }

  static Future<Map<String, dynamic>> _authenticateWithAratek(String reason) async {
    try {
      final result = await _aratekChannel.invokeMethod('authenticate', {
        'reason': reason,
      });

      if (result is Map) {
        return Map<String, dynamic>.from(result)..['deviceType'] = 'aratek';
      }

      return {
        'success': false,
        'error': 'Invalid response from Aratek device',
        'deviceType': 'aratek'
      };
    } catch (e) {
      return {
        'success': false,
        'error': 'Aratek authentication error: $e',
        'deviceType': 'aratek'
      };
    }
  }

  static Future<Map<String, dynamic>> _authenticateWithAlternative(String reason) async {
    try {
      final result = await _alternativeChannel.invokeMethod('authenticate', {
        'reason': reason,
      });

      if (result is Map) {
        return Map<String, dynamic>.from(result)..['deviceType'] = 'alternative';
      }

      return {
        'success': false,
        'error': 'Invalid response from alternative device',
        'deviceType': 'alternative'
      };
    } catch (e) {
      return {
        'success': false,
        'error': 'Alternative authentication error: $e',
        'deviceType': 'alternative'
      };
    }
  }

  // Getters and utility methods
  static bool get isDeviceAvailable => 
      _currentDeviceType != null && _currentDeviceType != FingerprintDeviceType.none;

  static FingerprintDeviceType? get currentDeviceType => _currentDeviceType;

  static String get deviceInfo => _deviceInfo;

  static void reset() {
    _isInitialized = false;
    _currentDeviceType = null;
    _deviceInfo = '';
    print('Device manager reset');
  }

  static String getDeviceTypeString() {
    if (_currentDeviceType == null) return 'Not initialized';
    return _currentDeviceType.toString().split('.').last.toUpperCase();
  }
}