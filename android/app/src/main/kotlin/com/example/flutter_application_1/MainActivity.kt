package com.example.flutter_application_1

import android.os.Build
import android.os.Bundle
import android.view.Display
import io.flutter.embedding.android.FlutterActivity

class MainActivity : FlutterActivity() {
    override fun onCreate(savedInstanceState: Bundle?) {
        super.onCreate(savedInstanceState)
        preferHighestRefreshRate()
    }

    private fun preferHighestRefreshRate() {
        if (Build.VERSION.SDK_INT < Build.VERSION_CODES.M) return

        val bestMode = windowManager.defaultDisplay.supportedModes.maxWithOrNull(
            compareBy<Display.Mode> { it.refreshRate }
                .thenBy { it.physicalWidth * it.physicalHeight },
        ) ?: return

        window.attributes = window.attributes.apply {
            preferredDisplayModeId = bestMode.modeId
        }
    }
}
