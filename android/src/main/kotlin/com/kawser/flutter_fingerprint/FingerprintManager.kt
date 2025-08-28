package com.kawser.flutter_fingerprint

import android.app.Activity
import android.content.Context
import android.os.Build
import android.util.Base64
import androidx.biometric.BiometricManager
import androidx.biometric.BiometricPrompt
import androidx.core.content.ContextCompat
import androidx.fragment.app.FragmentActivity
import java.util.concurrent.Executor
import kotlin.random.Random
import android.graphics.Bitmap
import android.graphics.Color
import java.io.ByteArrayOutputStream

enum class ScannerType {
    ANDROID_BIOMETRIC,
    ARATEK,
    NONE
}

class FingerprintManager(private val context: Context, private val activity: Activity) {

    private var currentConfig: Map<String, Any>? = null
    private var currentStatus: String = "not_initialized"
    private var biometricPrompt: BiometricPrompt? = null
    private var isScanning: Boolean = false
    private var aratekManager: AratekManager? = null
    private var scannerType: ScannerType = ScannerType.NONE

    fun initialize(config: Map<String, Any>?): Boolean {
        currentConfig = config
        // First, try to initialize Aratek scanner
        aratekManager = AratekManager(context)
        if (aratekManager?.initialize() == true) {
            scannerType = ScannerType.ARATEK
            currentStatus = "ready"
            return true
        }

        // If Aratek scanner fails, fall back to Android Biometric
        val biometricManager = BiometricManager.from(context)
        if (biometricManager.canAuthenticate(BiometricManager.Authenticators.BIOMETRIC_WEAK) == BiometricManager.BIOMETRIC_SUCCESS) {
            scannerType = ScannerType.ANDROID_BIOMETRIC
            currentStatus = "ready"
            return true
        }

        currentStatus = "error"
        return false
    }

    fun getStatus(): String {
        return currentStatus
    }

    private var hasResponded = false
    fun scanFingerprint(callback: FingerprintCallback) {
        hasResponded = false
        if (currentStatus != "ready") {
            callback.onError("Scanner not ready")
            return
        }

        when (scannerType) {
            ScannerType.ARATEK -> {
                aratekManager?.scanFingerprint(callback)
            }
            ScannerType.ANDROID_BIOMETRIC -> {
                if (activity !is FragmentActivity) {
                    callback.onError("Activity must be FragmentActivity")
                    return
                }

                val executor: Executor = ContextCompat.getMainExecutor(context)
                biometricPrompt = BiometricPrompt(activity as FragmentActivity, executor,
                    object : BiometricPrompt.AuthenticationCallback() {
                        override fun onAuthenticationSucceeded(result: BiometricPrompt.AuthenticationResult) {
                            super.onAuthenticationSucceeded(result)
                            currentStatus = "ready"
                            isScanning = false

                            val mockImageData = generateMockImageData()
                            val mockTemplateData = generateMockTemplateData()
                            val qualityScore = Random.nextInt(70, 100)

                            val fingerprintResult = mapOf(
                                "success" to true,
                                "imageData" to mockImageData,
                                "templateData" to mockTemplateData,
                                "qualityScore" to qualityScore,
                                "scanId" to "scan_${System.currentTimeMillis()}",
                                "rawData" to mapOf(
                                    "deviceType" to "android_biometric",
                                    "timestamp" to System.currentTimeMillis(),
                                    "userId" to result.cryptoObject?.let { "encrypted_user_data" }
                                )
                            )
                            if (!hasResponded) {
                                hasResponded = true
                                callback.onSuccess(fingerprintResult)
                            }
                        }

                        override fun onAuthenticationError(errorCode: Int, errString: CharSequence) {
                            super.onAuthenticationError(errorCode, errString)
                            currentStatus = "ready"
                            isScanning = false
                            if (!hasResponded) {
                                hasResponded = true
                                callback.onError("Authentication error: $errString")
                            }
                        }

                        override fun onAuthenticationFailed() {
                            //super.onAuthenticationFailed()
                            // Don't change status on failed attempts, keep scanning
                            // callback.onError("Authentication failed. Please try again.")
                        }
                    })

                val promptInfo = BiometricPrompt.PromptInfo.Builder()
                    .setTitle("Fingerprint Authentication")
                    .setSubtitle("Place your finger on the sensor")
                    .setNegativeButtonText("Cancel")
                    .build()

                currentStatus = "scanning"
                isScanning = true
                biometricPrompt?.authenticate(promptInfo)
            }
            ScannerType.NONE -> {
                callback.onError("No scanner available")
            }
        }
    }

    fun stopScanning(): Boolean {
        return try {
            if (isScanning) {
                biometricPrompt?.cancelAuthentication()
                isScanning = false
                currentStatus = "ready"
            }
            true
        } catch (e: Exception) {
            false
        }
    }

