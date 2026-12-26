import 'package:flutter/material.dart';
import 'package:mobile_scanner/mobile_scanner.dart';
import 'risk_checker.dart';

void main() => runApp(const MyApp());

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'QR Safety Checker',
      theme: ThemeData(colorSchemeSeed: Colors.teal, useMaterial3: true),
      home: const ScanScreen(),
    );
  }
}

class ScanScreen extends StatefulWidget {
  const ScanScreen({super.key});

  @override
  State<ScanScreen> createState() => _ScanScreenState();
}

class _ScanScreenState extends State<ScanScreen> {
  final _controller = TextEditingController();
  bool cameraOn = false;
  String? scannedText;
  RiskResult? result;

  void _check(String text) {
    setState(() {
      scannedText = text;
      result = checkText(text.trim());
      cameraOn = false; // scan aanadhum camera off
    });
  }

  Color _color(RiskLevel l) => switch (l) {
        RiskLevel.low => Colors.green,
        RiskLevel.medium => Colors.orange,
        RiskLevel.high => Colors.red,
      };

  String _label(RiskLevel l) => switch (l) {
        RiskLevel.low => 'LOW RISK',
        RiskLevel.medium => 'MEDIUM RISK',
        RiskLevel.high => 'HIGH RISK',
      };

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('QR Safety Checker')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Test box (camera thevai illa)
            TextField(
              controller: _controller,
              decoration: const InputDecoration(
                labelText: 'Paste or type a link to test',
                border: OutlineInputBorder(),
              ),
              onSubmitted: _check,
            ),
            const SizedBox(height: 8),
            FilledButton(
              onPressed: () => _check(_controller.text),
              child: const Text('Check'),
            ),
            const SizedBox(height: 8),
            OutlinedButton.icon(
              onPressed: () => setState(() => cameraOn = !cameraOn),
              icon: const Icon(Icons.qr_code_scanner),
              label: Text(cameraOn ? 'Stop camera' : 'Scan with camera'),
            ),
            if (cameraOn)
              SizedBox(
                height: 300,
                child: MobileScanner(
                  onDetect: (capture) {
                    final code = capture.barcodes.first.rawValue;
                    if (code != null) _check(code);
                  },
                ),
              ),
            const SizedBox(height: 16),
            if (result != null)
              Card(
                color: _color(result!.level).withValues(alpha: 0.15),
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        _label(result!.level),
                        style: TextStyle(
                          fontSize: 22,
                          fontWeight: FontWeight.bold,
                          color: _color(result!.level),
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(scannedText ?? '',
                          style: const TextStyle(fontWeight: FontWeight.w500)),
                      const SizedBox(height: 8),
                      for (final r in result!.reasons) Text('• $r'),
                    ],
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}