// // package com.kawser.flutter_fingerprint

// // import androidx.annotation.NonNull
// // import io.flutter.embedding.engine.plugins.FlutterPlugin
// // import io.flutter.embedding.engine.plugins.activity.ActivityAware
// // import io.flutter.embedding.engine.plugins.activity.ActivityPluginBinding
// // import io.flutter.plugin.common.MethodCall
// // import io.flutter.plugin.common.MethodChannel
// // import io.flutter.plugin.common.MethodChannel.MethodCallHandler
// // import io.flutter.plugin.common.MethodChannel.Result
// // import android.app.Activity
// // import android.content.Context

// // /** AratekFingerprintPlugin */
// // class AratekFingerprintPlugin : FlutterPlugin, MethodCallHandler, ActivityAware {
// //     private lateinit var channel: MethodChannel
// //     private var context: Context? = null
// //     private var activity: Activity? = null
// //     private var fingerprintManager: FingerprintManager? = null

// //     override fun onAttachedToEngine(@NonNull flutterPluginBinding: FlutterPlugin.FlutterPluginBinding) {
// //         channel = MethodChannel(flutterPluginBinding.binaryMessenger, "aratek_fingerprint")
// //         channel.setMethodCallHandler(this)
// //         context = flutterPluginBinding.applicationContext
// //     }

// // //     private fun isDeviceAvailable(result: Result) {
// // //     try {
// // //         val available = fingerprintManager?.getAvailableDevices()?.isNotEmpty() ?: false
// // //         result.success(available)
// // //     } catch (e: Exception) {
// // //         result.error("DEVICE_ERROR", e.message, null)
// // //     }
// // // }


// //     override fun onMethodCall(@NonNull call: MethodCall, @NonNull result: Result) {
// //         when (call.method) {
// //             "initialize" -> {
// //                 val config = call.arguments as? Map<String, Any>
// //                 initialize(config, result)
// //             }
// //             "getStatus" -> {
// //                 getStatus(result)
// //             }
// //             "scanFingerprint" -> {
// //                 scanFingerprint(result)
// //             }
// //             "stopScanning" -> {
// //                 stopScanning(result)
// //             }
// //             "dispose" -> {
// //                 dispose(result)
// //             }
// //             "isBiometricAvailable" -> {
// //                 isBiometricAvailable(result)
// //             }
// //             "getAvailableDevices" -> {
// //                 getAvailableDevices(result)
// //             }
// //             "compareTemplates" -> {
// //                 val template1 = call.argument<String>("template1")
// //                 val template2 = call.argument<String>("template2")
// //                 compareTemplates(template1, template2, result)
// //             }
// //             "setConfig" -> {
// //                 val config = call.arguments as? Map<String, Any>
// //                 setConfig(config, result)
// //             }
// //             "getDeviceInfo" -> {
// //                 getDeviceInfo(result)
// //             }
// //             // "isDeviceAvailable" -> {  
// //             // isDeviceAvailable(result)
// //             // }
// //             else -> {
// //                 result.notImplemented()
// //             }
// //         }
// //     }

// //     private fun initialize(config: Map<String, Any>?, result: Result) {
// //         try {
// //             context?.let { ctx ->
// //                 activity?.let { act ->
// //                     fingerprintManager = FingerprintManager(ctx, act)
// //                     val success = fingerprintManager?.initialize(config) ?: false
// //                     result.success(success)
// //                 } ?: result.error("NO_ACTIVITY", "Activity not available", null)
// //             } ?: result.error("NO_CONTEXT", "Context not available", null)
// //         } catch (e: Exception) {
// //             result.error("INIT_ERROR", e.message, null)
// //         }
// //     }

// //     private fun getStatus(result: Result) {
// //         try {
// //             val status = fingerprintManager?.getStatus() ?: "not_initialized"
// //             result.success(status)
// //         } catch (e: Exception) {
// //             result.error("STATUS_ERROR", e.message, null)
// //         }
// //     }

