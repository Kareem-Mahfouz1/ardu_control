package com.example.blaze_remote_app

import android.app.Activity
import android.bluetooth.BluetoothAdapter
import android.bluetooth.BluetoothManager
import android.content.Intent
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.embedding.android.FlutterActivity
import io.flutter.plugin.common.MethodChannel

class MainActivity : FlutterActivity() {
	private val systemChannelName = "ardu_control/system"
	private val requestEnableBluetoothCode = 1002
	private var pendingEnableResult: MethodChannel.Result? = null

	override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
		super.configureFlutterEngine(flutterEngine)

		MethodChannel(flutterEngine.dartExecutor.binaryMessenger, systemChannelName)
			.setMethodCallHandler { call, result ->
				when (call.method) {
					"ensureBluetoothEnabled" -> ensureBluetoothEnabled(result)
					else -> result.notImplemented()
				}
			}
	}

	private fun ensureBluetoothEnabled(result: MethodChannel.Result) {
		val bluetoothManager = getSystemService(BluetoothManager::class.java)
		val adapter = bluetoothManager?.adapter

		if (adapter == null) {
			result.error("NO_BLUETOOTH", "Bluetooth is not supported on this device", null)
			return
		}

		if (adapter.isEnabled) {
			result.success(true)
			return
		}

		if (pendingEnableResult != null) {
			result.error("REQUEST_IN_PROGRESS", "Bluetooth enable request already in progress", null)
			return
		}

		pendingEnableResult = result
		val enableIntent = Intent(BluetoothAdapter.ACTION_REQUEST_ENABLE)
		startActivityForResult(enableIntent, requestEnableBluetoothCode)
	}

	@Deprecated("Uses activity result callback for compatibility with FlutterActivity")
	override fun onActivityResult(requestCode: Int, resultCode: Int, data: Intent?) {
		super.onActivityResult(requestCode, resultCode, data)

		if (requestCode == requestEnableBluetoothCode) {
			pendingEnableResult?.success(resultCode == Activity.RESULT_OK)
			pendingEnableResult = null
		}
	}
}
