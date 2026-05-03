import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../controllers/bluetooth_printer_controller.dart';

class BluetoothPrinterSetupView extends GetView<BluetoothPrinterController> {
  const BluetoothPrinterSetupView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Bluetooth Printer Setup'),
        centerTitle: true,
        backgroundColor: const Color(0xFF2563EB),
        foregroundColor: Colors.white,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // ── Status card ────────────────────────────────────────────────
            Obx(() {
              final connected = controller.isConnected.value;
              return Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: connected
                      ? Colors.green.shade50
                      : Colors.grey.shade100,
                  border: Border.all(
                    color: connected ? Colors.green : Colors.grey.shade300,
                  ),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Row(
                  children: [
                    Icon(
                      connected
                          ? Icons.bluetooth_connected
                          : Icons.bluetooth_disabled,
                      color: connected ? Colors.green : Colors.grey,
                      size: 32,
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        controller.statusMessage.value,
                        style: TextStyle(
                          color: connected
                              ? Colors.green.shade800
                              : Colors.grey.shade700,
                          fontWeight: FontWeight.w600,
                          fontSize: 14,
                        ),
                      ),
                    ),
                  ],
                ),
              );
            }),

            const SizedBox(height: 32),

            // ── Step 1 ─────────────────────────────────────────────────────
            _StepHeader(number: '1', title: 'Load paired Bluetooth devices'),
            const SizedBox(height: 12),
            Obx(() => ElevatedButton.icon(
                  onPressed:
                      controller.isLoading.value ? null : controller.loadDevices,
                  icon: controller.isLoading.value
                      ? const SizedBox(
                          width: 18,
                          height: 18,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: Colors.white,
                          ),
                        )
                      : const Icon(Icons.bluetooth_searching),
                  label: Text(
                    controller.isLoading.value
                        ? 'Loading...'
                        : 'Load Paired Devices',
                  ),
                  style: ElevatedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    backgroundColor: Colors.teal,
                    foregroundColor: Colors.white,
                  ),
                )),

            const SizedBox(height: 28),

            // ── Step 2 ─────────────────────────────────────────────────────
            _StepHeader(number: '2', title: 'Select the printer'),
            const SizedBox(height: 12),
            Obx(() {
              final devices = controller.pairedDevices;
              if (devices.isEmpty) {
                return Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    border: Border.all(color: Colors.grey.shade300),
                    borderRadius: BorderRadius.circular(8),
                    color: Colors.grey.shade50,
                  ),
                  child: const Text(
                    'No devices loaded yet — complete Step 1 first.',
                    style: TextStyle(color: Colors.grey),
                  ),
                );
              }
              return Container(
                padding: const EdgeInsets.symmetric(horizontal: 14),
                decoration: BoxDecoration(
                  border: Border.all(color: Colors.grey.shade400),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: DropdownButtonHideUnderline(
                  child: DropdownButton<Map<String, String>>(
                    isExpanded: true,
                    hint: const Text('Select printer device'),
                    value: controller.selectedDevice.value,
                    items: devices.map((d) {
                      return DropdownMenuItem(
                        value: d,
                        child: Row(
                          children: [
                            const Icon(Icons.print, size: 18, color: Colors.grey),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Text(
                                    d['name'] ?? 'Unknown',
                                    style: const TextStyle(
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                  Text(
                                    d['address'] ?? '',
                                    style: const TextStyle(
                                      fontSize: 11,
                                      color: Colors.grey,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      );
                    }).toList(),
                    onChanged: (d) => controller.selectedDevice.value = d,
                  ),
                ),
              );
            }),

            const SizedBox(height: 28),

            // ── Step 3 ─────────────────────────────────────────────────────
            _StepHeader(number: '3', title: 'Connect'),
            const SizedBox(height: 12),
            Obx(() {
              final connected = controller.isConnected.value;
              final loading = controller.isLoading.value;
              return ElevatedButton.icon(
                onPressed: loading
                    ? null
                    : (connected
                        ? controller.disconnect
                        : controller.connect),
                icon: loading
                    ? const SizedBox(
                        width: 18,
                        height: 18,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: Colors.white,
                        ),
                      )
                    : Icon(
                        connected
                            ? Icons.bluetooth_disabled
                            : Icons.bluetooth_connected,
                      ),
                label: Text(
                  loading
                      ? 'Connecting...'
                      : (connected ? 'Disconnect' : 'Connect Printer'),
                ),
                style: ElevatedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  backgroundColor:
                      connected ? Colors.red.shade600 : const Color(0xFF2563EB),
                  foregroundColor: Colors.white,
                ),
              );
            }),

            const SizedBox(height: 40),

            // ── Done hint ──────────────────────────────────────────────────
            Obx(() {
              if (!controller.isConnected.value) return const SizedBox.shrink();
              return Column(
                children: [
                  const Divider(),
                  const SizedBox(height: 16),
                  const Icon(
                    Icons.check_circle,
                    color: Colors.green,
                    size: 48,
                  ),
                  const SizedBox(height: 8),
                  const Text(
                    'Printer is ready!',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: Colors.green,
                    ),
                  ),
                  const SizedBox(height: 6),
                  const Text(
                    'Used as the default Bluetooth printer for jobs without a share_name.',
                    textAlign: TextAlign.center,
                    style: TextStyle(color: Colors.grey),
                  ),
                  const SizedBox(height: 20),
                  ElevatedButton.icon(
                    onPressed: Get.back,
                    icon: const Icon(Icons.arrow_back),
                    label: const Text('Back to POS'),
                    style: ElevatedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(
                        vertical: 14,
                        horizontal: 32,
                      ),
                      backgroundColor: Colors.green,
                      foregroundColor: Colors.white,
                    ),
                  ),
                ],
              );
            }),
          ],
        ),
      ),
    );
  }
}

class _StepHeader extends StatelessWidget {
  final String number;
  final String title;
  const _StepHeader({required this.number, required this.title});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        CircleAvatar(
          radius: 14,
          backgroundColor: const Color(0xFF2563EB),
          child: Text(
            number,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 13,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
        const SizedBox(width: 10),
        Text(
          title,
          style: const TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w600,
          ),
        ),
      ],
    );
  }
}
