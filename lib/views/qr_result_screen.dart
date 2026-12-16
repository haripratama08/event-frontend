import 'dart:async';
import 'dart:convert';
import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:photobox_pro/config/app_config.dart';
import 'welcome_screen.dart';

class QRResultScreen extends StatefulWidget {
  final String sessionId;
  final String downloadUrl;
  final String? qrCodeDataUrl;
  final String? collageUrl;
  final int printCopies;

  const QRResultScreen({
    Key? key,
    required this.sessionId,
    required this.downloadUrl,
    this.qrCodeDataUrl,
    this.collageUrl,
    required this.printCopies,
  }) : super(key: key);

  @override
  State<QRResultScreen> createState() => _QRResultScreenState();
}

class _QRResultScreenState extends State<QRResultScreen> {
  static const int autoResetSeconds = 45;
  int _secondsRemaining = autoResetSeconds;
  Timer? _countdownTimer;
  Uint8List? _qrBytes;

  @override
  void initState() {
    super.initState();
    _decodeQrData();
    _startCountdown();
  }

  void _decodeQrData() {
    if (widget.qrCodeDataUrl != null &&
        widget.qrCodeDataUrl!.contains('base64,')) {
      try {
        final base64String = widget.qrCodeDataUrl!.split('base64,').last;
        _qrBytes = base64Decode(base64String);
      } catch (e) {
        debugPrint('Error decoding QR base64: $e');
      }
    }
  }

