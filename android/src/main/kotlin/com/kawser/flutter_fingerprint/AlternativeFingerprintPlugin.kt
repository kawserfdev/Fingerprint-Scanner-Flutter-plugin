package com.kawser.flutter_fingerprint_example

import android.content.Context
import io.flutter.embedding.engine.plugins.FlutterPlugin
import io.flutter.plugin.common.MethodCall
import io.flutter.plugin.common.MethodChannel
import io.flutter.plugin.common.MethodChannel.MethodCallHandler
import io.flutter.plugin.common.MethodChannel.Result

class AlternativeFingerprintPlugin: FlutterPlugin, MethodCallHandler {
    private lateinit var channel: MethodChannel
    private lateinit var context: Context
    
    override fun onAttachedToEngine(flutterPluginBinding: FlutterPlugin.FlutterPluginBinding) {
        channel = MethodChannel(flutterPluginBinding.binaryMessenger, "alternative_fingerprint")
        channel.setMethodCallHandler(this)
        context = flutterPluginBinding.applicationContext
    }

    override fun onMethodCall(call: MethodCall, result: Result) {
        when (call.method) {
            "isDeviceAvailable" -> {
                try {
                    val isAvailable = checkAlternativeDevice()
                    result.success(isAvailable)
                } catch (e: Exception) {
                    result.success(false)
                }
            }
            "authenticate" -> {
                try {
                    val reason = call.argument<String>("reason") ?: "Authenticate with Alternative Device"
                    val authResult = authenticateWithAlternative(reason)
                    result.success(authResult)
                } catch (e: Exception) {
                    result.success(mapOf(
                        "success" to false,
                        "error" to e.message
                    ))
                }
            }
            else -> {
                result.notImplemented()
            }
        }
    }

    private fun checkAlternativeDevice(): Boolean {
        return try {
            // Add logic to check for your alternative fingerprint device
            // This could be another USB device, serial device, etc.
            
            // Placeholder - replace with actual device detection
            false
        } catch (e: Exception) {
            false
        }
    }

    private fun authenticateWithAlternative(reason: String): Map<String, Any> {
        return try {
            // Add alternative device authentication logic
            mapOf(
                "success" to false,
                "error" to "Alternative device not implemented yet"
            )
        } catch (e: Exception) {
            mapOf(
                "success" to false,
                "error" to e.message
            )
        }
    }

    override fun onDetachedFromEngine(binding: FlutterPlugin.FlutterPluginBinding) {
        channel.setMethodCallHandler(null)
    }
}