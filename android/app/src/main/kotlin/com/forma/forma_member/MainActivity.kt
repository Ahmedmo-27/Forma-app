package com.forma.forma_member

import android.content.Intent
import android.os.Build
import android.os.Bundle
import io.flutter.embedding.android.FlutterFragmentActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

// A fragment activity: the health plugin cannot ask for Health Connect access from a plain FlutterActivity.
class MainActivity : FlutterFragmentActivity() {
    override fun onCreate(savedInstanceState: Bundle?) {
        super.onCreate(savedInstanceState)
        // The app's first screen shows the same logo in the same place, so skip Android's fade between them.
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.S) {
            splashScreen.setOnExitAnimationListener { it.remove() }
        }
    }

    override fun onNewIntent(intent: Intent) {
        super.onNewIntent(intent)
        setIntent(intent)
    }

    /** The section of the widget that opened the app, once. Reopening from Recents brings the old intent back. */
    private fun takeOpened(): String? {
        val section = intent?.getStringExtra(SECTION) ?: return null
        intent.removeExtra(SECTION)
        return section.takeIf { intent.flags and Intent.FLAG_ACTIVITY_LAUNCHED_FROM_HISTORY == 0 }
    }

    companion object {
        const val SECTION = "section"
    }

    /** lib/core/phone_widget.dart hands over what the home-screen widget shows. */
    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, "forma/phone_widget").setMethodCallHandler { call, result ->
            when (call.method) {
                "save" -> FormaWidget.save(applicationContext, call.arguments<Map<String, String>>().orEmpty())
                "clear" -> FormaWidget.clear(applicationContext)
                "opened" -> return@setMethodCallHandler result.success(takeOpened())
                else -> return@setMethodCallHandler result.notImplemented()
            }
            result.success(null)
        }
    }
}
