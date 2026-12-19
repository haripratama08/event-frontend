import 'package:flutter/material.dart';
import 'package:photobox_pro/config/app_config.dart';
import 'welcome_screen.dart';

class QRResultScreen extends StatelessWidget {
  final String downloadUrl;
  final String? qrCodeDataUrl;
  final bool localNetwork;

  const QRResultScreen({
    super.key,
    required this.downloadUrl,
    this.qrCodeDataUrl,
    this.localNetwork = false,
  });

  Widget _buildCode() {
    final fallback = SelectableText(downloadUrl,
        textAlign: TextAlign.center,
        style: const TextStyle(fontSize: 20, color: Colors.black));
    try {
      final data = UriData.parse(qrCodeDataUrl ?? '');
      return Image.memory(data.contentAsBytes(),
          fit: BoxFit.contain,
          filterQuality: FilterQuality.none,
          errorBuilder: (_, __, ___) => Center(child: fallback));
    } on FormatException {
      return Center(child: fallback);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0A0C14),
      body: SafeArea(
        child: Center(
            child: Padding(
          padding: const EdgeInsets.all(26),
          child: Column(mainAxisSize: MainAxisSize.min, children: [
            const Text('Pindai QR untuk mengunduh foto',
                textAlign: TextAlign.center,
                style: TextStyle(
                    color: Colors.white,
                    fontSize: 30,
                    fontWeight: FontWeight.bold)),
            if (localNetwork)
              const Padding(
                  padding: EdgeInsets.only(top: 10),
                  child: Text(
                      'Hubungkan HP ke Wi-Fi yang sama dengan photobox.',
                      textAlign: TextAlign.center,
                      style: TextStyle(color: Colors.white70, fontSize: 18))),
            const SizedBox(height: 26),
            Flexible(
                child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 520, maxHeight: 520),
              child: AspectRatio(
                  aspectRatio: 1,
                  child: Container(
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(20)),
                    child: _buildCode(),
                  )),
            )),
            const SizedBox(height: 28),
            FilledButton(
              style: FilledButton.styleFrom(
                  backgroundColor: AppConfig.primaryColor,
                  padding:
                      const EdgeInsets.symmetric(horizontal: 36, vertical: 20)),
              onPressed: () => Navigator.of(context).pushAndRemoveUntil(
                  MaterialPageRoute(builder: (_) => const WelcomeScreen()),
                  (_) => false),
              child: const Text('SELESAI (TAMU BERIKUTNYA)',
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
            ),
          ]),
        )),
      ),
    );
  }
}
