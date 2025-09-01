import 'dart:convert';
import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:flutter_fingerprint/flutter_fingerprint_scanner.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Fingerprint Scanner Demo',
      theme: ThemeData(
        primarySwatch: Colors.blue,
        useMaterial3: true,
      ),
      home:  FingerprintDemoPage(),
    );
  }
}

// class FingerprintScannerDemo extends StatefulWidget {
//   const FingerprintScannerDemo({super.key});

//   @override
//   State<FingerprintScannerDemo> createState() => _FingerprintScannerDemoState();
// }

// class _FingerprintScannerDemoState extends State<FingerprintScannerDemo> {
//   final FingerprintScanner _scanner = FingerprintScanner();

//   String _statusText = 'Not initialized';
//   String _resultText = '';
//   bool _isScanning = false;
//   List<String> _availableDevices = [];
//   Map<String, dynamic> _deviceInfo = {};
//   ScannerType _selectedScannerType = ScannerType.aratek;
//   Uint8List? imageBytes;

//   @override
//   void initState() {
//     super.initState();
//     _initializeScanner();
//     _listenToStatusChanges();
//   }

//   void _listenToStatusChanges() {
//     _scanner.statusStream.listen((status) {
//       setState(() {
//         _statusText = status.name;
//         _isScanning = status == ScannerStatus.scanning;
//       });
//     });
//   }

//   Future<void> _initializeScanner() async {
//     try {
//       // Check if Fingerprint Device is available first
//       final isAvailable = await _scanner.isAvailable();
//       if (!isAvailable) {
//         setState(() {
//           _statusText = 'FingerPrint not available on this device';
//         });
//         return;
//       }

//       // Initialize with Aratek scanner as default
//       final config = ScannerConfig(
//         timeoutMs: 30000,
//         qualityThreshold: 70,
//         captureImage: true,
//         generateTemplate: true,
//         scannerType: _selectedScannerType, // Use Aratek as default
//       );

//       final success = await _scanner.initialize(config: config);
//       if (success) {
//         _getAvailableDevices();
//         _getDeviceInfo();
//         setState(() {
//           _resultText =
//               '🎯 Initialized with ${_selectedScannerType.name.toUpperCase()} scanner';
//         });
//       }
//     } catch (e) {
//       setState(() {
//         _statusText = 'Initialization error: $e';
//       });
//     }
//   }

//   Future<void> _getAvailableDevices() async {
//     try {
//       final devices = await _scanner.getAvailableDevices();
//       setState(() {
//         _availableDevices = devices;
//       });
//     } catch (e) {
//       print('Error getting devices: $e');
//     }
//   }

//   Future<void> _getDeviceInfo() async {
//     try {
//       final info = await _scanner.getDeviceInfo();
//       setState(() {
//         _deviceInfo = info;
//       });
//     } catch (e) {
//       print('Error getting device info: $e');
//     }
//   }

//   Future<void> _changeScannerType(ScannerType newType) async {
//     if (newType == _selectedScannerType) return;

//     setState(() {
//       _selectedScannerType = newType;
//       _statusText = 'Switching to ${newType.name.toUpperCase()}...';
//     });

//     // Reinitialize with new scanner type
//     final config = ScannerConfig(
//       timeoutMs: 30000,
//       qualityThreshold: 70,
//       captureImage: true,
//       generateTemplate: true,
//       scannerType: newType,
//     );

//     try {
//       final success = await _scanner.setConfig(config);
//       if (success) {
//         await _getAvailableDevices();
//         await _getDeviceInfo();
//         setState(() {
//           _resultText =
//               '✅ Switched to ${newType.name.toUpperCase()} scanner successfully!';
//         });
//       } else {
//         setState(() {
//           _resultText =
//               '❌ Failed to switch to ${newType.name.toUpperCase()} scanner';
//         });
//       }
//     } catch (e) {
//       setState(() {
//         _resultText = '❌ Error switching scanner: $e';
//       });
//     }
//   }

//   Uint8List? decodeFingerprintImage(String base64String) {
//     try {
//       // Clean up the string: remove newlines and whitespaces
//       final cleaned = base64String.replaceAll(RegExp(r'\s'), '');
//       return base64Decode(cleaned);
//     } catch (e) {
//       debugPrint("Failed to decode imageData: $e");
//       return null;
//     }
//   }

//   Future<void> _scanFingerprint() async {
//     setState(() {
//       _resultText =
//           'Starting scan with ${_selectedScannerType.name.toUpperCase()} scanner...';
//     });

//     try {
//       final result = await _scanner.scanFingerprint();

