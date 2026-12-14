package com.example.accrue

import android.Manifest
import android.content.Intent
import android.content.pm.PackageManager
import android.net.Uri
import android.provider.Settings
import androidx.core.app.ActivityCompat
import androidx.core.content.ContextCompat
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel
import android.system.Os
import android.os.Bundle
import android.content.Context
import android.media.AudioDeviceInfo
import android.media.AudioManager

class MainActivity : FlutterActivity() {
    private val channelName = "accrue/mic_permission"
    private val requestCode = 4242
    private var pendingResult: MethodChannel.Result? = null

    override fun onCreate(savedInstanceState: Bundle?) {
        val libDir = applicationInfo.nativeLibraryDir
        Os.setenv(
            "ADSP_LIBRARY_PATH",
            "$libDir;/vendor/lib/rfsa/adsp;/vendor/dsp/cdsp;/system/lib/rfsa/adsp",
            true
        )
        super.onCreate(savedInstanceState)
    }

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)

        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, channelName)
            .setMethodCallHandler { call, result ->
                when (call.method) {
                    "status" -> result.success(currentStatus())
                    "request" -> requestMic(result)
                    "openSettings" -> {
                        startActivity(
                            Intent(Settings.ACTION_APPLICATION_DETAILS_SETTINGS).apply {
                                data = Uri.fromParts("package", packageName, null)
                            }
                        )
                        result.success(null)
                    }
                    "listDevices" -> {
                        val am = getSystemService(Context.AUDIO_SERVICE) as AudioManager
                        fun describe(d: AudioDeviceInfo, input: Boolean) = mapOf(
                            "id" to d.id,                       // the value Oboe's setDeviceId() expects
                            "name" to d.productName.toString(),
                            "type" to typeName(d.type),
                            "isInput" to input,
                        )
                        val inputs = am.getDevices(AudioManager.GET_DEVICES_INPUTS).map { describe(it, true) }
                        val outputs = am.getDevices(AudioManager.GET_DEVICES_OUTPUTS).map { describe(it, false) }
                        result.success(inputs + outputs)
                    }
                    else -> result.notImplemented()
                }
            }
    }
    private fun typeName(type: Int) = when (type) {
        AudioDeviceInfo.TYPE_BUILTIN_MIC -> "Built-in mic"
        AudioDeviceInfo.TYPE_BUILTIN_SPEAKER -> "Speaker"
        AudioDeviceInfo.TYPE_BUILTIN_EARPIECE -> "Earpiece"
        AudioDeviceInfo.TYPE_WIRED_HEADSET -> "Wired headset"
        AudioDeviceInfo.TYPE_WIRED_HEADPHONES -> "Wired headphones"
        AudioDeviceInfo.TYPE_USB_DEVICE, AudioDeviceInfo.TYPE_USB_HEADSET -> "USB"
        AudioDeviceInfo.TYPE_BLUETOOTH_SCO -> "Bluetooth (call)"
        AudioDeviceInfo.TYPE_BLUETOOTH_A2DP -> "Bluetooth (media)"
        else -> "Other ($type)"
    }
    private fun isGranted() =
        ContextCompat.checkSelfPermission(this, Manifest.permission.RECORD_AUDIO) ==
            PackageManager.PERMISSION_GRANTED

    private fun currentStatus(): String = if (isGranted()) "granted" else "denied"

    private fun requestMic(result: MethodChannel.Result) {
        if (isGranted()) {
            result.success("granted")
            return
        }
        if (pendingResult != null) {
            result.error("in_progress", "A permission request is already running", null)
            return
        }
        pendingResult = result
        ActivityCompat.requestPermissions(
            this, arrayOf(Manifest.permission.RECORD_AUDIO), requestCode
        )
    }

    override fun onRequestPermissionsResult(
        code: Int, permissions: Array<String>, grantResults: IntArray
    ) {
        super.onRequestPermissionsResult(code, permissions, grantResults)
        if (code != requestCode) return

        val status = when {
            grantResults.isNotEmpty() &&
                grantResults[0] == PackageManager.PERMISSION_GRANTED -> "granted"
            // Denied and the system won't show the dialog again
            !ActivityCompat.shouldShowRequestPermissionRationale(
                this, Manifest.permission.RECORD_AUDIO
            ) -> "permanentlyDenied"
            else -> "denied"
        }
        pendingResult?.success(status)
        pendingResult = null
    }
}