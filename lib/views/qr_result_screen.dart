import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:photobox_pro/config/app_config.dart';
import 'welcome_screen.dart';

class QRResultScreen extends StatelessWidget {
  final String downloadUrl;
  final String? qrCodeDataUrl;
  final bool localNetwork;
  final String? collageUrl;

  const QRResultScreen({
    super.key,
    required this.downloadUrl,
    this.qrCodeDataUrl,
    this.localNetwork = false,
    this.collageUrl,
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
            if (collageUrl != null) ...[
              const SizedBox(height: 18),
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
                decoration: BoxDecoration(
                  color: const Color(0xFF10B981).withOpacity(0.15),
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(
                      color: const Color(0xFF10B981).withOpacity(0.4)),
                ),
                child: const Row(mainAxisSize: MainAxisSize.min, children: [
                  Icon(Icons.print_rounded, color: Color(0xFF10B981)),
                  SizedBox(width: 8),
                  Text('Foto digital siap diunduh',
                      style: TextStyle(
                          color: Color(0xFF10B981),
                          fontWeight: FontWeight.bold)),
                ]),
              ),
              const SizedBox(height: 14),
              OutlinedButton.icon(
                onPressed: () => launchUrl(Uri.parse(collageUrl!),
                    mode: LaunchMode.externalApplication),
                icon: const Icon(Icons.download_rounded),
                label: const Text('UNDUH FOTO'),
              ),
            ],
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
