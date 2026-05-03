package com.signsolsa.reztra

import android.bluetooth.BluetoothAdapter
import android.bluetooth.BluetoothDevice
import android.bluetooth.BluetoothSocket
import android.content.ComponentName
import android.content.Context
import android.content.Intent
import android.content.ServiceConnection
import android.os.IBinder
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel
import woyou.aidlservice.jiuiv5.IWoyouService
import java.io.OutputStream
import java.util.UUID

class MainActivity : FlutterActivity() {

    private val CHANNEL = "com.signsolsa.reztra/sunmi_printer"

    // Standard SPP UUID for serial Bluetooth devices (ESC/POS printers)
    private val SPP_UUID: UUID = UUID.fromString("00001101-0000-1000-8000-00805F9B34FB")

    // ── AIDL path (T2 variants that expose the woyou service) ─────────────────
    private var sunmiService: IWoyouService? = null

    private val aidlServiceConnection = object : ServiceConnection {
        override fun onServiceConnected(name: ComponentName, service: IBinder) {
            sunmiService = IWoyouService.Stub.asInterface(service)
        }
        override fun onServiceDisconnected(name: ComponentName) {
            sunmiService = null
        }
    }

    // ── Bluetooth SPP path (T2 inner printer as paired BT device) ─────────────
    private var btSocket: BluetoothSocket? = null
    private var btOut: OutputStream? = null

    // ─────────────────────────────────────────────────────────────────────────

    override fun onStart() {
        super.onStart()
        bindSunmiAidlService()
    }

    override fun onStop() {
        super.onStop()
        if (sunmiService != null) {
            try { unbindService(aidlServiceConnection) } catch (_: Exception) {}
            sunmiService = null
        }
    }

    private fun bindSunmiAidlService() {
        val intent = Intent().apply {
            `package` = "woyou.aidlservice.jiuiv5"
            action = "woyou.aidlservice.jiuiv5.InnerService"
        }
        try {
            bindService(intent, aidlServiceConnection, Context.BIND_AUTO_CREATE)
        } catch (_: Exception) {
            // AIDL service not present — Bluetooth path will be used instead
        }
    }

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)

        MethodChannel(
            flutterEngine.dartExecutor.binaryMessenger,
            CHANNEL,
        ).setMethodCallHandler { call, result ->
            when (call.method) {

                // ── is any printer available? ─────────────────────────────────
                "isAvailable" -> {
                    result.success(sunmiService != null || btSocket?.isConnected == true)
                }

                // ── is the Bluetooth adapter enabled? ─────────────────────────
                "isBluetoothEnabled" -> {
                    val adapter = BluetoothAdapter.getDefaultAdapter()
                    result.success(adapter != null && adapter.isEnabled)
                }

                // ── list paired Bluetooth devices ─────────────────────────────
                "getPairedDevices" -> {
                    try {
                        val adapter = BluetoothAdapter.getDefaultAdapter()
                        if (adapter == null || !adapter.isEnabled) {
                            result.success(emptyList<Map<String, String>>())
                            return@setMethodCallHandler
                        }
                        @Suppress("MissingPermission")
                        val devices = adapter.bondedDevices.map { dev ->
                            mapOf("name" to (dev.name ?: "Unknown"), "address" to dev.address)
                        }
                        result.success(devices)
                    } catch (e: Exception) {
                        result.error("BT_ERROR", e.message, null)
                    }
                }

                // ── connect to a paired device by MAC address ─────────────────
                // This blocks — run on a background thread
                "connectBluetooth" -> {
                    val address = call.argument<String>("address")
                    if (address == null) {
                        result.error("INVALID_ARG", "address is required", null)
                        return@setMethodCallHandler
                    }
                    Thread {
                        try {
                            // Close any existing socket
                            try { btOut?.close(); btSocket?.close() } catch (_: Exception) {}
                            btSocket = null; btOut = null

                            val adapter = BluetoothAdapter.getDefaultAdapter()
                            // Note: do NOT call adapter.cancelDiscovery() here —
                            // on Android 12+ that requires BLUETOOTH_SCAN, and
                            // we never start discovery so it's unnecessary.

                            @Suppress("MissingPermission")
                            val device: BluetoothDevice = adapter.getRemoteDevice(address)

                            @Suppress("MissingPermission")
                            val socket = device.createRfcommSocketToServiceRecord(SPP_UUID)
                            socket.connect()
                            btSocket = socket
                            btOut = socket.outputStream

                            runOnUiThread { result.success(null) }
                        } catch (e: Exception) {
                            runOnUiThread {
                                result.error("BT_CONNECT_ERROR", e.message, null)
                            }
                        }
                    }.start()
                }

                // ── disconnect Bluetooth ──────────────────────────────────────
                "disconnectBluetooth" -> {
                    try {
                        btOut?.close(); btSocket?.close()
                        btOut = null; btSocket = null
                        result.success(null)
                    } catch (e: Exception) {
                        result.error("BT_ERROR", e.message, null)
                    }
                }

                // ── send raw ESC/POS bytes ────────────────────────────────────
                // Priority: AIDL → Bluetooth SPP
                "printRawBytes" -> {
                    val bytes = call.argument<ByteArray>("bytes")
                    if (bytes == null) {
                        result.error("INVALID_ARG", "bytes is required", null)
                        return@setMethodCallHandler
                    }

                    val aidl = sunmiService
                    val out = btOut

                    when {
                        aidl != null -> {
                            // AIDL path
                            try {
                                aidl.printerInit(null)
                                aidl.sendRAWData(bytes, null)
                                result.success(null)
                            } catch (e: Exception) {
                                result.error("PRINT_ERROR", e.message, null)
                            }
                        }
                        out != null -> {
                            // Bluetooth SPP path — write blocks so use background thread
                            Thread {
                                try {
                                    out.write(bytes)
                                    out.flush()
                                    runOnUiThread { result.success(null) }
                                } catch (e: Exception) {
                                    runOnUiThread {
                                        result.error("PRINT_ERROR", e.message, null)
                                    }
                                }
                            }.start()
                        }
                        else -> {
                            result.error(
                                "NOT_CONNECTED",
                                "No printer connected — use connectBluetooth first",
                                null,
                            )
                        }
                    }
                }

                else -> result.notImplemented()
            }
        }
    }
}
