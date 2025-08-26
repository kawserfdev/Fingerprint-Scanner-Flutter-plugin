# Fingerprint Android Scanner

[![pub package](https://img.shields.io/pub/v/fingerprint_android_scanner.svg)](https://pub.dev/packages/fingerprint_android_scanner)
[![License: MIT](https://img.shields.io/badge/License-MIT-yellow.svg)](https://opensource.org/licenses/MIT)

A comprehensive Flutter plugin for fingerprint scanning. It provides an easy-to-use API for fingerprint authentication and supports various fingerprint devices, including Aratek scanners.

## Features

*   Initialize and configure the fingerprint scanner.
*   Check for biometric availability.
*   Get a list of available scanner devices.
*   Start and stop fingerprint scanning.
*   Compare two fingerprint templates.
*   Get device information.

## Getting Started

### Prerequisites

This plugin currently supports Android only.

### Installation

Add this to your package's `pubspec.yaml` file:

```yaml
dependencies:
  fingerprint_android_scanner: ^0.0.1
```

Then, run `flutter pub get`.

## Usage

Here's a simple example of how to use the plugin:

```dart
import 'package:flutter/material.dart';
import 'package:fingerprint_android_scanner/fingerprint_android_scanner.dart';

void main() {
  runApp(MyApp());
}

class MyApp extends StatefulWidget {
  @override
  _MyAppState createState() => _MyAppState();
}

class _MyAppState extends State<MyApp> {
  final FingerprintScanner _fingerprintScanner = FingerprintScanner();
  String _scanResult = 'Scan result will be shown here';

  @override
  void initState() {
    super.initState();
    _initializeScanner();
  }

  Future<void> _initializeScanner() async {
    await _fingerprintScanner.initialize();
  }

  Future<void> _scanFingerprint() async {
    final result = await _fingerprintScanner.scanFingerprint();
    setState(() {
      if (result.success) {
        _scanResult = 'Fingerprint scanned successfully!';
        // You can use result.fingerprintData for further processing
      } else {
        _scanResult = result.errorMessage ?? 'Scan failed';
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      home: Scaffold(
        appBar: AppBar(
          title: const Text('Fingerprint Scanner Example'),
        ),
        body: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: <Widget>[
              Text(_scanResult),
              SizedBox(height: 20),
              ElevatedButton(
                onPressed: _scanFingerprint,
                child: Text('Scan Fingerprint'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
```

## API Overview

### `FingerprintScanner`

The main class for interacting with the fingerprint scanner.

#### Methods

*   `Future<bool> initialize({ScannerConfig? config})`: Initializes the fingerprint scanner.
*   `Future<bool> isAvailable()`: Checks if biometric authentication is available on the device.
*   `Future<List<String>> getAvailableDevices()`: Gets a list of available scanner devices.
*   `Future<FingerprintResult> scanFingerprint()`: Starts a fingerprint scan.
*   `Future<bool> stopScanning()`: Stops the current scanning operation.
*   `Future<double> compareTemplates(String template1, String template2)`: Compares two fingerprint templates.
*   `Future<bool> setConfig(ScannerConfig config)`: Updates the scanner configuration.
*   `Future<Map<String, dynamic>> getDeviceInfo()`: Gets scanner device information.
*   `Future<ScannerStatus> refreshStatus()`: Gets the current scanner status from the platform.
*   `Future<bool> dispose()`: Disposes of scanner resources.

### `ScannerConfig`

A class to configure the scanner.

### `FingerprintResult`

The result of a fingerprint scan.

### `ScannerStatus`

An enum representing the status of the scanner.

## Contributing

Contributions are welcome! Please feel free to submit a pull request.

## License

This project is licensed under the MIT License - see the [LICENSE](LICENSE) file for details.