// //     private fun scanFingerprint(result: Result) {
// //         try {
// //             fingerprintManager?.scanFingerprint(object : FingerprintCallback {
// //                 override fun onSuccess(fingerprintResult: Map<String, Any>) {
// //                     result.success(fingerprintResult)
// //                 }

// //                 override fun onError(errorMessage: String) {
// //                     result.success(mapOf(
// //                         "success" to false,
// //                         "errorMessage" to errorMessage
// //                     ))
// //                 }
// //             })
// //         } catch (e: Exception) {
// //             result.error("SCAN_ERROR", e.message, null)
// //         }
// //     }

// //     private fun stopScanning(result: Result) {
// //         try {
// //             val success = fingerprintManager?.stopScanning() ?: false
// //             result.success(success)
// //         } catch (e: Exception) {
// //             result.error("STOP_ERROR", e.message, null)
// //         }
// //     }

// //     private fun dispose(result: Result) {
// //         try {
// //             val success = fingerprintManager?.dispose() ?: false
// //             fingerprintManager = null
// //             result.success(success)
// //         } catch (e: Exception) {
// //             result.error("DISPOSE_ERROR", e.message, null)
// //         }
// //     }

// //     private fun isBiometricAvailable(result: Result) {
// //         try {
// //             val available = fingerprintManager?.isBiometricAvailable() ?: false
// //             result.success(available)
// //         } catch (e: Exception) {
// //             result.error("BIOMETRIC_ERROR", e.message, null)
// //         }
// //     }

// //     private fun getAvailableDevices(result: Result) {
// //         try {
// //             val devices = fingerprintManager?.getAvailableDevices() ?: emptyList<String>()
// //             result.success(devices)
// //         } catch (e: Exception) {
// //             result.error("DEVICES_ERROR", e.message, null)
// //         }
// //     }

// //     private fun compareTemplates(template1: String?, template2: String?, result: Result) {
// //         try {
// //             if (template1 != null && template2 != null) {
// //                 val similarity = fingerprintManager?.compareTemplates(template1, template2) ?: 0.0
// //                 result.success(similarity)
// //             } else {
// //                 result.error("INVALID_TEMPLATES", "Templates cannot be null", null)
// //             }
// //         } catch (e: Exception) {
// //             result.error("COMPARE_ERROR", e.message, null)
// //         }
// //     }

// //     private fun setConfig(config: Map<String, Any>?, result: Result) {
// //         try {
// //             val success = fingerprintManager?.setConfig(config) ?: false
// //             result.success(success)
// //         } catch (e: Exception) {
// //             result.error("CONFIG_ERROR", e.message, null)
// //         }
// //     }

// //     private fun getDeviceInfo(result: Result) {
// //         try {
// //             val deviceInfo = fingerprintManager?.getDeviceInfo() ?: emptyMap<String, Any>()
// //             result.success(deviceInfo)
// //         } catch (e: Exception) {
// //             result.error("DEVICE_INFO_ERROR", e.message, null)
// //         }
// //     }

    

// //     override fun onDetachedFromEngine(@NonNull binding: FlutterPlugin.FlutterPluginBinding) {
// //         channel.setMethodCallHandler(null)
// //     }

// //     override fun onAttachedToActivity(binding: ActivityPluginBinding) {
// //         activity = binding.activity
// //     }

// //     override fun onDetachedFromActivityForConfigChanges() {
// //         activity = null
// //     }

// //     override fun onReattachedToActivityForConfigChanges(binding: ActivityPluginBinding) {
// //         activity = binding.activity
// //     }



// //     override fun onDetachedFromActivity() {
// //         activity = null
// //     }
// // }



// package com.kawser.flutter_fingerprint

