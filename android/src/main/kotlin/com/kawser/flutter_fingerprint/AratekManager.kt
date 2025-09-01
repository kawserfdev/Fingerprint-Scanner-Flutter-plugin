package com.kawser.flutter_fingerprint

import android.app.Activity
import android.content.Context
import android.os.Build
import android.util.Base64
import java.io.ByteArrayOutputStream
import kotlin.random.Random
import android.graphics.Bitmap
import android.graphics.Color

class FingerprintManager(private val context: Context, private val activity: Activity) {

    private var currentConfig: Map<String, Any>? = null
    private var currentStatus: String = "not_initialized"
    private var isScanning: Boolean = false

    fun initialize(config: Map<String, Any>?): Boolean {
        return try {
            // Here you would initialize the Aratek SDK
            // For now, we'll just simulate a successful initialization
            currentConfig = config
            currentStatus = "ready"
            true
        } catch (e: Exception) {
            currentStatus = "error"
            false
        }
    }

    fun getStatus(): String {
        return currentStatus
    }

    fun scanFingerprint(callback: FingerprintCallback) {
        if (currentStatus != "ready") {
            callback.onError("Scanner not ready")
            return
        }

        isScanning = true
        currentStatus = "scanning"

        // Simulate a fingerprint scan after a short delay
        Thread {
            try {
                Thread.sleep(2000) // Simulate scanning time
                if (isScanning) {
                    val mockImageData = generateMockImageData()
                    val mockTemplateData = generateMockTemplateData()
                    val qualityScore = Random.nextInt(70, 100)

                    val fingerprintResult = mapOf(
                        "success" to true,
                        "imageData" to mockImageData,
                        "templateData" to mockTemplateData,
                        "qualityScore" to qualityScore,
                        "scanId" to "aratek_scan_${System.currentTimeMillis()}",
                        "rawData" to mapOf(
                            "deviceType" to "aratek_scanner",
                            "timestamp" to System.currentTimeMillis()
                        )
                    )
                    activity.runOnUiThread {
                        callback.onSuccess(fingerprintResult)
                    }
                }
            } catch (e: InterruptedException) {
                activity.runOnUiThread {
                    callback.onError("Scan interrupted")
                }
            } finally {
                isScanning = false
                currentStatus = "ready"
            }
        }.start()
    }

    fun stopScanning(): Boolean {
        return try {
            if (isScanning) {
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
            currentConfig = null
            currentStatus = "not_initialized"
            true
        } catch (e: Exception) {
            false
        }
    }
    
    fun isBiometricAvailable(): Boolean {
        // In a real implementation, you would check if the Aratek device is connected and ready
        return true
    }

    fun getAvailableDevices(): List<String> {
        // In a real implementation, you would query the Aratek SDK for connected devices
        return listOf("Aratek Bione-SDK")
    }

    fun compareTemplates(template1: String, template2: String): Double {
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
            "deviceModel" to "Z90",
            "androidVersion" to Build.VERSION.RELEASE,
            "sdkVersion" to Build.VERSION.SDK_INT,
            "manufacturer" to "BLESSX",
            "hasFingerprint" to true,
            "supportedTypes" to listOf("fingerprint")
        )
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