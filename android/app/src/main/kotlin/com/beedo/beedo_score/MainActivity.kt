package com.beedo.beedo_score

import android.content.ClipData
import android.content.Intent
import androidx.core.content.FileProvider
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel
import java.io.File
import java.util.concurrent.Executors

class MainActivity : FlutterActivity() {
    private val shareChannelName = "com.beedo.beedo_score/share"
    private val ioExecutor = Executors.newSingleThreadExecutor()

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)

        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, shareChannelName)
            .setMethodCallHandler { call, result ->
                if (call.method == "shareApk") {
                    shareInstalledApk(result)
                } else {
                    result.notImplemented()
                }
            }
    }

    private fun shareInstalledApk(result: MethodChannel.Result) {
        ioExecutor.execute {
            try {
                val sourceApk = File(applicationInfo.sourceDir)
                val shareDir = File(cacheDir, "shared_apk").apply {
                    if (!exists()) mkdirs()
                }
                val destApk = File(shareDir, "Beedo-Score.apk")

                // Copy only if missing or size/timestamp changed so repeat shares are instant.
                if (!destApk.exists() || destApk.length() != sourceApk.length()) {
                    sourceApk.inputStream().use { input ->
                        destApk.outputStream().use { output ->
                            input.copyTo(output)
                        }
                    }
                }

                val apkUri = FileProvider.getUriForFile(
                    this,
                    "${applicationContext.packageName}.fileprovider",
                    destApk
                )

                val sendIntent = Intent(Intent.ACTION_SEND).apply {
                    type = "application/vnd.android.package-archive"
                    putExtra(Intent.EXTRA_STREAM, apkUri)
                    putExtra(Intent.EXTRA_SUBJECT, "Beedo Score")
                    clipData = ClipData.newRawUri("Beedo-Score.apk", apkUri)
                    addFlags(Intent.FLAG_GRANT_READ_URI_PERMISSION)
                }

                val chooser = Intent.createChooser(sendIntent, "مشاركة تطبيق Beedo Score")
                chooser.addFlags(Intent.FLAG_GRANT_READ_URI_PERMISSION)

                runOnUiThread {
                    startActivity(chooser)
                    result.success(true)
                }
            } catch (e: Exception) {
                runOnUiThread {
                    result.error("SHARE_APK_FAILED", e.message, null)
                }
            }
        }
    }

    override fun onDestroy() {
        ioExecutor.shutdown()
        super.onDestroy()
    }
}
