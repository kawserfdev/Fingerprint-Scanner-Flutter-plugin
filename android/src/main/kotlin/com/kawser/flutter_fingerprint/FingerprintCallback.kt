package com.kawser.flutter_fingerprint

interface FingerprintCallback {
    fun onSuccess(result: Map<String, Any>)
    fun onError(errorMessage: String)
}