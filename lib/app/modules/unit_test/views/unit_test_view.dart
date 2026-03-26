import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

import 'package:get/get.dart';

import '../controllers/unit_test_controller.dart';

class UnitTestView extends GetView<UnitTestController> {
  const UnitTestView({super.key});
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('POS Printer Demo'), centerTitle: true),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Text(
              'Printer Settings',
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 16),
            TextField(
              decoration: const InputDecoration(
                labelText: 'Printer IP Address',
                border: OutlineInputBorder(),
                hintText: 'e.g., 192.168.1.100',
              ),
              controller: controller.ipAddressController,
            ),
            const SizedBox(height: 12),
            TextField(
              decoration: const InputDecoration(
                labelText: 'Port',
                border: OutlineInputBorder(),
                hintText: 'e.g., 9100',
              ),
              keyboardType: TextInputType.number,
              controller: controller.portController,
            ),
            const SizedBox(height: 20),
            Obx(
              () => ElevatedButton.icon(
                onPressed: controller.isConnected.value
                    ? controller.disconnect
                    : controller.connect,
                icon: Icon(
                  controller.isConnected.value ? Icons.link_off : Icons.link,
                ),
                label: Text(
                  controller.isConnected.value ? 'Disconnect' : 'Connect',
                ),
                style: ElevatedButton.styleFrom(
                  backgroundColor: controller.isConnected.value
                      ? Colors.red
                      : Colors.green,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 16),
                ),
              ),
            ),
            const SizedBox(height: 12),
            Obx(
              () => Text(
                'Status: ${controller.statusMessage.value}',
                style: TextStyle(
                  color: controller.isConnected.value
                      ? Colors.green
                      : Colors.grey,
                  fontWeight: FontWeight.bold,
                ),
                textAlign: TextAlign.center,
              ),
            ),
            const SizedBox(height: 40),
            const Divider(),
            const SizedBox(height: 20),
            const Text(
              'Actions',
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 16),
            TextField(
              decoration: const InputDecoration(
                labelText: 'Demo Bytes (Base64)',
                border: OutlineInputBorder(),
                hintText: 'Paste base64 ESC/POS print string here',
              ),
              controller: controller.demoBytesController,
              maxLines: 4,
            ),
            const SizedBox(height: 12),
            Obx(() {
              final isConnected = controller.isConnected.value;
              return ElevatedButton.icon(
                onPressed: (kDebugMode || isConnected)
                    ? controller.printDemoBytes
                    : null,
                icon: const Icon(Icons.data_object),
                label: const Text('Print Demo Bytes (Base64)'),
                style: ElevatedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  backgroundColor: Colors.purple,
                  foregroundColor: Colors.white,
                ),
              );
            }),
            const SizedBox(height: 12),
            Obx(() {
              final isConnected = controller.isConnected.value;
              return ElevatedButton.icon(
                onPressed: (kDebugMode || isConnected)
                    ? controller.printArabicTest
                    : null,
                icon: const Icon(Icons.translate),
                label: const Text('Test Arabic Print (CP864)'),
                style: ElevatedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  backgroundColor: Colors.orange,
                  foregroundColor: Colors.white,
                ),
              );
            }),
            const SizedBox(height: 12),
            Obx(() {
              final isConnected = controller.isConnected.value;
              return ElevatedButton.icon(
                onPressed: (kDebugMode || isConnected)
                    ? controller.printMixedReceipt
                    : null,
                icon: const Icon(Icons.receipt_long),
                label: const Text('Mixed Receipt (Arabic+English)'),
                style: ElevatedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  backgroundColor: Colors.blue.shade700,
                  foregroundColor: Colors.white,
                ),
              );
            }),
          ],
        ),
      ),
    );
  }
}
