import 'package:flutter/material.dart';
import 'package:mobile_scanner/mobile_scanner.dart';
import 'package:provider/provider.dart';
import 'package:lottie/lottie.dart';
import '../providers/collection_provider.dart';

class UnlockScreen extends StatefulWidget {
  const UnlockScreen({super.key});

  @override
  State<UnlockScreen> createState() => _UnlockScreenState();
}

class _UnlockScreenState extends State<UnlockScreen>
    with AutomaticKeepAliveClientMixin {
  MobileScannerController? _controller;
  bool _isProcessing = false;

  @override
  bool get wantKeepAlive => true;

  @override
  void initState() {
    super.initState();
    _controller = MobileScannerController(
      detectionSpeed: DetectionSpeed.normal,
      facing: CameraFacing.back,
    );
  }

  @override
  void dispose() {
    _controller?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    super.build(context);
    final provider = Provider.of<CollectionProvider>(context);

    return Scaffold(
      backgroundColor: const Color(0xFF000000),
      appBar: AppBar(
        title: const Text('UNLOCK', style: TextStyle(letterSpacing: 2)),
        backgroundColor: Colors.transparent,
        elevation: 0,
      ),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            // Scanner View
            Container(
              margin: const EdgeInsets.symmetric(horizontal: 40),
              height: 300,
              decoration: BoxDecoration(
                border: Border.all(color: const Color(0xFFD50000), width: 2),
                borderRadius: BorderRadius.circular(16),
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(16),
                child: MobileScanner(
                  controller: _controller,
                  onDetect: (capture) {
                    if (_isProcessing) return;

                    final codes = capture.barcodes;
                    if (codes.isNotEmpty) {
                      _isProcessing = true;
                      final code = codes.first.rawValue;
                      _handleScan(code, provider);
                    }
                  },
                ),
              ),
            ),
            const SizedBox(height: 30),
            const Text(
              'SCAN QR CODE',
              style: TextStyle(
                color: Colors.white,
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 10),
            const Text(
              'Found in your blind box envelope',
              style: TextStyle(color: Colors.white60, fontSize: 14),
            ),
            const SizedBox(height: 40),

            // Validation Hack: Email Capture Button
            ElevatedButton(
              onPressed: () => _showEmailCapture(provider),
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFFD50000),
                padding: const EdgeInsets.symmetric(horizontal: 40, vertical: 15),
              ),
              child: const Text('TEST MODE: ENTER EMAIL',
                  style: TextStyle(color: Colors.black)),
            ),

            if (provider.isLoading)
              const Padding(
                padding: EdgeInsets.only(top: 20),
                child: CircularProgressIndicator(color: Color(0xFFD50000)),
              ),
          ],
        ),
      ),
    );
  }

  Future<void> _handleScan(String? code, CollectionProvider provider) async {
    if (code == null) return;

    // Show success animation
    // In production, send code to backend for verification
    final success = await provider.unlockCollectible(code, 'test_collectible_id');

    if (!mounted) return;

    if (success) {
      _showUnlockAnimation();
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Invalid or already used code'),
          backgroundColor: Colors.red,
        ),
      );
    }

    _isProcessing = false;
  }

  void _showUnlockAnimation() {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (_) => Dialog(
        backgroundColor: Colors.transparent,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Lottie animation (download from lottiefiles.com)
            Lottie.asset('assets/animations/unlock.json', width: 200),
            const SizedBox(height: 20),
            const Text(
              'UNLOCKED!',
              style: TextStyle(color: Colors.white, fontSize: 24, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 10),
            ElevatedButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('VIEW IN VAULT'),
            ),
          ],
        ),
      ),
    );
  }

  void _showEmailCapture(CollectionProvider provider) {
    showDialog(
      context: context,
      builder: (dialogContext) => AlertDialog(
        backgroundColor: const Color(0xFF0A0A0A),
        title: const Text('TEST UNLOCK', style: TextStyle(color: Colors.white)),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text('Validation Mode: Enter email to simulate unlock',
                style: TextStyle(color: Colors.white70)),
            const SizedBox(height: 20),
            TextField(
              decoration: const InputDecoration(
                hintText: 'Enter email for launch notify',
                hintStyle: TextStyle(color: Colors.white24),
              ),
              style: const TextStyle(color: Colors.white),
              onSubmitted: (email) async {
                await provider.captureEmail(email);
                
                if (!mounted) return;
                
                // Close dialog using dialogContext
                Navigator.pop(dialogContext);
                
                // Show snackbar using the screen's context
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('You\'re on the list!')),
                );
              },
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: const Text('CLOSE', style: TextStyle(color: Color(0xFFD50000))),
          ),
        ],
      ),
    );
  }
}