//       setState(() {
//         if (result.success) {
//           _resultText = '''
// ✅ Scan Successful with ${_selectedScannerType.name.toUpperCase()}!
// 📊 Quality Score: ${result.qualityScore ?? 'N/A'}
// 🆔 Scan ID: ${result.scanId ?? 'N/A'}
// 📷 Image Data: ${result.imageData != null ? '${result.imageData!.length} bytes' : 'Not captured'}
// 🧬 Template Data: ${result.templateData != null ? '${result.templateData!.length} bytes' : 'Not generated'}
// 🔧 Scanner Type: ${_selectedScannerType.name.toUpperCase()}
// 📱 Raw Data: ${result.rawData?.toString() ?? 'Not available'}
//           ''';
//           debugPrint("Scan Print: ${result.imageData}");
//           if (result.imageData != null) {
//             imageBytes = decodeFingerprintImage(result.imageData!);
//           }
//         } else {
//           _resultText = '❌ Scan Failed: ${result.errorMessage}';
//         }
//       });
//     } catch (e) {
//       setState(() {
//         _resultText = '❌ Error: $e';
//       });
//     }
//   }

//   Future<void> _stopScanning() async {
//     try {
//       await _scanner.stopScanning();
//     } catch (e) {
//       print('Error stopping scan: $e');
//     }
//   }

//   Future<void> _refreshStatus() async {
//     try {
//       await _scanner.refreshStatus();
//     } catch (e) {
//       print('Error refreshing status: $e');
//     }
//   }

//   @override
//   Widget build(BuildContext context) {
//     debugPrint("Image Data: ${imageBytes}");
//     return Scaffold(
//       appBar: AppBar(
//         title: const Text('Fingerprint Scanner Demo'),
//         backgroundColor: Theme.of(context).colorScheme.inversePrimary,
//       ),
//       body: SingleChildScrollView(
//         padding: const EdgeInsets.all(16.0),
//         child: Column(
//           crossAxisAlignment: CrossAxisAlignment.stretch,
//           children: [
//             Card(
//               child: Padding(
//                 padding: const EdgeInsets.all(16.0),
//                 child: Column(
//                   crossAxisAlignment: CrossAxisAlignment.start,
//                   children: [
//                     Text(
//                       'Scanner Status',
//                       style: Theme.of(context).textTheme.titleLarge,
//                     ),
//                     const SizedBox(height: 8),
//                     Row(
//                       children: [
//                         Icon(
//                           _getStatusIcon(),
//                           color: _getStatusColor(),
//                         ),
//                         const SizedBox(width: 8),
//                         Text(
//                           _statusText,
//                           style: TextStyle(
//                             color: _getStatusColor(),
//                             fontWeight: FontWeight.bold,
//                           ),
//                         ),
//                       ],
//                     ),
//                     const SizedBox(height: 12),
//                     Text(
//                       'Current Scanner: ${_selectedScannerType.name.toUpperCase()}',
//                       style: const TextStyle(
//                         fontWeight: FontWeight.w600,
//                         color: Colors.blue,
//                       ),
//                     ),
//                   ],
//                 ),
//               ),
//             ),
//             const SizedBox(height: 16),

//             // Scanner Type Selection Card
//             Card(
//               child: Padding(
//                 padding: const EdgeInsets.all(16.0),
//                 child: Column(
//                   crossAxisAlignment: CrossAxisAlignment.start,
//                   children: [
//                     Text(
//                       'Scanner Type Selection',
//                       style: Theme.of(context).textTheme.titleLarge,
//                     ),
//                     const SizedBox(height: 12),
//                     Wrap(
//                       spacing: 8.0,
//                       children: ScannerType.values.map((type) {
//                         final isSelected = type == _selectedScannerType;
//                         return FilterChip(
//                           label: Text(type.name.toUpperCase()),
//                           selected: isSelected,
//                           onSelected: (_) => _changeScannerType(type),
//                           backgroundColor:
//                               isSelected ? Colors.blue.shade100 : null,
//                           selectedColor: Colors.blue.shade200,
//                           checkmarkColor: Colors.blue.shade800,
//                         );
//                       }).toList(),
//                     ),
//                   ],
//                 ),
//               ),
//             ),
//             const SizedBox(height: 16),

//             Card(
//               child: Padding(
//                 padding: const EdgeInsets.all(16.0),
//                 child: Row(
//                   mainAxisAlignment: MainAxisAlignment.spaceBetween,
//                   children: [
//                     Column(
//                       crossAxisAlignment: CrossAxisAlignment.start,
//                       children: [
//                         Text(
//                           'Available Devices',
//                           style: Theme.of(context).textTheme.titleLarge,
//                         ),
//                         const SizedBox(height: 8),
//                         if (_availableDevices.isEmpty)
//                           const Text('No devices found')
//                         else
//                           ..._availableDevices.map(
//                             (device) => Padding(
//                               padding: const EdgeInsets.symmetric(vertical: 4.0),
//                               child: Row(
//                                 children: [
//                                   const Icon(Icons.fingerprint, size: 16),
//                                   const SizedBox(width: 8),
//                                   Text(device),
//                                 ],
//                               ),
//                             ),
//                           ),
//                       ],
//                     ),
//                  if (imageBytes != null)
//                       SizedBox(
//                         width: 70,
//                         child: Column(
//                           children: [
//                             const Text("Finger Print", style: TextStyle( fontSize: 8 ),),
//                             const SizedBox(height: 3),
//                             Image.memory(imageBytes!, fit:BoxFit.cover,),
//                           ],
//                         ),
//                       ),
//                   ],
//                 ),
//               ),
//             ),
//             const SizedBox(height: 16),

