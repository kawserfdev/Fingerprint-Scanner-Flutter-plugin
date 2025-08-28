// package com.kawser.flutter_fingerprint

// import android.app.Activity
// import android.content.Context
// import android.os.Build
// import android.util.Base64
// import androidx.biometric.BiometricManager
// import androidx.biometric.BiometricPrompt
// import androidx.core.content.ContextCompat
// import androidx.fragment.app.FragmentActivity
// import java.util.concurrent.Executor
// import kotlin.random.Random
// import android.graphics.Bitmap
// import android.graphics.Color
// import java.io.ByteArrayOutputStream
// // import com.aratek.fp.AraBMApiDev
// // import com.aratek.fp.AraBMApiFp

// class FingerprintManager(private val context: Context, private val activity: Activity) {
    
//     private var currentConfig: Map<String, Any>? = null
//     private var currentStatus: String = "not_initialized"
//     private var biometricPrompt: BiometricPrompt? = null
//     private var isScanning: Boolean = false
//     //private var araDev: AraBMApiDev? = null
//     //private var araFp: AraBMApiFp? = null
    
//     fun initialize(config: Map<String, Any>?): Boolean {
//         return try {
//             // Initialize Aratek device
//             // araDev = AraBMApiDev()
//             // araFp = AraBMApiFp()
//             // araDev?.init(context)
//             // araFp?.init()

//             currentConfig = config
//             currentStatus = "ready"
//             true
//         } catch (e: Exception) {
//             currentStatus = "error"
//             false
//         }
//     }
    
//     fun getStatus(): String {
//         return currentStatus
//     }
//     private var hasResponded = false
// fun scanFingerprint(callback: FingerprintCallback) {
//     hasResponded = false
//     if (currentStatus != "ready") {
//         callback.onError("Scanner not ready")
//         return
//     }

//     // Aratek scanner integration
//     // try {
//     //     if (araFp != null) { // araFp = your Aratek SDK object
//     //         currentStatus = "scanning"
//     //         val template = araFp?.captureTemplate() // SDK method
//     //         val image = araFp?.captureImage()       // SDK method

//     //         val fingerprintResult = mapOf(
//     //             "success" to true,
//     //             "imageData" to Base64.encodeToString(image, Base64.NO_WRAP),
//     //             "templateData" to Base64.encodeToString(template, Base64.NO_WRAP),
//     //             "qualityScore" to 95,
//     //             "scanId" to "scan_${System.currentTimeMillis()}",
//     //             "rawData" to mapOf(
//     //                 "deviceType" to "aratek",
//     //                 "timestamp" to System.currentTimeMillis()
//     //             )
//     //         )
//     //         hasResponded = true
//     //         callback.onSuccess(fingerprintResult)
//     //         return
//     //     }
//     // } catch (e: Exception) {
//     //     if (!hasResponded) {
//     //         hasResponded = true
//     //         callback.onError("Aratek scan failed: ${e.message}")
//     //         return
//     //     }
//     // }

//     // Fallback: Android BiometricPrompt
//     if (activity !is FragmentActivity) {
//         callback.onError("Activity must be FragmentActivity")
//         return
//     }

//     val executor: Executor = ContextCompat.getMainExecutor(context)
//     biometricPrompt = BiometricPrompt(activity as FragmentActivity, executor,
//         object : BiometricPrompt.AuthenticationCallback() {
//             override fun onAuthenticationSucceeded(result: BiometricPrompt.AuthenticationResult) {
//                 super.onAuthenticationSucceeded(result)
//                 if (!hasResponded) {
//                     hasResponded = true
//                     currentStatus = "ready"
//                     isScanning = false

//                     val fingerprintResult = mapOf(
//                         "success" to true,
//                         "imageData" to generateMockImageData(),
//                         "templateData" to generateMockTemplateData(),
//                         "qualityScore" to Random.nextInt(70, 100),
//                         "scanId" to "scan_${System.currentTimeMillis()}",
//                         "rawData" to mapOf(
//                             "deviceType" to "android_biometric",
//                             "timestamp" to System.currentTimeMillis(),
//                             "userId" to result.cryptoObject?.let { "encrypted_user_data" }
//                         )
//                     )
//                     callback.onSuccess(fingerprintResult)
//                 }
//             }

