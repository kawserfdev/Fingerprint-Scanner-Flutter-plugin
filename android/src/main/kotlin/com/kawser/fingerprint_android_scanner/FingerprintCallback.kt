package com.kawser.fingerprint_android_scanner

interface FingerprintCallback {
    fun onSuccess(result: Map<String, Any>)
    fun onError(errorMessage: String)
}