//             if (_deviceInfo.isNotEmpty)
//               Card(
//                 child: Padding(
//                   padding: const EdgeInsets.all(16.0),
//                   child: Column(
//                     crossAxisAlignment: CrossAxisAlignment.start,
//                     children: [
//                       Text(
//                         'Device Information',
//                         style: Theme.of(context).textTheme.titleLarge,
//                       ),
//                       const SizedBox(height: 8),
//                       ..._deviceInfo.entries.map(
//                         (entry) => Padding(
//                           padding: const EdgeInsets.symmetric(vertical: 2.0),
//                           child: Row(
//                             crossAxisAlignment: CrossAxisAlignment.start,
//                             children: [
//                               SizedBox(
//                                 width: 120,
//                                 child: Text(
//                                   '${entry.key}:',
//                                   style: const TextStyle(
//                                       fontWeight: FontWeight.w500),
//                                 ),
//                               ),
//                               Expanded(
//                                 child: Text(entry.value.toString()),
//                               ),
//                             ],
//                           ),
//                         ),
//                       ),
//                     ],
//                   ),
//                 ),
//               ),
//             const SizedBox(height: 16),

//             Row(
//               children: [
//                 Expanded(
//                   child: ElevatedButton.icon(
//                     onPressed: _scanner.currentStatus == ScannerStatus.ready &&
//                             !_isScanning
//                         ? _scanFingerprint
//                         : null,
//                     icon: _isScanning
//                         ? const SizedBox(
//                             width: 20,
//                             height: 20,
//                             child: CircularProgressIndicator(strokeWidth: 2),
//                           )
//                         : const Icon(Icons.fingerprint),
//                     label: Text(_isScanning
//                         ? 'Scanning with ${_selectedScannerType.name.toUpperCase()}...'
//                         : 'Scan with ${_selectedScannerType.name.toUpperCase()}'),
//                   ),
//                 ),
//                 const SizedBox(width: 8),
//                 ElevatedButton(
//                   onPressed: _isScanning ? _stopScanning : _refreshStatus,
//                   child: Text(_isScanning ? 'Stop' : 'Refresh'),
//                 ),
//               ],
//             ),
//             const SizedBox(height: 16),

//             if (_resultText.isNotEmpty)
//               Card(
//                 child: Padding(
//                   padding: const EdgeInsets.all(16.0),
//                   child: Column(
//                     crossAxisAlignment: CrossAxisAlignment.start,
//                     children: [
//                       Text(
//                         'Scan Result',
//                         style: Theme.of(context).textTheme.titleLarge,
//                       ),
//                       const SizedBox(height: 8),
//                       SelectableText(
//                         _resultText,
//                         style: const TextStyle(fontFamily: 'monospace'),
//                       ),
//                     ],
//                   ),
//                 ),
//               ),
//           ],
//         ),
//       ),
//     );
//   }

//   IconData _getStatusIcon() {
//     switch (_scanner.currentStatus) {
//       case ScannerStatus.ready:
//         return Icons.check_circle;
//       case ScannerStatus.scanning:
//         return Icons.fingerprint;
//       case ScannerStatus.error:
//         return Icons.error;
//       case ScannerStatus.initializing:
//         return Icons.hourglass_empty;
//       default:
//         return Icons.help_outline;
//     }
//   }

//   Color _getStatusColor() {
//     switch (_scanner.currentStatus) {
//       case ScannerStatus.ready:
//         return Colors.green;
//       case ScannerStatus.scanning:
//         return Colors.blue;
//       case ScannerStatus.error:
//         return Colors.red;
//       case ScannerStatus.initializing:
//         return Colors.orange;
//       default:
//         return Colors.grey;
//     }
//   }

//   @override
//   void dispose() {
//     _scanner.dispose();
//     super.dispose();
//   }
// }



class FingerprintDemoPage extends StatefulWidget {
  @override
  _FingerprintDemoPageState createState() => _FingerprintDemoPageState();
}

