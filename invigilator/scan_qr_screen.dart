// ignore_for_file: deprecated_member_use

import 'package:flutter/material.dart';
import 'package:mobile_scanner/mobile_scanner.dart';

class ScanQRScreen extends StatefulWidget {
  const ScanQRScreen({super.key});

  @override
  State<ScanQRScreen> createState() => _ScanQRScreenState();
}

class _ScanQRScreenState extends State<ScanQRScreen>
    with SingleTickerProviderStateMixin {

  final MobileScannerController cameraController = MobileScannerController();

  String scannedData = "No QR scanned yet";

  late AnimationController _animationController;
  late Animation<double> _animation;

  @override
  void initState() {
    super.initState();

    _animationController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 2),
    )..repeat(reverse: true);

    _animation = Tween<double>(begin: 0, end: 250).animate(_animationController);
  }

  @override
  void dispose() {
    _animationController.dispose();
    cameraController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {

    return Scaffold(
      appBar: AppBar(
        title: const Text("Scan Student QR"),
      ),

      body: Column(
        children: [

          Expanded(
            flex: 4,
            child: Stack(
              children: [

                MobileScanner(
                  controller: cameraController,

                  onDetect: (capture) {
                    final Barcode barcode = capture.barcodes.first;

                    setState(() {
                      scannedData = barcode.rawValue ?? "Unknown QR";
                    });
                  },
                ),

                // Scan Box
                Center(
                  child: Container(
                    width: 250,
                    height: 250,
                    decoration: BoxDecoration(
                      border: Border.all(
                        color: Colors.greenAccent,
                        width: 3,
                      ),
                      borderRadius: BorderRadius.circular(16),
                    ),
                  ),
                ),

                // Animated laser scanning line
                Center(
                  child: SizedBox(
                    width: 250,
                    height: 250,
                    child: AnimatedBuilder(
                      animation: _animationController,
                      builder: (context, child) {
                        return Stack(
                          children: [
                            Positioned(
                              top: _animation.value,
                              left: 0,
                              right: 0,
                              child: Container(
                                height: 3,
                                color: Colors.greenAccent,
                              ),
                            ),
                          ],
                        );
                      },
                    ),
                  ),
                ),

                // QR icon in center
                const Center(
                  child: Icon(
                    Icons.qr_code_scanner,
                    size: 60,
                    color: Colors.white70,
                  ),
                ),

                // Instruction text
                Positioned(
                  bottom: 40,
                  left: 0,
                  right: 0,
                  child: Center(
                    child: Text(
                      "Align the student QR inside the box",
                      style: TextStyle(
                        color: Colors.white.withOpacity(0.9),
                        fontSize: 16,
                      ),
                    ),
                  ),
                ),

              ],
            ),
          ),

          // Result section
          Expanded(
            flex: 1,
            child: Container(
              width: double.infinity,
              color: Colors.black87,
              padding: const EdgeInsets.all(20),

              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [

                  const Text(
                    "Scanned Result",
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 18,
                    ),
                  ),

                  const SizedBox(height: 10),

                  Text(
                    scannedData,
                    style: const TextStyle(
                      color: Colors.greenAccent,
                      fontSize: 16,
                    ),
                  ),

                ],
              ),
            ),
          )

        ],
      ),
    );
  }
}