    fun dispose(): Boolean {
        return try {
            stopScanning()
            aratekManager?.dispose()
            biometricPrompt = null
            currentConfig = null
            currentStatus = "not_initialized"
            true
        } catch (e: Exception) {
            false
        }
    }

    fun getAvailableDevices(): List<String> {
        val devices = mutableListOf<String>()
        if (scannerType == ScannerType.ARATEK) {
            devices.add("Aratek Fingerprint Scanner")
        }
        val biometricManager = BiometricManager.from(context)
        when (biometricManager.canAuthenticate(BiometricManager.Authenticators.BIOMETRIC_WEAK)) {
            BiometricManager.BIOMETRIC_SUCCESS -> {
                devices.add("Android Biometric Scanner")
            }
        }
        return devices
    }

    fun compareTemplates(template1: String, template2: String): Double {
        return when (scannerType) {
            ScannerType.ARATEK -> {
                val t1 = Base64.decode(template1, Base64.DEFAULT)
                val t2 = Base64.decode(template2, Base64.DEFAULT)
                aratekManager?.compareTemplates(t1, t2) ?: 0.0
            }
            ScannerType.ANDROID_BIOMETRIC -> {
                // Simple mock comparison - in real implementation,
                // this would use proper biometric template matching algorithms
                return if (template1 == template2) {
                    1.0
                } else {
                    // Mock similarity calculation based on string similarity
                    val similarity = calculateStringSimilarity(template1, template2)
                    maxOf(0.0, minOf(1.0, similarity))
                }
            }
            ScannerType.NONE -> 0.0
        }
    }
    
    fun setConfig(config: Map<String, Any>?): Boolean {
        return try {
            currentConfig = config
            true
        } catch (e: Exception) {
            false
        }
    }
    
    fun getDeviceInfo(): Map<String, Any> {
        return mapOf(
            "deviceModel" to Build.MODEL,
            "androidVersion" to Build.VERSION.RELEASE,
            "sdkVersion" to Build.VERSION.SDK_INT,
            "manufacturer" to Build.MANUFACTURER,
            "hasFingerprint" to hasFingerprint(),
            "supportedTypes" to getSupportedBiometricTypes()
        )
    }
    
    private fun hasFingerprint(): Boolean {
        val biometricManager = BiometricManager.from(context)
        return biometricManager.canAuthenticate(BiometricManager.Authenticators.BIOMETRIC_WEAK) == 
               BiometricManager.BIOMETRIC_SUCCESS
    }
    
    private fun getSupportedBiometricTypes(): List<String> {
        val types = mutableListOf<String>()
        val biometricManager = BiometricManager.from(context)
        
        if (biometricManager.canAuthenticate(BiometricManager.Authenticators.BIOMETRIC_WEAK) == 
            BiometricManager.BIOMETRIC_SUCCESS) {
            types.add("fingerprint")
        }
        
        return types
    }
    
    private fun generateMockImageData(): String {
    // Create a 100x100 bitmap
    val width = 100
    val height = 100
    val bmp = Bitmap.createBitmap(width, height, Bitmap.Config.ARGB_8888)

    // Fill it with random colors (or a simple pattern)
    for (x in 0 until width) {
        for (y in 0 until height) {
            val r = Random.nextInt(256)
            val g = Random.nextInt(256)
            val b = Random.nextInt(256)
            bmp.setPixel(x, y, Color.rgb(r, g, b))
        }
    }

    // Compress bitmap to PNG
    val stream = ByteArrayOutputStream()
    bmp.compress(Bitmap.CompressFormat.PNG, 100, stream)
    val byteArray = stream.toByteArray()

    // Encode as Base64
    return Base64.encodeToString(byteArray, Base64.NO_WRAP)
}
    
    private fun generateMockTemplateData(): String {
        // Generate mock template data
        val mockTemplateBytes = ByteArray(256) { Random.nextInt(256).toByte() }
        return Base64.encodeToString(mockTemplateBytes, Base64.DEFAULT)
    }
    
    private fun calculateStringSimilarity(str1: String, str2: String): Double {
        val maxLen = maxOf(str1.length, str2.length)
        if (maxLen == 0) return 1.0
        
        val distance = levenshteinDistance(str1, str2)
        return (maxLen - distance).toDouble() / maxLen
    }
    
    private fun levenshteinDistance(str1: String, str2: String): Int {
        val matrix = Array(str1.length + 1) { IntArray(str2.length + 1) }
        
        for (i in 0..str1.length) matrix[i][0] = i
        for (j in 0..str2.length) matrix[0][j] = j
        
        for (i in 1..str1.length) {
            for (j in 1..str2.length) {
                val cost = if (str1[i - 1] == str2[j - 1]) 0 else 1
                matrix[i][j] = minOf(
                    matrix[i - 1][j] + 1,      // deletion
                    matrix[i][j - 1] + 1,      // insertion
                    matrix[i - 1][j - 1] + cost // substitution
                )
            }
        }
        
        return matrix[str1.length][str2.length]
    }
}