class _FingerprintDemoPageState extends State<FingerprintDemoPage> {
  FingerprintDeviceType? _currentDevice;
  String _status = 'Not initialized';
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _initializeDevice();
  }

  Future<void> _initializeDevice() async {
    setState(() {
      _isLoading = true;
      _status = 'Detecting fingerprint devices...';
    });

    try {
      final deviceType = await FingerprintDeviceManager.initializeDevice();
      setState(() {
        _currentDevice = deviceType;
        _status = FingerprintDeviceManager.getDeviceTypeString();
        _isLoading = false;
      });

      if (deviceType == FingerprintDeviceType.none) {
        _showDialog('No Device Found', 'No fingerprint device is available.');
      } else {
        _showDialog('Device Detected', 'Using: ${FingerprintDeviceManager.getDeviceTypeString()}');
      }
    } catch (e) {
      setState(() {
        _status = 'Error: $e';
        _isLoading = false;
      });
    }
  }

  Future<void> _authenticate() async {
    if (!FingerprintDeviceManager.isDeviceAvailable) {
      _showDialog('Error', 'No fingerprint device available');
      return;
    }

    setState(() {
      _isLoading = true;
      _status = 'Authenticating...';
    });

    try {
      final result = await FingerprintDeviceManager.authenticate(
        reason: 'Please scan your fingerprint to authenticate',
        useErrorDialogs: true,
        stickyAuth: false,
      );

      final success = result['success'] ?? false;
      final error = result['error'] ?? 'Unknown error';
      final deviceType = _currentDevice?.toString().split('.').last ?? 'Unknown';

      setState(() {
        _isLoading = false;
        _status = success ? 'Authentication successful!' : 'Authentication failed: $error';
      });

      _showDialog(
        success ? 'Success' : 'Failed',
        success
            ? 'Fingerprint authentication successful using $deviceType device'
            : error,
      );
    } catch (e) {
      setState(() {
        _isLoading = false;
        _status = 'Error: $e';
      });
    }
  }

  void _showDialog(String title, String message) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: Text(title),
          content: Text(message),
          actions: [
            TextButton(
              child: Text('OK'),
              onPressed: () => Navigator.of(context).pop(),
            ),
          ],
        );
      },
    );
  }

  Color _getStatusColor() {
    if (_isLoading) return Colors.orange;
    if (_currentDevice == FingerprintDeviceType.none) return Colors.red;
    if (_currentDevice != null) return Colors.green;
    return Colors.grey;
  }

  IconData _getDeviceIcon() {
    switch (_currentDevice) {
      case FingerprintDeviceType.biometric:
        return Icons.fingerprint;
      case FingerprintDeviceType.aratek:
        return Icons.scanner;
      case FingerprintDeviceType.alternative:
        return Icons.touch_app;
      case FingerprintDeviceType.none:
        return Icons.error;
      default:
        return Icons.help;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Fingerprint Scanner Demo'),
        backgroundColor: _getStatusColor(),
      ),
      body: Padding(
        padding: EdgeInsets.all(20.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              _getDeviceIcon(),
              size: 100,
              color: _getStatusColor(),
            ),
            SizedBox(height: 20),
            Card(
              child: Padding(
                padding: EdgeInsets.all(16.0),
                child: Column(
                  children: [
                    Text(
                      'Device Status',
                      style: Theme.of(context).textTheme.headlineSmall,
                    ),
                    SizedBox(height: 10),
                    Text(
                      _status,
                      style: TextStyle(
                        fontSize: 16,
                        color: _getStatusColor(),
                        fontWeight: FontWeight.bold,
                      ),
                      textAlign: TextAlign.center,
                    ),
                  ],
                ),
              ),
            ),
            SizedBox(height: 30),
            if (_isLoading)
              CircularProgressIndicator()
            else ...[
              ElevatedButton(
                onPressed: FingerprintDeviceManager.isDeviceAvailable ? _authenticate : null,
                child: Text('Authenticate'),
                style: ElevatedButton.styleFrom(
                  padding: EdgeInsets.symmetric(horizontal: 40, vertical: 15),
                ),
              ),
              SizedBox(height: 15),
              ElevatedButton(
                onPressed: () {
                  FingerprintDeviceManager.reset();
                  _initializeDevice();
                },
                child: Text('Re-detect Device'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.orange,
                  padding: EdgeInsets.symmetric(horizontal: 40, vertical: 15),
                ),
              ),
            ],
            SizedBox(height: 30),
            if (_currentDevice != null && _currentDevice != FingerprintDeviceType.none)
              Card(
                color: Colors.blue.shade50,
                child: Padding(
                  padding: EdgeInsets.all(16.0),
                  child: Column(
                    children: [
                      Text(
                        'Device Information',
                        style: Theme.of(context).textTheme.titleMedium,
                      ),
                      SizedBox(height: 8),
                      Text(
                        'Type: ${_currentDevice.toString().split('.').last.toUpperCase()}',
                        style: TextStyle(fontWeight: FontWeight.bold),
                      ),
                      Text('Status: Ready for authentication'),
                    ],
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
