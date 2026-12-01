package com.ahmed.pulse_launcher

import android.annotation.SuppressLint
import android.app.ActivityManager
import android.app.WallpaperManager
import android.content.BroadcastReceiver
import android.content.Context
import android.content.Intent
import android.content.IntentFilter
import android.content.pm.PackageManager
import android.graphics.Bitmap
import android.graphics.BitmapFactory
import android.graphics.Canvas
import android.graphics.drawable.AdaptiveIconDrawable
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
    private val worker = Executors.newFixedThreadPool(2)
    private val ui = Handler(Looper.getMainLooper())

    // Tells Flutter when an app is installed, removed or updated.
    private val packageReceiver = object : BroadcastReceiver() {
        override fun onReceive(context: Context?, intent: Intent?) {
            ui.post { channel?.invokeMethod("appsChanged", null) }
        }
    }

    override fun onCreate(savedInstanceState: Bundle?) {
        super.onCreate(savedInstanceState)
        useHighestRefreshRate()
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

    override fun onResume() {
        super.onResume()
        useHighestRefreshRate()
    }

    override fun onDestroy() {
        try {
            unregisterReceiver(packageReceiver)
        } catch (e: Exception) {
            // already unregistered
        }
        super.onDestroy()
    }

    /** Flutter doesn't ask for 90/120 Hz on its own; pick the fastest mode at the current resolution. */
    private fun useHighestRefreshRate() {
        if (Build.VERSION.SDK_INT < 23) return
        try {
            @Suppress("DEPRECATION")
            val d = (if (Build.VERSION.SDK_INT >= 30) display else windowManager.defaultDisplay) ?: return
            val cur = d.mode
            val best = d.supportedModes
                .filter { it.physicalWidth == cur.physicalWidth && it.physicalHeight == cur.physicalHeight }
                .maxByOrNull { it.refreshRate } ?: return
            val lp = window.attributes
            if (lp.preferredDisplayModeId != best.modeId) {
                lp.preferredDisplayModeId = best.modeId
                window.attributes = lp
            }
        } catch (e: Exception) {
            // Some devices don't allow it; the system default stays.
        }
    }

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        val ch = MethodChannel(flutterEngine.dartExecutor.binaryMessenger, "pulse/system")
        channel = ch
        ch.setMethodCallHandler { call, result ->
            val pkg = call.argument<String>("package")
            when (call.method) {
                "getApps" -> background(result) { loadApps() }
                "getIcons" -> {
                    val pkgs = call.argument<List<String>>("packages") ?: emptyList()
                    val size = call.argument<Int>("size") ?: 192
                    background(result) { loadIcons(pkgs, size) }
                }
                "defaultDock" -> result.success(defaultDock())
                "launch" -> {
                    val intent = pkg?.let { packageManager.getLaunchIntentForPackage(it) }
                    if (intent != null) {
                        intent.addFlags(Intent.FLAG_ACTIVITY_NEW_TASK or Intent.FLAG_ACTIVITY_RESET_TASK_IF_NEEDED)
                        startActivity(intent)
                        result.success(true)
                    } else {
                        result.success(false)
                    }
                }
                "webSearch" -> {
                    val q = call.argument<String>("query") ?: ""
                    open(Intent(Intent.ACTION_WEB_SEARCH).putExtra("query", q)) ||
                        open(Intent(Intent.ACTION_VIEW, Uri.parse("https://www.google.com/search?q=" + Uri.encode(q))))
                    result.success(null)
                }
                "appInfo" -> done(result, open(Intent(Settings.ACTION_APPLICATION_DETAILS_SETTINGS, Uri.parse("package:$pkg"))))
                "uninstall" -> done(result, open(Intent(Intent.ACTION_DELETE, Uri.parse("package:$pkg"))))
                "homeSettings" -> done(result, open(Intent(Settings.ACTION_HOME_SETTINGS)))
                "systemSettings" -> done(result, open(Intent(Settings.ACTION_SETTINGS)))
                "displaySettings" -> done(result, open(Intent(Settings.ACTION_DISPLAY_SETTINGS)))
                "expandNotifications" -> done(result, statusBar("expandNotificationsPanel"))
                "expandQuickSettings" -> done(result, statusBar("expandSettingsPanel"))
                "setWallpaper" -> {
                    val png = call.argument<ByteArray>("png")
                    if (png == null) result.success(false) else background(result) { setWallpaper(png) }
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

    // Home button pressed while the launcher is already in front.
    override fun onNewIntent(intent: Intent) {
        super.onNewIntent(intent)
        if (intent.hasCategory(Intent.CATEGORY_HOME)) {
            channel?.invokeMethod("onHome", null)
        }
    }

    private fun background(result: MethodChannel.Result, work: () -> Any?) {
        worker.execute {
            try {
                val value = work()
                ui.post { result.success(value) }
            } catch (e: Exception) {
                ui.post { result.error("ERR", e.message, null) }
            }
        }
    }

    private fun done(result: MethodChannel.Result, ok: Boolean) = result.success(ok)

    private fun open(intent: Intent): Boolean {
        intent.addFlags(Intent.FLAG_ACTIVITY_NEW_TASK)
        return try {
            startActivity(intent)
            true
        } catch (e: Exception) {
            false
        }
    }

    /** Pull down the notification shade or quick settings (needs EXPAND_STATUS_BAR). */
    @SuppressLint("WrongConstant")
    private fun statusBar(method: String): Boolean = try {
        val service = getSystemService("statusbar")
        Class.forName("android.app.StatusBarManager").getMethod(method).invoke(service)
        true
    } catch (e: Exception) {
        false
    }

    private fun setWallpaper(png: ByteArray): Boolean {
        val bmp = BitmapFactory.decodeByteArray(png, 0, png.size) ?: return false
        val wm = WallpaperManager.getInstance(this)
        return if (Build.VERSION.SDK_INT >= 24) {
            wm.setBitmap(bmp, null, true, WallpaperManager.FLAG_SYSTEM or WallpaperManager.FLAG_LOCK)
            true
        } else {
            wm.setBitmap(bmp)
            true
        }
    }

    private fun loadApps(): List<Map<String, Any>> {
        val pm = packageManager
        val query = Intent(Intent.ACTION_MAIN).addCategory(Intent.CATEGORY_LAUNCHER)
        return pm.queryIntentActivities(query, 0)
            .filter { it.activityInfo.packageName != packageName }
            .distinctBy { it.activityInfo.packageName }
            .map {
                val p = it.activityInfo.packageName
                val info = try { pm.getPackageInfo(p, 0) } catch (e: Exception) { null }
                val category = if (Build.VERSION.SDK_INT >= 26) it.activityInfo.applicationInfo.category else -1
                mapOf(
                    "label" to it.loadLabel(pm).toString(),
                    "package" to p,
                    "installed" to (info?.firstInstallTime ?: 0L),
                    "updated" to (info?.lastUpdateTime ?: 0L),
                    "category" to category,
                )
            }
            .sortedBy { (it["label"] as String).lowercase() }
    }

    private fun loadIcons(pkgs: List<String>, size: Int): Map<String, Map<String, Any>> {
        val pm = packageManager
        val out = HashMap<String, Map<String, Any>>()
        for (p in pkgs) {
            try {
                val launch = pm.getLaunchIntentForPackage(p)
                val d: Drawable = launch?.let { pm.resolveActivity(it, 0)?.loadIcon(pm) } ?: pm.getApplicationIcon(p)
                val m = HashMap<String, Any>()
                if (Build.VERSION.SDK_INT >= 26 && d is AdaptiveIconDrawable) {
                    m["adaptive"] = true
                    m["full"] = toPng(renderLayers(listOfNotNull(d.background, d.foreground), size))
                    if (Build.VERSION.SDK_INT >= 33) {
                        d.monochrome?.let { mono -> m["mono"] = toPng(renderLayers(listOf(mono), size)) }
                    }
                } else {
                    m["adaptive"] = false
                    val bmp = Bitmap.createBitmap(size, size, Bitmap.Config.ARGB_8888)
                    d.setBounds(0, 0, size, size)
                    d.draw(Canvas(bmp))
                    m["full"] = toPng(bmp)
                }
                out[p] = m
            } catch (e: Exception) {
                // skip this one
            }
        }
        return out
    }

    /**
     * Adaptive icon layers are 108dp with the middle 72dp visible. Draw them
     * so the visible square fills the bitmap edge to edge; Flutter clips it
     * to whichever shape the user picked.
     */
    private fun renderLayers(layers: List<Drawable>, size: Int): Bitmap {
        val bmp = Bitmap.createBitmap(size, size, Bitmap.Config.ARGB_8888)
        val canvas = Canvas(bmp)
        val pad = size * 18 / 72
        for (layer in layers) {
            layer.setBounds(-pad, -pad, size + pad, size + pad)
            layer.draw(canvas)
        }
        return bmp
    }

    private fun resolve(intent: Intent): String? =
        packageManager.resolveActivity(intent, PackageManager.MATCH_DEFAULT_ONLY)
            ?.activityInfo?.packageName
            ?.takeIf { it != "android" }

    /** Phone, messages, browser, camera: whatever the system uses by default. */
    private fun defaultDock(): List<String> {
        val sms = try { Telephony.Sms.getDefaultSmsPackage(this) } catch (e: Exception) { null }
        return listOfNotNull(
            resolve(Intent(Intent.ACTION_DIAL)),
            sms,
            resolve(Intent(Intent.ACTION_VIEW, Uri.parse("https://example.com")).addCategory(Intent.CATEGORY_BROWSABLE)),
            resolve(Intent(MediaStore.ACTION_IMAGE_CAPTURE)),
        ).distinct()
    }

    private fun toPng(bmp: Bitmap): ByteArray {
        val out = ByteArrayOutputStream()
        bmp.compress(Bitmap.CompressFormat.PNG, 100, out)
        bmp.recycle()
        return out.toByteArray()
    }
}
