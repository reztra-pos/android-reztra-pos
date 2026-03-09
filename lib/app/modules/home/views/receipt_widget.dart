import 'package:flutter/material.dart';

class ReceiptWidget extends StatelessWidget {
  const ReceiptWidget({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 380, // Approx 58mm/80mm print width
      padding: const EdgeInsets.all(16.0),
      color: Colors.white,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          const Text(
            'DEMO STORE',
            style: TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.bold,
              color: Colors.black,
            ),
          ),
          const SizedBox(height: 8),
          const Text(
            '123 Main Street, City',
            style: TextStyle(fontSize: 16, color: Colors.black),
          ),
          const SizedBox(height: 16),
          const Divider(color: Colors.black),
          const SizedBox(height: 8),
          // Arabic Text
          const Text(
            'مرحبا بكم', // "Welcome" in Arabic
            style: TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.bold,
              color: Colors.black,
            ),
            textAlign: TextAlign.center,
            textDirection: TextDirection.rtl,
          ),
          const Text(
            'فاتورة ضريبية مبسطة', // "Simplified Tax Invoice" in Arabic
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: Colors.black,
            ),
            textAlign: TextAlign.center,
            textDirection: TextDirection.rtl,
          ),
          const SizedBox(height: 16),
          const Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Item 1',
                style: TextStyle(fontSize: 16, color: Colors.black),
              ),
              Text(
                '\$10.00',
                style: TextStyle(fontSize: 16, color: Colors.black),
              ),
            ],
          ),
          const SizedBox(height: 4),
          const Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'عصير برتقال',
                style: TextStyle(fontSize: 16, color: Colors.black),
                textDirection: TextDirection.rtl,
              ), // Orange Juice
              Text(
                '\$5.00',
                style: TextStyle(fontSize: 16, color: Colors.black),
              ),
            ],
          ),
          const SizedBox(height: 8),
          const Divider(color: Colors.black),
          const Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'TOTAL',
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  color: Colors.black,
                ),
              ),
              Text(
                '\$15.00',
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  color: Colors.black,
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),
          const Text(
            'Thank you for your visit!',
            style: TextStyle(fontSize: 16, color: Colors.black),
          ),
          const Text(
            'شكرا لك',
            style: TextStyle(fontSize: 16, color: Colors.black),
            textDirection: TextDirection.rtl,
          ),
          const SizedBox(height: 20),
        ],
      ),
    );
  }
}
