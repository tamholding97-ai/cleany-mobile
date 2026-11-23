package com.sayndtech.cleany

import android.content.pm.PackageManager
import android.os.Build
import io.flutter.embedding.android.FlutterFragmentActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel
import io.flutter.plugins.GeneratedPluginRegistrant
import java.security.MessageDigest

class MainActivity: FlutterFragmentActivity() {
    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        GeneratedPluginRegistrant.registerWith(flutterEngine)
        // Google Places (New) checks the key's Android restriction against
        // the package and the SHA-1 of the certificate the app is signed with.
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, "cleany/app_signature")
            .setMethodCallHandler { call, result ->
                if (call.method == "sha1") result.success(signingSha1()) else result.notImplemented()
            }
    }

    private fun signingSha1(): String? = try {
        val pm = packageManager
        val cert: ByteArray? = if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.P) {
            val info = pm.getPackageInfo(packageName, PackageManager.GET_SIGNING_CERTIFICATES).signingInfo
            info?.apkContentsSigners?.firstOrNull()?.toByteArray()
        } else {
            @Suppress("DEPRECATION")
            pm.getPackageInfo(packageName, PackageManager.GET_SIGNATURES).signatures?.firstOrNull()?.toByteArray()
        }
        cert?.let { bytes ->
            MessageDigest.getInstance("SHA-1").digest(bytes).joinToString("") { "%02X".format(it) }
        }
    } catch (e: Exception) {
        null
    }
}
