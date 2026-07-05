package com.example.nbfc1

import android.app.Activity
import android.content.Intent
import android.net.Uri
import android.os.Bundle

class CTATrackingActivity : Activity() {
    override fun onCreate(savedInstanceState: Bundle?) {
        super.onCreate(savedInstanceState)

        val clickToken = intent.getStringExtra("click_token")
        val ctaId = intent.getStringExtra("cta_id")
        val ctaUrl = intent.getStringExtra("cta_url")

        if (!ctaUrl.isNullOrBlank()) {
            try {
                startActivity(Intent(Intent.ACTION_VIEW, Uri.parse(ctaUrl)))
            } catch (_: Exception) {
                // Keep flow silent; tracking still runs.
            }
        }

        if (!clickToken.isNullOrBlank()) {
            val event = if (ctaId.isNullOrBlank()) "opened" else "cta"
            LiveActivityMessagingService.trackNotificationEvent(this, clickToken, event, ctaId)
        }
        finish()
    }
}