  void _startCountdown() {
    _countdownTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (_secondsRemaining <= 1) {
        timer.cancel();
        _returnToWelcome();
      } else {
        setState(() {
          _secondsRemaining--;
        });
      }
    });
  }

  void _returnToWelcome() {
    _countdownTimer?.cancel();
    if (!mounted) return;
    Navigator.of(context).pushAndRemoveUntil(
      MaterialPageRoute(builder: (context) => const WelcomeScreen()),
      (route) => false,
    );
  }

  @override
  void dispose() {
    _countdownTimer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final primaryColor = AppConfig.primaryColor;

    return Scaffold(
      backgroundColor: const Color(0xFF0A0C14),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 24),
          child: Column(
            children: [
              // Header
              _buildHeader(primaryColor),
              const SizedBox(height: 24),

              // Main Content: 2 Columns on Landscape / Tablet, or Flexible Column
              Expanded(
                child: LayoutBuilder(
                  builder: (context, constraints) {
                    final isLandscape = constraints.maxWidth > 700;
                    if (isLandscape) {
                      return Row(
                        crossAxisAlignment: CrossAxisAlignment.center,
                        children: [
                          // Sisi Kiri: Preview Foto & Status Cetak
                          Expanded(
                            flex: 5,
                            child: _buildPhotoPreviewSection(primaryColor),
                          ),
                          const SizedBox(width: 32),
                          // Sisi Kanan: QR Code portal foto event
                          Expanded(
                            flex: 5,
                            child: _buildQrSection(primaryColor),
                          ),
                        ],
                      );
                    } else {
                      return SingleChildScrollView(
                        child: Column(
                          children: [
                            _buildQrSection(primaryColor),
                            const SizedBox(height: 24),
                            _buildPhotoPreviewSection(primaryColor),
                          ],
                        ),
                      );
                    }
                  },
                ),
              ),

              const SizedBox(height: 16),
              // Footer & Tombol Selesai
              _buildFooterBar(primaryColor),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildHeader(Color primary) {
    return Column(
      children: [
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
          decoration: BoxDecoration(
            color: primary.withOpacity(0.15),
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: primary.withOpacity(0.4)),
          ),
          child: Text(
            "PHOTOBOX EVENT • SESI SELESAI",
            style: TextStyle(
              color: primary,
              fontWeight: FontWeight.bold,
              fontSize: 13,
              letterSpacing: 1.5,
            ),
          ),
        ),
        const SizedBox(height: 10),
        const Text(
          "Scan QR Code untuk Melihat Foto",
          style: TextStyle(
            color: Colors.white,
            fontSize: 28,
            fontWeight: FontWeight.w900,
          ),
          textAlign: TextAlign.center,
        ),
      ],
    );
  }

  Widget _buildPhotoPreviewSection(Color primary) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: const Color(0xFF141724),
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: const Color(0xFF23273A)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Preview Frame Image
          if (widget.collageUrl != null)
            Flexible(
              child: ClipRRect(
                borderRadius: BorderRadius.circular(16),
                child: Image.network(
                  widget.collageUrl!,
                  fit: BoxFit.contain,
                  loadingBuilder: (context, child, progress) {
                    if (progress == null) return child;
                    return const Center(
                      child: CircularProgressIndicator(strokeWidth: 3),
                    );
                  },
                  errorBuilder: (_, __, ___) => Container(
                    height: 220,
                    color: Colors.black26,
                    child: const Center(
                      child: Icon(Icons.photo_rounded,
                          size: 64, color: Colors.white24),
                    ),
                  ),
                ),
              ),
            )
          else
            const SizedBox(
              height: 200,
              child: Center(
                child: Icon(Icons.photo_camera_rounded,
                    size: 64, color: Colors.white24),
              ),
            ),
          const SizedBox(height: 16),
          // Print Status Badge
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
            decoration: BoxDecoration(
              color: const Color(0xFF10B981).withOpacity(0.15),
              borderRadius: BorderRadius.circular(14),
              border:
                  Border.all(color: const Color(0xFF10B981).withOpacity(0.3)),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(Icons.print_rounded,
                    color: Color(0xFF10B981), size: 22),
                const SizedBox(width: 8),
                Text(
                  "Mencetak ${widget.printCopies} Lembar ke Printer",
                  style: const TextStyle(
                    color: Color(0xFF10B981),
                    fontWeight: FontWeight.bold,
                    fontSize: 15,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildQrSection(Color primary) {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: const Color(0xFF141724),
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: const Color(0xFF23273A)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.4),
            blurRadius: 30,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // White QR Box for high contrast scanning
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(20),
              boxShadow: [
                BoxShadow(
                  color: primary.withOpacity(0.2),
                  blurRadius: 20,
                  spreadRadius: 2,
                ),
              ],
            ),
            child: _qrBytes != null
                ? Image.memory(
                    _qrBytes!,
                    width: 260,
                    height: 260,
                    fit: BoxFit.contain,
                  )
                : const SizedBox(
                    width: 260,
                    height: 260,
                    child: Center(
                      child: CircularProgressIndicator(strokeWidth: 3),
                    ),
                  ),
          ),
          const SizedBox(height: 20),
          const Text(
            "Buka Kamera HP & Arahkan ke QR Code",
            style: TextStyle(
              color: Colors.white,
              fontSize: 18,
              fontWeight: FontWeight.bold,
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 6),
          Text(
            "Foto sesi tersedia melalui tautan ini",
            style: TextStyle(
              color: Colors.white.withOpacity(0.65),
              fontSize: 14,
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 10),
          // Link Text
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            decoration: BoxDecoration(
              color: Colors.black26,
              borderRadius: BorderRadius.circular(8),
            ),
            child: Text(
              widget.downloadUrl,
              style: const TextStyle(
                color: Color(0xFF60A5FA),
                fontSize: 12,
                fontFamily: 'monospace',
              ),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFooterBar(Color primary) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
      decoration: BoxDecoration(
        color: const Color(0xFF141724),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: const Color(0xFF23273A)),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Row(
            children: [
              const Icon(Icons.timer_outlined, color: Colors.white70, size: 24),
              const SizedBox(width: 8),
              Text(
                "Kembali otomatis dalam $_secondsRemaining detik",
                style: const TextStyle(
                  color: Colors.white70,
                  fontSize: 15,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
          ElevatedButton.icon(
            style: ElevatedButton.styleFrom(
              backgroundColor: primary,
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 16),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
              ),
              elevation: 8,
            ),
            onPressed: _returnToWelcome,
            icon: const Icon(Icons.check_circle_outline_rounded, size: 22),
            label: const Text(
              "SELESAI (TAMU BERIKUTNYA)",
              style: TextStyle(
                fontWeight: FontWeight.w800,
                fontSize: 15,
                letterSpacing: 0.5,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
