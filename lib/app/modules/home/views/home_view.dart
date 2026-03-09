import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../controllers/home_controller.dart';
import '../controllers/printer_controller.dart';

class HomeView extends GetView<HomeController> {
  const HomeView({super.key});

  @override
  Widget build(BuildContext context) {
    // We can access PrinterController here because we put it in HomeBinding
    final PrinterController printerController = Get.find<PrinterController>();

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
              controller: printerController.ipAddressController,
            ),
            const SizedBox(height: 12),
            TextField(
              decoration: const InputDecoration(
                labelText: 'Port',
                border: OutlineInputBorder(),
                hintText: 'e.g., 9100',
              ),
              keyboardType: TextInputType.number,
              controller: printerController.portController,
            ),
            const SizedBox(height: 20),
            Obx(
              () => ElevatedButton.icon(
                onPressed: printerController.isConnected.value
                    ? printerController.disconnect
                    : printerController.connect,
                icon: Icon(
                  printerController.isConnected.value
                      ? Icons.link_off
                      : Icons.link,
                ),
                label: Text(
                  printerController.isConnected.value
                      ? 'Disconnect'
                      : 'Connect',
                ),
                style: ElevatedButton.styleFrom(
                  backgroundColor: printerController.isConnected.value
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
                'Status: ${printerController.statusMessage.value}',
                style: TextStyle(
                  color: printerController.isConnected.value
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
            // Obx(
            //   () => ElevatedButton.icon(
            //     onPressed: printerController.isConnected.value
            //         ? printerController.printDemoReceipt
            //         : null,
            //     icon: const Icon(Icons.print),
            //     label: const Text('Print Demo Receipt (Arabic)'),
            //     style: ElevatedButton.styleFrom(
            //       padding: const EdgeInsets.symmetric(vertical: 16),
            //     ),
            //   ),
            // ),
          ],
        ),
      ),
    );
  }
}
