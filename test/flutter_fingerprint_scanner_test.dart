import '../lib/flutter_fingerprint_scanner.dart';
import '../lib/src/flutter_fingerprint_scanner_method_channel.dart';
import '../lib/src/flutter_fingerprint_scanner_platform_interface.dart';
import '../lib/src/models/fingerprint_result.dart';
import '../lib/src/models/scanner_config.dart';
import '../lib/src/models/scanner_status.dart';

class MockFlutterFingerprintScannerPlatform
    with MockPlatformInterfaceMixin
    implements FlutterFingerprintScannerPlatform {

  @override
  Future<bool> initialize(ScannerConfig config) => Future.value(true);

  @override
  Future<ScannerStatus> getStatus() => Future.value(ScannerStatus.ready);

  @override
  Future<FingerprintResult> scanFingerprint() => Future.value(
    const FingerprintResult(
      success: true,
      qualityScore: 85,
      scanId: 'test_scan_123',
    ),
  );

  @override
  Future<bool> stopScanning() => Future.value(true);

  @override
  Future<bool> dispose() => Future.value(true);

  @override
  Future<bool> isBiometricAvailable() => Future.value(true);

  @override
  Future<List<String>> getAvailableDevices() => 
      Future.value(['Android Biometric Scanner']);

  @override
  Future<double> compareTemplates(String template1, String template2) =>
      Future.value(0.95);

  @override
  Future<bool> setConfig(ScannerConfig config) => Future.value(true);

  @override
  Future<Map<String, dynamic>> getDeviceInfo() => Future.value({
    'deviceModel': 'Test Device',
    'androidVersion': '11',
    'hasFingerprint': true,
  });
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  
  final FlutterFingerprintScannerPlatform initialPlatform = 
      FlutterFingerprintScannerPlatform.instance;

  test('$MethodChannelFlutterFingerprintScanner is the default instance', () {
    expect(initialPlatform, isInstanceOf<MethodChannelFlutterFingerprintScanner>());
  });

  group('FingerprintScanner', () {
    late MockFlutterFingerprintScannerPlatform fakePlatform;
    late FingerprintScanner scanner;

    setUp(() {
      fakePlatform = MockFlutterFingerprintScannerPlatform();
      FlutterFingerprintScannerPlatform.instance = fakePlatform;
      scanner = FingerprintScanner();
    });

    tearDown(() {
      FlutterFingerprintScannerPlatform.instance = initialPlatform;
      scanner.dispose();
    });

    test('initialize returns true', () async {
      final result = await scanner.initialize();
      expect(result, true);
      expect(scanner.currentStatus, ScannerStatus.ready);
    });

    test('isAvailable returns true', () async {
      final result = await scanner.isAvailable();
      expect(result, true);
    });

    test('scanFingerprint returns successful result', () async {
      await scanner.initialize();
      final result = await scanner.scanFingerprint();
      expect(result.success, true);
      expect(result.qualityScore, 85);
      expect(result.scanId, 'test_scan_123');
    });

    test('getAvailableDevices returns device list', () async {
      final result = await scanner.getAvailableDevices();
      expect(result, ['Android Biometric Scanner']);
    });

    test('compareTemplates returns similarity score', () async {
      final result = await scanner.compareTemplates('template1', 'template2');
      expect(result, 0.95);
    });

    test('getDeviceInfo returns device information', () async {
      final result = await scanner.getDeviceInfo();
      expect(result['deviceModel'], 'Test Device');
      expect(result['androidVersion'], '11');
      expect(result['hasFingerprint'], true);
    });
  });

  group('ScannerConfig', () {
    test('creates config with default values', () {
      const config = ScannerConfig();
      expect(config.timeoutMs, 30000);
      expect(config.qualityThreshold, 60);
      expect(config.captureImage, true);
      expect(config.generateTemplate, true);
      expect(config.scannerType, ScannerType.auto);
    });

    test('creates config with custom values', () {
      const config = ScannerConfig(
        timeoutMs: 15000,
        qualityThreshold: 80,
        captureImage: false,
        scannerType: ScannerType.aratek,
      );
      expect(config.timeoutMs, 15000);
      expect(config.qualityThreshold, 80);
      expect(config.captureImage, false);
      expect(config.scannerType, ScannerType.aratek);
    });

    test('toMap and fromMap work correctly', () {
      const config = ScannerConfig(
        timeoutMs: 20000,
        qualityThreshold: 75,
        scannerType: ScannerType.androidBiometric,
      );
      
      final map = config.toMap();
      final recreatedConfig = ScannerConfig.fromMap(map);
      
      expect(recreatedConfig, config);
    });

    test('copyWith works correctly', () {
      const config = ScannerConfig();
      final newConfig = config.copyWith(timeoutMs: 10000);
      expect(newConfig.timeoutMs, 10000);
      expect(newConfig.qualityThreshold, config.qualityThreshold);
    });
  });

  group('FingerprintResult', () {
    test('creates successful result', () {
      const result = FingerprintResult(
        success: true,
        qualityScore: 90,
        scanId: 'test_123',
      );
      expect(result.success, true);
      expect(result.qualityScore, 90);
      expect(result.scanId, 'test_123');
    });

    test('creates failed result', () {
      const result = FingerprintResult(
        success: false,
        errorMessage: 'Scan failed',
      );
      expect(result.success, false);
      expect(result.errorMessage, 'Scan failed');
    });

    test('toMap and fromMap work correctly', () {
      const result = FingerprintResult(
        success: true,
        qualityScore: 85,
        scanId: 'test_456',
        imageData: 'base64_image_data',
        templateData: 'template_data',
      );
      
      final map = result.toMap();
      final recreatedResult = FingerprintResult.fromMap(map);
      
      expect(recreatedResult, result);
    });

    test('copyWith works correctly', () {
      const result = FingerprintResult(success: true);
      final newResult = result.copyWith(errorMessage: 'test error');
      expect(newResult.success, true);
      expect(newResult.errorMessage, 'test error');
    });
  });

  group('ScannerStatus', () {
    test('string conversions work correctly', () {
      expect(ScannerStatus.ready.name, 'ready');
      expect(ScannerStatus.scanning.name, 'scanning');
      expect(ScannerStatus.error.name, 'error');
      
      expect(ScannerStatusExtension.fromString('ready'), ScannerStatus.ready);
      expect(ScannerStatusExtension.fromString('scanning'), ScannerStatus.scanning);
      expect(ScannerStatusExtension.fromString('error'), ScannerStatus.error);
      expect(ScannerStatusExtension.fromString('invalid'), ScannerStatus.error);
    });
  });

  group('ScannerType', () {
    test('string conversions work correctly', () {
      expect(ScannerType.auto.name, 'auto');
      expect(ScannerType.aratek.name, 'aratek');
      expect(ScannerType.androidBiometric.name, 'androidBiometric');
      
      expect(ScannerTypeExtension.fromString('auto'), ScannerType.auto);
      expect(ScannerTypeExtension.fromString('aratek'), ScannerType.aratek);
      expect(ScannerTypeExtension.fromString('android_biometric'), ScannerType.androidBiometric);
      expect(ScannerTypeExtension.fromString('invalid'), ScannerType.auto);
    });
  });
}