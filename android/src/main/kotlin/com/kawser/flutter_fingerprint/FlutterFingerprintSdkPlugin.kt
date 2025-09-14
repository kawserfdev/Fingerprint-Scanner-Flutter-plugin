// package com.kawser.flutter_fingerprint

// import androidx.annotation.NonNull
// import io.flutter.embedding.engine.plugins.FlutterPlugin
// import io.flutter.embedding.engine.plugins.activity.ActivityAware
// import io.flutter.embedding.engine.plugins.activity.ActivityPluginBinding
// import io.flutter.plugin.common.MethodCall
// import io.flutter.plugin.common.MethodChannel
// import io.flutter.plugin.common.MethodChannel.MethodCallHandler
// import io.flutter.plugin.common.MethodChannel.Result
// import android.app.Activity
// import android.content.Context
// import androidx.biometric.BiometricManager
// import androidx.biometric.BiometricPrompt
// import androidx.core.content.ContextCompat
// import androidx.fragment.app.FragmentActivity
// import java.util.concurrent.Executor

// /** FlutterFingerprintSdkPlugin  */
// class FlutterFingerprintSdkPlugin : FlutterPlugin, MethodCallHandler, ActivityAware {
//   private lateinit var channel: MethodChannel
//   private var context: Context? = null
//   private var activity: Activity? = null
//   private var fingerprintManager: FingerprintManager? = null
// //  private lateinit var fingerprintManager: FingerprintManager
//   override fun onAttachedToEngine(@NonNull flutterPluginBinding: FlutterPlugin.FlutterPluginBinding) {
//     channel = MethodChannel(flutterPluginBinding.binaryMessenger, "flutter_fingerprint_scanner")
//     channel.setMethodCallHandler(this)
//     context = flutterPluginBinding.applicationContext
//     // channel = MethodChannel(flutterPluginBinding.binaryMessenger, "aratek_fingerprint")
//     //     channel.setMethodCallHandler(this)
//     //     context = flutterPluginBinding.applicationContext
//   }

//   override fun onMethodCall(@NonNull call: MethodCall, @NonNull result: Result) {
//     when (call.method) {
//       "initialize" -> {
//         val config = call.arguments as? Map<String, Any>
//         initialize(config, result)
//       }
//       "getStatus" -> {
//         getStatus(result)
//       }
//       "scanFingerprint" -> {
//         scanFingerprint(result)
//       }
//       "stopScanning" -> {
//         stopScanning(result)
//       }
//       "dispose" -> {
//         dispose(result)
//       }
//       "isBiometricAvailable" -> {
//         isBiometricAvailable(result)
//       }
//       "getAvailableDevices" -> {
//         getAvailableDevices(result)
//       }
//       "compareTemplates" -> {
//         val template1 = call.argument<String>("template1")
//         val template2 = call.argument<String>("template2")
//         compareTemplates(template1, template2, result)
//       }
//       "setConfig" -> {
//         val config = call.arguments as? Map<String, Any>
//         setConfig(config, result)
//       }
//       "getDeviceInfo" -> {
//         getDeviceInfo(result)
//       }
//       else -> {
//         result.notImplemented()
//       }
//     }
//   }

//   private fun initialize(config: Map<String, Any>?, result: Result) {
//     try {
//       context?.let { ctx ->
//         activity?.let { act ->
//           fingerprintManager = FingerprintManager(ctx, act)
//           val success = fingerprintManager?.initialize(config) ?: false
//           result.success(success)
//         } ?: result.error("NO_ACTIVITY", "Activity not available", null)
//       } ?: result.error("NO_CONTEXT", "Context not available", null)
//     } catch (e: Exception) {
//       result.error("INIT_ERROR", e.message, null)
//     }
//   }

//   private fun getStatus(result: Result) {
//     try {
//       val status = fingerprintManager?.getStatus() ?: "not_initialized"
//       result.success(status)
//     } catch (e: Exception) {
//       result.error("STATUS_ERROR", e.message, null)
//     }
//   }

//   private fun scanFingerprint(result: Result) {
//     try {
//       fingerprintManager?.scanFingerprint(object : FingerprintCallback {
//         override fun onSuccess(fingerprintResult: Map<String, Any>) {
//           result.success(fingerprintResult)
//         }
        
//         override fun onError(errorMessage: String) {
//           result.success(mapOf(
//             "success" to false,
//             "errorMessage" to errorMessage
//           ))
//         }
//       })
//     } catch (e: Exception) {
//       result.error("SCAN_ERROR", e.message, null)
//     }
//   }

