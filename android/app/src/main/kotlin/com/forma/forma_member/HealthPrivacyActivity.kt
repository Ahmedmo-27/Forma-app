package com.forma.forma_member

import android.app.Activity
import android.content.ActivityNotFoundException
import android.content.Intent
import android.net.Uri
import android.os.Bundle

/** Opened from Health Connect's permission screens: shows the privacy policy (same addresses as lib/config/env.dart). */
class HealthPrivacyActivity : Activity() {
    override fun onCreate(savedInstanceState: Bundle?) {
        super.onCreate(savedInstanceState)
        val arabic = resources.configuration.locales[0].language == "ar"
        val url = "https://www.forma-official.com" + if (arabic) "/ar/privacy" else "/privacy"
        try {
            startActivity(Intent(Intent.ACTION_VIEW, Uri.parse(url)))
        } catch (_: ActivityNotFoundException) {
            // No browser on the phone.
        }
        finish()
    }
}