//             override fun onAuthenticationError(errorCode: Int, errString: CharSequence) {
//                 super.onAuthenticationError(errorCode, errString)
//                 if (!hasResponded) {
//                     hasResponded = true
//                     currentStatus = "ready"
//                     isScanning = false
//                     callback.onError("Authentication error: $errString")
//                 }
//             }

//             override fun onAuthenticationFailed() {}
//         })

//     val promptInfo = BiometricPrompt.PromptInfo.Builder()
//         .setTitle("Fingerprint Authentication")
//         .setSubtitle("Place your finger on the sensor")
//         .setNegativeButtonText("Cancel")
//         .build()

//     currentStatus = "scanning"
//     isScanning = true
//     biometricPrompt?.authenticate(promptInfo)
// }
    
//     fun stopScanning(): Boolean {
//         return try {
//             if (isScanning) {
//                 biometricPrompt?.cancelAuthentication()
//                 isScanning = false
//                 currentStatus = "ready"
//             }
//             true
//         } catch (e: Exception) {
//             false
//         }
//     }
    
//     fun dispose(): Boolean {
//         return try {
//             stopScanning()
//             biometricPrompt = null
//             currentConfig = null
//             currentStatus = "not_initialized"
//             true
//         } catch (e: Exception) {
//             false
//         }
//     }
    
//     fun getAvailableDevices(): List<String> {
//         val devices = mutableListOf<String>()
        
//         val biometricManager = BiometricManager.from(context)
//         when (biometricManager.canAuthenticate(BiometricManager.Authenticators.BIOMETRIC_WEAK)) {
//             BiometricManager.BIOMETRIC_SUCCESS -> {
//                 devices.add("Android Biometric Scanner")
//             }
//         }
//         // Aratek scanner detection
//         // try {
//         //     if (araDev != null && araFp != null) {
//         //         val count = araDev?.getDeviceCount() ?: 0
//         //         for (i in 0 until count) {
//         //             devices.add("Aratek Fingerprint Scanner #$i")
//         //         }
//         //     }
//         // } catch (e: Exception) {
//         //     // handle device not connected
//         // }
        
        
//         return devices
//     }
    
//     fun compareTemplates(template1: String, template2: String): Double {
//         // Simple mock comparison - in real implementation, 
//         // this would use proper biometric template matching algorithms
//         return if (template1 == template2) {
//             1.0
//         } else {
//             // Mock similarity calculation based on string similarity
//             val similarity = calculateStringSimilarity(template1, template2)
//             maxOf(0.0, minOf(1.0, similarity))
//         }
//     }
    
//     fun setConfig(config: Map<String, Any>?): Boolean {
//         return try {
//             currentConfig = config
//             true
//         } catch (e: Exception) {
//             false
//         }
//     }
    
//     fun getDeviceInfo(): Map<String, Any> {
//         return mapOf(
//             "deviceModel" to Build.MODEL,
//             "androidVersion" to Build.VERSION.RELEASE,
//             "sdkVersion" to Build.VERSION.SDK_INT,
//             "manufacturer" to Build.MANUFACTURER,
//             "hasFingerprint" to hasFingerprint(),
//             "supportedTypes" to getSupportedBiometricTypes()
//         )
//     }
    
//     private fun hasFingerprint(): Boolean {
//         val biometricManager = BiometricManager.from(context)
//         return biometricManager.canAuthenticate(BiometricManager.Authenticators.BIOMETRIC_WEAK) == 
//                BiometricManager.BIOMETRIC_SUCCESS
//     }
    
//     private fun getSupportedBiometricTypes(): List<String> {
//         val types = mutableListOf<String>()
//         val biometricManager = BiometricManager.from(context)
        
//         if (biometricManager.canAuthenticate(BiometricManager.Authenticators.BIOMETRIC_WEAK) == 
//             BiometricManager.BIOMETRIC_SUCCESS) {
//             types.add("fingerprint")
//         }
        
//         return types
//     }
    
//     private fun generateMockImageData(): String {
//     // Create a 100x100 bitmap
//     val width = 100
//     val height = 100
//     val bmp = Bitmap.createBitmap(width, height, Bitmap.Config.ARGB_8888)

