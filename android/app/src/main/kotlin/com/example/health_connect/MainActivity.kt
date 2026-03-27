package com.example.health_connect

import android.content.Intent
import android.net.Uri
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.EventChannel
import io.flutter.plugin.common.MethodChannel

class MainActivity : FlutterActivity() {
    private var healthEventChannel: HealthEventChannel? = null
    private var systemChannel: MethodChannel? = null

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        val channel = EventChannel(
            flutterEngine.dartExecutor.binaryMessenger,
            "com.example.health_connect/health_stream"
        )
        healthEventChannel = HealthEventChannel(this, channel)

        systemChannel = MethodChannel(
            flutterEngine.dartExecutor.binaryMessenger,
            "com.example.health_connect/system"
        ).also { channel ->
            channel.setMethodCallHandler { call, result ->
                when (call.method) {
                    "openHealthConnectStore" -> result.success(openHealthConnectStore())
                    else -> result.notImplemented()
                }
            }
        }
    }

    override fun onDestroy() {
        systemChannel?.setMethodCallHandler(null)
        healthEventChannel?.dispose()
        super.onDestroy()
    }

    private fun openHealthConnectStore(): Boolean {
        val intents = listOf(
            Intent(
                Intent.ACTION_VIEW,
                Uri.parse(
                    "market://details?id=com.google.android.apps.healthdata&url=healthconnect%3A%2F%2Fonboarding"
                )
            ).apply {
                setPackage("com.android.vending")
                addFlags(Intent.FLAG_ACTIVITY_NEW_TASK)
                putExtra("overlay", true)
                putExtra("callerId", packageName)
            },
            Intent(
                Intent.ACTION_VIEW,
                Uri.parse("https://play.google.com/store/apps/details?id=com.google.android.apps.healthdata")
            ).apply {
                addFlags(Intent.FLAG_ACTIVITY_NEW_TASK)
            },
        )

        for (intent in intents) {
            if (intent.resolveActivity(packageManager) != null) {
                startActivity(intent)
                return true
            }
        }

        return false
    }
}