// import android.content.Context
// //import cn.com.aratek.fp.Bione
// //import cn.com.aratek.fp.FingerprintScanner
// import io.flutter.embedding.engine.plugins.FlutterPlugin
// import io.flutter.plugin.common.MethodCall
// import io.flutter.plugin.common.MethodChannel
// import io.flutter.plugin.common.MethodChannel.MethodCallHandler
// import io.flutter.plugin.common.MethodChannel.Result

// class AratekFingerprintPlugin: FlutterPlugin, MethodCallHandler {
//     private lateinit var channel: MethodChannel
//     private lateinit var context: Context
//     private var scanner: FingerprintScanner? = null

//     override fun onAttachedToEngine(flutterPluginBinding: FlutterPlugin.FlutterPluginBinding) {
//         channel = MethodChannel(flutterPluginBinding.binaryMessenger, "aratek_fingerprint")
//         channel.setMethodCallHandler(this)
//         context = flutterPluginBinding.applicationContext
//     }

//     override fun onMethodCall(call: MethodCall, result: Result) {
//         when (call.method) {
//             "isDeviceAvailable" -> {
//                 try {
//                     val isAvailable = checkAratekDevice()
//                     result.success(isAvailable)
//                 } catch (e: Exception) {
//                     result.success(false)
//                 }
//             }
//             "authenticate" -> {
//                 try {
//                     val reason = call.argument<String>("reason") ?: "Authenticate with Aratek"
//                     val authResult = authenticateWithAratek(reason)
//                     result.success(authResult)
//                 } catch (e: Exception) {
//                     result.success(mapOf(
//                         "success" to false,
//                         "error" to e.message
//                     ))
//                 }
//             }
//             "initializeDevice" -> {
//                 try {
//                     val initResult = initializeAratekDevice()
//                     result.success(initResult)
//                 } catch (e: Exception) {
//                     result.success(mapOf(
//                         "success" to false,
//                         "error" to e.message
//                     ))
//                 }
//             }
//             else -> {
//                 result.notImplemented()
//             }
//         }
//     }

//     private fun checkAratekDevice(): Boolean {
//         return try {
//             scanner = FingerprintScanner.getInstance(context)
//             scanner != null
//         } catch (e: Exception) {
//             println("Error checking Aratek device: ${e.message}")
//             false
//         }
//     }

//     private fun initializeAratekDevice(): Map<String, Any> {
//         return try {
//             if (scanner == null) {
//                 scanner = FingerprintScanner.getInstance(context)
//             }
//             scanner?.powerOn()
//             scanner?.open()
//             Bione.initialize(context, 1)
//             mapOf(
//                 "success" to true,
//                 "message" to "Aratek device initialized successfully",
//                 "deviceInfo" to mapOf(
//                     "name" to "Aratek Fingerprint Scanner",
//                     "version" to scanner?.version,
//                     "status" to "initialized"
//                 )
//             )
//         } catch (e: Exception) {
//             mapOf(
//                 "success" to false,
//                 "error" to e.message
//             )
//         }
//     }

//     private fun authenticateWithAratek(reason: String): Map<String, Any> {
//         return try {
//             if (scanner == null) {
//                 return mapOf(
//                     "success" to false,
//                     "error" to "Scanner not initialized"
//                 )
//             }
//             val fpImage = scanner?.capture()
//             if (fpImage != null) {
//                 val fpFeat = Bione.extractFeature(fpImage)
//                 mapOf(
//                     "success" to true,
//                     "fingerprintData" to fpFeat,
//                     "quality" to fpImage.quality,
//                     "message" to "Fingerprint captured successfully"
//                 )
//             } else {
//                 mapOf(
//                     "success" to false,
//                     "error" to "Failed to capture fingerprint"
//                 )
//             }
//         } catch (e: Exception) {
//             mapOf(
//                 "success" to false,
//                 "error" to e.message
//             )
//         }
//     }

//     override fun onDetachedFromEngine(binding: FlutterPlugin.FlutterPluginBinding) {
//         scanner?.close()
//         scanner?.powerOff()
//         Bione.exit()
//         channel.setMethodCallHandler(null)
//     }
// }