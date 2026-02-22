import 'package:flutter/material.dart';
import 'package:mobile_scanner/mobile_scanner.dart';
import 'dart:convert';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return const MaterialApp(
      debugShowCheckedModeBanner: false,
      home: QRScannerPage(),
    );
  }
}

class QRScannerPage extends StatefulWidget {
  const QRScannerPage({super.key});

  @override
  State<QRScannerPage> createState() => _QRScannerPageState();
}

class _QRScannerPageState extends State<QRScannerPage> {
  String scannedData = "Scan a QR Code";
  bool isScanning = true;

  final MobileScannerController controller = MobileScannerController(
    detectionSpeed: DetectionSpeed.noDuplicates,
  );

  void processQR(String code) {
    setState(() {
      isScanning = false;
    });

    try {
      final data = jsonDecode(code);
      scannedData =
          "Name: ${data['name']}\nBranch: ${data['branch']}\nYear: ${data['year']}";
    } catch (e) {
      scannedData = code;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("QR Info Scanner")),
      body: Column(
        children: [
          if (isScanning)
            Expanded(
              flex: 4,
              child: MobileScanner(
                controller: controller,
                onDetect: (BarcodeCapture capture) {
                  final List<Barcode> barcodes = capture.barcodes;

                  if (barcodes.isNotEmpty) {
                    final String? code = barcodes.first.rawValue;

                    if (code != null) {
                      processQR(code);
                    }
                  }
                },
              ),
            ),
          Expanded(
            flex: 2,
            child: Center(
              child: Text(
                scannedData,
                style: const TextStyle(fontSize: 18),
                textAlign: TextAlign.center,
              ),
            ),
          ),
          if (!isScanning)
            ElevatedButton(
              onPressed: () {
                setState(() {
                  scannedData = "Scan a QR Code";
                  isScanning = true;
                });
                controller.start();
              },
              child: const Text("Scan Again"),
            )
        ],
      ),
    );
  }

  @override
  void dispose() {
    controller.dispose();
    super.dispose();
  }
}