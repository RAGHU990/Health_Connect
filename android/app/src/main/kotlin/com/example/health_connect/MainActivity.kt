package com.example.health_connect

import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.EventChannel

class MainActivity : FlutterActivity() {
    private var healthEventChannel: HealthEventChannel? = null

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        val channel = EventChannel(
            flutterEngine.dartExecutor.binaryMessenger,
            "com.example.health_connect/health_stream"
        )
        healthEventChannel = HealthEventChannel(this, channel)
    }

    override fun onDestroy() {
        healthEventChannel?.dispose()
        super.onDestroy()
    }
}
