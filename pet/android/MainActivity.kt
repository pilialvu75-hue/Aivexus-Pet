package com.aivexus.aivexus_pet
import android.content.Intent
import android.net.Uri
import android.provider.Settings
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

class MainActivity : FlutterActivity() {
    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger,"aivexus/pet").setMethodCallHandler { call,result ->
            when(call.method) {
                "start" -> {
                    if (!Settings.canDrawOverlays(this)) {
                        startActivity(Intent(Settings.ACTION_MANAGE_OVERLAY_PERMISSION,Uri.parse("package:$packageName")))
                        result.success(false)
                    } else {
                        try {
                            startForegroundService(Intent(this,PetOverlayService::class.java))
                            result.success(true)
                        } catch(e: Exception) { result.error("START_FAILED",e.message,null) }
                    }
                }
                "stop" -> { stopService(Intent(this,PetOverlayService::class.java));result.success(true) }
                else -> result.notImplemented()
            }
        }
    }
}
