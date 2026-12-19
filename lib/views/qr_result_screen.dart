import 'dart:convert';
import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:photobox_pro/config/app_config.dart';
import 'welcome_screen.dart';

class QRResultScreen extends StatefulWidget {
  final String downloadUrl;
  final String? qrCodeDataUrl;

  const QRResultScreen({
    Key? key,
    required this.downloadUrl,
    this.qrCodeDataUrl,
  }) : super(key: key);

  @override
  State<QRResultScreen> createState() => _QRResultScreenState();
}

class _QRResultScreenState extends State<QRResultScreen> {
  Uint8List? _qrBytes;

  @override
  void initState() {
    super.initState();
    _decodeQrData();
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

  void _returnToWelcome() {
    if (!mounted) return;
    Navigator.of(context).pushAndRemoveUntil(
      MaterialPageRoute(builder: (context) => const WelcomeScreen()),
      (route) => false,
    );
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

              Expanded(
                child: Center(
                    child: SingleChildScrollView(
                        child: _buildQrSection(primaryColor))),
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
      child: ElevatedButton.icon(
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
    );
  }
}
