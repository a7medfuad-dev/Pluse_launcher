package com.ahmed.pulse_launcher

import android.app.ActivityManager
import android.content.BroadcastReceiver
import android.content.Context
import android.content.Intent
import android.content.IntentFilter
import android.content.pm.PackageManager
import android.graphics.Bitmap
import android.graphics.Canvas
import android.graphics.drawable.Drawable
import android.net.Uri
import android.os.Build
import android.os.Bundle
import android.os.Environment
import android.os.Handler
import android.os.Looper
import android.os.StatFs
import android.provider.MediaStore
import android.provider.Settings
import android.provider.Telephony
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel
import java.io.ByteArrayOutputStream
import java.util.concurrent.Executors

class MainActivity : FlutterActivity() {
    private var channel: MethodChannel? = null
    private val worker = Executors.newSingleThreadExecutor()
    private val ui = Handler(Looper.getMainLooper())

    // Tells Flutter when an app is installed, removed or updated,
    // so new apps land on the last page straight away.
    private val packageReceiver = object : BroadcastReceiver() {
        override fun onReceive(context: Context?, intent: Intent?) {
            ui.post { channel?.invokeMethod("appsChanged", null) }
        }
    }

    override fun onCreate(savedInstanceState: Bundle?) {
        super.onCreate(savedInstanceState)
        val filter = IntentFilter().apply {
            addAction(Intent.ACTION_PACKAGE_ADDED)
            addAction(Intent.ACTION_PACKAGE_REMOVED)
            addAction(Intent.ACTION_PACKAGE_CHANGED)
            addDataScheme("package")
        }
        if (Build.VERSION.SDK_INT >= 33) {
            registerReceiver(packageReceiver, filter, Context.RECEIVER_EXPORTED)
        } else {
            @Suppress("UnspecifiedRegisterReceiverFlag")
            registerReceiver(packageReceiver, filter)
        }
    }

    override fun onDestroy() {
        try {
            unregisterReceiver(packageReceiver)
        } catch (e: Exception) {
            // already unregistered
        }
        super.onDestroy()
    }

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        val ch = MethodChannel(flutterEngine.dartExecutor.binaryMessenger, "pulse/system")
        channel = ch
        ch.setMethodCallHandler { call, result ->
            val pkg = call.argument<String>("package")
            when (call.method) {
                "getApps" -> worker.execute {
                    try {
                        val apps = loadApps()
                        ui.post { result.success(apps) }
                    } catch (e: Exception) {
                        ui.post { result.error("APPS", e.message, null) }
                    }
                }
                "defaultDock" -> {
                    result.success(defaultDock())
                }
                "launch" -> {
                    val intent = pkg?.let { packageManager.getLaunchIntentForPackage(it) }
                    if (intent != null) {
                        intent.addFlags(Intent.FLAG_ACTIVITY_NEW_TASK)
                        startActivity(intent)
                        result.success(true)
                    } else {
                        result.success(false)
                    }
                }
                "appInfo" -> {
                    open(Intent(Settings.ACTION_APPLICATION_DETAILS_SETTINGS, Uri.parse("package:$pkg")))
                    result.success(null)
                }
                "uninstall" -> {
                    open(Intent(Intent.ACTION_DELETE, Uri.parse("package:$pkg")))
                    result.success(null)
                }
                "homeSettings" -> {
                    open(Intent(Settings.ACTION_HOME_SETTINGS))
                    result.success(null)
                }
                "systemSettings" -> {
                    open(Intent(Settings.ACTION_SETTINGS))
                    result.success(null)
                }
                "memory" -> {
                    val info = ActivityManager.MemoryInfo()
                    (getSystemService(Context.ACTIVITY_SERVICE) as ActivityManager).getMemoryInfo(info)
                    result.success(mapOf("total" to info.totalMem, "avail" to info.availMem))
                }
                "storage" -> {
                    val s = StatFs(Environment.getDataDirectory().path)
                    result.success(mapOf("total" to s.totalBytes, "avail" to s.availableBytes))
                }
                else -> result.notImplemented()
            }
        }
    }

    // Home button pressed while Pulse is already the foreground launcher.
    override fun onNewIntent(intent: Intent) {
        super.onNewIntent(intent)
        if (intent.hasCategory(Intent.CATEGORY_HOME)) {
            channel?.invokeMethod("onHome", null)
        }
    }

    private fun open(intent: Intent) {
        intent.addFlags(Intent.FLAG_ACTIVITY_NEW_TASK)
        try {
            startActivity(intent)
        } catch (e: Exception) {
            // Some OEMs don't expose every settings screen.
        }
    }

    private fun loadApps(): List<Map<String, Any>> {
        val pm = packageManager
        val query = Intent(Intent.ACTION_MAIN).addCategory(Intent.CATEGORY_LAUNCHER)
        return pm.queryIntentActivities(query, 0)
            .filter { it.activityInfo.packageName != packageName }
            .distinctBy { it.activityInfo.packageName }
            .map {
                mapOf(
                    "label" to it.loadLabel(pm).toString(),
                    "package" to it.activityInfo.packageName,
                    "icon" to toPng(it.loadIcon(pm)),
                    "installed" to installTime(it.activityInfo.packageName),
                )
            }
            .sortedBy { (it["label"] as String).lowercase() }
    }

    private fun installTime(pkg: String): Long = try {
        packageManager.getPackageInfo(pkg, 0).firstInstallTime
    } catch (e: Exception) {
        0L
    }

    private fun resolve(intent: Intent): String? =
        packageManager.resolveActivity(intent, PackageManager.MATCH_DEFAULT_ONLY)
            ?.activityInfo?.packageName
            ?.takeIf { it != "android" }

    /** Phone, messages, browser, camera — whatever the system uses by default. */
    private fun defaultDock(): List<String> {
        val sms = try {
            Telephony.Sms.getDefaultSmsPackage(this)
        } catch (e: Exception) {
            null
        }
        return listOfNotNull(
            resolve(Intent(Intent.ACTION_DIAL)),
            sms,
            resolve(Intent(Intent.ACTION_VIEW, Uri.parse("https://example.com")).addCategory(Intent.CATEGORY_BROWSABLE)),
            resolve(Intent(MediaStore.ACTION_IMAGE_CAPTURE)),
        ).distinct()
    }

    private fun toPng(d: Drawable): ByteArray {
        val size = 144
        val bmp = Bitmap.createBitmap(size, size, Bitmap.Config.ARGB_8888)
        d.setBounds(0, 0, size, size)
        d.draw(Canvas(bmp))
        val out = ByteArrayOutputStream()
        bmp.compress(Bitmap.CompressFormat.PNG, 100, out)
        return out.toByteArray()
    }
}
