import 'dart:async';
import 'package:provider/provider.dart';
import '../services/socket_services.dart';
import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:photobox_pro/config/app_config.dart';
import 'welcome_screen.dart';

class QRResultScreen extends StatelessWidget {
  final String downloadUrl;
  final String? qrCodeDataUrl;
  final bool localNetwork;
  final String? collageUrl;
  final String? printToken;

  const QRResultScreen({
    super.key,
    required this.downloadUrl,
    this.qrCodeDataUrl,
    this.localNetwork = false,
    this.collageUrl,
    this.printToken,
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
            const SizedBox(height: 22),
            Expanded(
                child:
                    Row(mainAxisAlignment: MainAxisAlignment.center, children: [
              if (collageUrl != null) ...[
                Flexible(
                    child: _PrintPanel(url: collageUrl!, token: printToken)),
                const SizedBox(width: 32),
              ],
              Flexible(
                  child: ConstrainedBox(
                constraints:
                    const BoxConstraints(maxWidth: 500, maxHeight: 500),
                child: AspectRatio(
                    aspectRatio: 1,
                    child: Container(
                      padding: const EdgeInsets.all(18),
                      decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(20)),
                      child: _buildCode(),
                    )),
              )),
            ])),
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

class _PrintPanel extends StatefulWidget {
  const _PrintPanel({required this.url, required this.token});
  final String url;
  final String? token;

  @override
  State<_PrintPanel> createState() => _PrintPanelState();
}

class _PrintPanelState extends State<_PrintPanel> {
  late final SocketService socket;
  int copies = 1;
  int requestId = 0;
  bool busy = false;
  String status = '';

  @override
  void initState() {
    super.initState();
    socket = context.read<SocketService>();
  }

  @override
  void dispose() {
    if (widget.token != null) socket.emit('close-result', widget.token);
    super.dispose();
  }

  Future<void> _print() async {
    if (busy) return;
    if (!socket.connected || widget.token == null) {
      setState(() => status = 'Periksa koneksi dan versi API.');
      return;
    }
    setState(() {
      busy = true;
      status = 'Mengirim ke printer…';
    });
    final response = Completer<dynamic>();
    String message;
    try {
      socket.socket.emitWithAck('print-result', {
        'token': widget.token,
        'copies': copies,
        'requestId': ++requestId,
      }, ack: (data) {
        if (!response.isCompleted) response.complete(data);
      });
      final result = await response.future.timeout(const Duration(seconds: 45));
      if (result is Map && result['ok'] == true) {
        message = result['simulated'] == true
            ? 'Simulasi cetak berhasil'
            : 'Permintaan cetak $copies lembar terkirim.';
      } else {
        message = 'Cetak gagal. Periksa printer dan antrean cetak.';
      }
    } catch (_) {
      message = 'Status belum diketahui. Periksa antrean cetak.';
    }
    if (!mounted) return;
    setState(() {
      busy = false;
      status = message;
    });
  }

  @override
  Widget build(BuildContext context) {
    final local =
        Uri.parse(AppConfig.socketBaseUrl).resolve(Uri.parse(widget.url).path);
    return ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 460),
      child: Column(children: [
        Expanded(
            child: Image.network(local.toString(),
                fit: BoxFit.contain,
                cacheWidth: 700,
                errorBuilder: (_, __, ___) =>
                    const Center(child: Text('Pratinjau tidak tersedia')))),
        const SizedBox(height: 12),
        Row(mainAxisAlignment: MainAxisAlignment.center, children: [
          IconButton.filledTonal(
              onPressed:
                  busy || copies <= 1 ? null : () => setState(() => copies--),
              icon: const Icon(Icons.remove)),
          SizedBox(
              width: 116,
              child: Text('$copies lembar',
                  textAlign: TextAlign.center,
                  style: const TextStyle(fontSize: 18))),
          IconButton.filledTonal(
              onPressed:
                  busy || copies >= 10 ? null : () => setState(() => copies++),
              icon: const Icon(Icons.add)),
        ]),
        const SizedBox(height: 10),
        Wrap(
            alignment: WrapAlignment.center,
            spacing: 12,
            runSpacing: 8,
            children: [
              FilledButton.icon(
                  onPressed: busy ? null : _print,
                  icon: const Icon(Icons.print_rounded),
                  label: const Text('CETAK FOTO')),
              OutlinedButton.icon(
                  onPressed: () => launchUrl(Uri.parse(widget.url),
                      mode: LaunchMode.externalApplication),
                  icon: const Icon(Icons.download_rounded),
                  label: const Text('UNDUH FOTO')),
            ]),
        const SizedBox(height: 8),
        Text(status, textAlign: TextAlign.center),
      ]),
    );
  }
}
