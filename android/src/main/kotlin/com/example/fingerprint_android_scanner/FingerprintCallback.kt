package com.example.flutter_fingerprint_scanner

interface FingerprintCallback {
    fun onSuccess(result: Map<String, Any>)
    fun onError(errorMessage: String)
}