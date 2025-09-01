package com.kawser.flutter_fingerprint_example

import io.flutter.embedding.android.FlutterFragmentActivity
import io.flutter.embedding.engine.FlutterEngine

class MainActivity: FlutterFragmentActivity() {
    
    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        
        // Register the Aratek plugin
        flutterEngine.plugins.add(AratekFingerprintPlugin())
        
        // Register alternative fingerprint plugin
        flutterEngine.plugins.add(AlternativeFingerprintPlugin())
        
        println("Custom fingerprint plugins registered successfully")
    }
}