//   private fun stopScanning(result: Result) {
//     try {
//       val success = fingerprintManager?.stopScanning() ?: false
//       result.success(success)
//     } catch (e: Exception) {
//       result.error("STOP_ERROR", e.message, null)
//     }
//   }

//   private fun dispose(result: Result) {
//     try {
//       val success = fingerprintManager?.dispose() ?: false
//       fingerprintManager = null
//       result.success(success)
//     } catch (e: Exception) {
//       result.error("DISPOSE_ERROR", e.message, null)
//     }
//   }

//   private fun isBiometricAvailable(result: Result) {
//     try {
//       context?.let { ctx ->
//         val biometricManager = BiometricManager.from(ctx)
//         val available = when (biometricManager.canAuthenticate(BiometricManager.Authenticators.BIOMETRIC_WEAK)) {
//           BiometricManager.BIOMETRIC_SUCCESS -> true
//           else -> false
//         }
//         result.success(available)
//       } ?: result.error("NO_CONTEXT", "Context not available", null)
//     } catch (e: Exception) {
//       result.error("BIOMETRIC_ERROR", e.message, null)
//     }
//   }

//   private fun getAvailableDevices(result: Result) {
//     try {
//       val devices = fingerprintManager?.getAvailableDevices() ?: emptyList<String>()
//       result.success(devices)
//     } catch (e: Exception) {
//       result.error("DEVICES_ERROR", e.message, null)
//     }
//   }

//   private fun compareTemplates(template1: String?, template2: String?, result: Result) {
//     try {
//       if (template1 != null && template2 != null) {
//         val similarity = fingerprintManager?.compareTemplates(template1, template2) ?: 0.0
//         result.success(similarity)
//       } else {
//         result.error("INVALID_TEMPLATES", "Templates cannot be null", null)
//       }
//     } catch (e: Exception) {
//       result.error("COMPARE_ERROR", e.message, null)
//     }
//   }

//   private fun setConfig(config: Map<String, Any>?, result: Result) {
//     try {
//       val success = fingerprintManager?.setConfig(config) ?: false
//       result.success(success)
//     } catch (e: Exception) {
//       result.error("CONFIG_ERROR", e.message, null)
//     }
//   }

//   private fun getDeviceInfo(result: Result) {
//     try {
//       val deviceInfo = fingerprintManager?.getDeviceInfo() ?: emptyMap<String, Any>()
//       result.success(deviceInfo)
//     } catch (e: Exception) {
//       result.error("DEVICE_INFO_ERROR", e.message, null)
//     }
//   }

//   override fun onDetachedFromEngine(@NonNull binding: FlutterPlugin.FlutterPluginBinding) {
//     channel.setMethodCallHandler(null)
//   }

//   override fun onAttachedToActivity(binding: ActivityPluginBinding) {
//     activity = binding.activity
//   }

//   override fun onDetachedFromActivityForConfigChanges() {
//     activity = null
//   }

//   override fun onReattachedToActivityForConfigChanges(binding: ActivityPluginBinding) {
//     activity = binding.activity
//   }

//   override fun onDetachedFromActivity() {
//     activity = null
//   }
// }




package com.kawser.flutter_fingerprint
import com.kawser.flutter_fingerprint.FingerprintManager
import androidx.annotation.NonNull
import io.flutter.embedding.engine.plugins.FlutterPlugin
import io.flutter.embedding.engine.plugins.activity.ActivityAware
import io.flutter.embedding.engine.plugins.activity.ActivityPluginBinding
import io.flutter.plugin.common.MethodCall
import io.flutter.plugin.common.MethodChannel
import android.app.Activity
import android.content.Context
import androidx.biometric.BiometricManager



class FlutterFingerprintSdkPlugin : FlutterPlugin, MethodChannel.MethodCallHandler, ActivityAware {
    private lateinit var channel: MethodChannel
    private var context: Context? = null
    private var activity: Activity? = null
    private var fingerprintManager: FingerprintManager? = null

    override fun onAttachedToEngine(@NonNull flutterPluginBinding: FlutterPlugin.FlutterPluginBinding) {
        context = flutterPluginBinding.applicationContext
        channel = MethodChannel(flutterPluginBinding.binaryMessenger, "flutter_fingerprint_scanner")
        channel.setMethodCallHandler(this)
    }