//     // Fill it with random colors (or a simple pattern)
//     for (x in 0 until width) {
//         for (y in 0 until height) {
//             val r = Random.nextInt(256)
//             val g = Random.nextInt(256)
//             val b = Random.nextInt(256)
//             bmp.setPixel(x, y, Color.rgb(r, g, b))
//         }
//     }

//     // Compress bitmap to PNG
//     val stream = ByteArrayOutputStream()
//     bmp.compress(Bitmap.CompressFormat.PNG, 100, stream)
//     val byteArray = stream.toByteArray()

//     // Encode as Base64
//     return Base64.encodeToString(byteArray, Base64.NO_WRAP)
// }
    
//     private fun generateMockTemplateData(): String {
//         // Generate mock template data
//         val mockTemplateBytes = ByteArray(256) { Random.nextInt(256).toByte() }
//         return Base64.encodeToString(mockTemplateBytes, Base64.DEFAULT)
//     }
    
//     private fun calculateStringSimilarity(str1: String, str2: String): Double {
//         val maxLen = maxOf(str1.length, str2.length)
//         if (maxLen == 0) return 1.0
        
//         val distance = levenshteinDistance(str1, str2)
//         return (maxLen - distance).toDouble() / maxLen
//     }
    
//     private fun levenshteinDistance(str1: String, str2: String): Int {
//         val matrix = Array(str1.length + 1) { IntArray(str2.length + 1) }
        
//         for (i in 0..str1.length) matrix[i][0] = i
//         for (j in 0..str2.length) matrix[0][j] = j
        
//         for (i in 1..str1.length) {
//             for (j in 1..str2.length) {
//                 val cost = if (str1[i - 1] == str2[j - 1]) 0 else 1
//                 matrix[i][j] = minOf(
//                     matrix[i - 1][j] + 1,      // deletion
//                     matrix[i][j - 1] + 1,      // insertion
//                     matrix[i - 1][j - 1] + cost // substitution
//                 )
//             }
//         }
        
//         return matrix[str1.length][str2.length]
//     }
// }





package com.kawser.flutter_fingerprint

import android.content.Context
import cn.com.aratek.fp.Bione
import cn.com.aratek.fp.FingerprintScanner

class AratekManager(private val context: Context) {

    private var fingerprintScanner: FingerprintScanner? = null

    fun initialize(): Boolean {
        fingerprintScanner = FingerprintScanner.getInstance(context)
        val powerOnResult = fingerprintScanner?.powerOn()
        if (powerOnResult != FingerprintScanner.RESULT_OK) {
            return false
        }
        val openResult = fingerprintScanner?.open()
        if (openResult != FingerprintScanner.RESULT_OK) {
            return false
        }
        val bioneResult = Bione.initialize(context, "")
        return bioneResult == Bione.RESULT_OK
    }

    fun scanFingerprint(callback: FingerprintCallback) {
        try {
            val captureResult = fingerprintScanner?.capture()
            if (captureResult?.error == FingerprintScanner.RESULT_OK) {
                val image = captureResult.data as cn.com.aratek.fp.FingerprintImage
                val extractResult = Bione.extractFeature(image)
                if (extractResult.error == Bione.RESULT_OK) {
                    val template = extractResult.data as ByteArray
                    val fingerprintResult = mapOf(
                        "success" to true,
                        "templateData" to template
                    )
                    callback.onSuccess(fingerprintResult)
                } else {
                    callback.onError("Error extracting feature: ${extractResult.error}")
                }
            } else {
                callback.onError("Error capturing fingerprint: ${captureResult?.error}")
            }
        } catch (e: Exception) {
            callback.onError("Exception during fingerprint scan: ${e.message}")
        }
    }

    fun compareTemplates(template1: ByteArray, template2: ByteArray): Double {
        val result = Bione.verify(template1, template2)
        return if (result.error == Bione.RESULT_OK) {
            result.data as Double
        } else {
            0.0
        }
    }

    fun dispose() {
        fingerprintScanner?.close()
        fingerprintScanner?.powerOff()
        Bione.exit()
    }
}
