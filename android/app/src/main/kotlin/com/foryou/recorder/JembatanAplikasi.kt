package com.foryou.recorder

import android.content.Context
import io.flutter.plugin.common.BinaryMessenger
import io.flutter.plugin.common.MethodChannel

/** Saluran `foryou/aplikasi`: keterangan aplikasi untuk layar Tentang. */
class JembatanAplikasi(private val konteks: Context, messenger: BinaryMessenger) {
    init {
        MethodChannel(messenger, "foryou/aplikasi").setMethodCallHandler { panggilan, hasil ->
            when (panggilan.method) {
                "versi" -> hasil.success(versiAplikasi())
                else -> hasil.notImplemented()
            }
        }
    }

    private fun versiAplikasi(): String? = try {
        konteks.packageManager.getPackageInfo(konteks.packageName, 0).versionName
    } catch (e: Exception) {
        null
    }
}