    override fun onMethodCall(@NonNull call: MethodCall, @NonNull result: MethodChannel.Result) {
        when (call.method) {
            "initialize" -> {
                val config = call.arguments as? Map<String, Any>
                initialize(config, result)
            }
            "getStatus" -> getStatus(result)
            "scanFingerprint" -> scanFingerprint(result)
            "stopScanning" -> stopScanning(result)
            "dispose" -> dispose(result)
            "isBiometricAvailable" -> isBiometricAvailable(result)
            "getAvailableDevices" -> getAvailableDevices(result)
            "compareTemplates" -> {
                val template1 = call.argument<String>("template1")
                val template2 = call.argument<String>("template2")
                compareTemplates(template1, template2, result)
            }
            "setConfig" -> {
                val config = call.arguments as? Map<String, Any>
                setConfig(config, result)
            }
            "getDeviceInfo" -> getDeviceInfo(result)
            else -> result.notImplemented()
        }
    }

    private fun initialize(config: Map<String, Any>?, result: MethodChannel.Result) {
        try {
            val ctx = context ?: return result.error("NO_CONTEXT", "Context not available", null)
            val act = activity ?: return result.error("NO_ACTIVITY", "Activity not available", null)
            fingerprintManager = FingerprintManager(ctx, act)
            val success = fingerprintManager?.initialize(config) ?: false
            result.success(success)
        } catch (e: Exception) {
            result.error("INIT_ERROR", e.message, null)
        }
    }

    private fun getStatus(result: MethodChannel.Result) {
        result.success(fingerprintManager?.getStatus() ?: "not_initialized")
    }

    private fun scanFingerprint(result: MethodChannel.Result) {
        try {
            fingerprintManager?.scanFingerprint(object : FingerprintCallback {
                override fun onSuccess(fingerprintResult: Map<String, Any>) {
                    result.success(fingerprintResult)
                }

                override fun onError(errorMessage: String) {
                    result.success(mapOf("success" to false, "errorMessage" to errorMessage))
                }
            }) ?: result.error("NO_MANAGER", "FingerprintManager not initialized", null)
        } catch (e: Exception) {
            result.error("SCAN_ERROR", e.message, null)
        }
    }

    private fun stopScanning(result: MethodChannel.Result) {
        result.success(fingerprintManager?.stopScanning() ?: false)
    }

    private fun dispose(result: MethodChannel.Result) {
        result.success(fingerprintManager?.dispose() ?: false)
        fingerprintManager = null
    }

    private fun isBiometricAvailable(result: MethodChannel.Result) {
        try {
            val ctx = context ?: return result.error("NO_CONTEXT", "Context not available", null)
            val biometricManager = BiometricManager.from(ctx)
            val available = biometricManager.canAuthenticate(BiometricManager.Authenticators.BIOMETRIC_WEAK) == BiometricManager.BIOMETRIC_SUCCESS
            result.success(available)
        } catch (e: Exception) {
            result.error("BIOMETRIC_ERROR", e.message, null)
        }
    }

    private fun getAvailableDevices(result: MethodChannel.Result) {
    val devices = fingerprintManager?.getAvailableDevices() ?: emptyList<String>()
    result.success(devices)
}

    private fun compareTemplates(template1: String?, template2: String?, result: MethodChannel.Result) {
    if (template1 == null || template2 == null) {
        result.error("INVALID_TEMPLATES", "Templates cannot be null", null)
        return
    }
    val similarity = fingerprintManager?.compareTemplates(template1, template2) ?: 0.0
    result.success(similarity)
}

    private fun setConfig(config: Map<String, Any>?, result: MethodChannel.Result) {
    val success = fingerprintManager?.setConfig(config) ?: false
    result.success(success)
}

    private fun getDeviceInfo(result: MethodChannel.Result) {
        //val ctx = context ?: return result.error("NO_CONTEXT", "Context not available", null)
        val info = fingerprintManager?.getDeviceInfo()
        result.success(info?.let {
            mapOf(
                "androidModel" to it.androidModel,
                "manufacturer" to it.manufacturer,
                "androidVersion" to it.androidVersion,
                "sdkInt" to it.sdkInt,
                "hasFingerprintHardware" to it.hasFingerprintHardware,
                "scannerModel" to it.scannerModel,
                "scannerSerial" to it.scannerSerial,
                "scannerFirmware" to it.scannerFirmware,
                "supportedBiometricTypes" to it.supportedBiometricTypes
            )
        } ?: emptyMap<String, Any>())
    }

    override fun onAttachedToActivity(binding: ActivityPluginBinding) {
        activity = binding.activity
    }

    override fun onDetachedFromActivityForConfigChanges() {
        activity = null
    }

    override fun onReattachedToActivityForConfigChanges(binding: ActivityPluginBinding) {
        activity = binding.activity
    }

    override fun onDetachedFromActivity() {
        activity = null
    }

    override fun onDetachedFromEngine(@NonNull binding: FlutterPlugin.FlutterPluginBinding) {
        channel.setMethodCallHandler(null)
    }
}
