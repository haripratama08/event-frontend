import 'package:flutter/material.dart';
import 'package:photobox_pro/config/app_config.dart';
import '../widgets/custom_keyboard.dart';
import 'frame_selection_screen.dart';

class RegistrationScreen extends StatefulWidget {
  const RegistrationScreen({Key? key}) : super(key: key);

  @override
  State<RegistrationScreen> createState() => _RegistrationScreenState();
}

class _RegistrationScreenState extends State<RegistrationScreen> {
  final TextEditingController nameCtrl = TextEditingController();
  final TextEditingController waCtrl = TextEditingController();
  final TextEditingController emailCtrl = TextEditingController();

  TextEditingController? activeController;
  bool _isNumpadMode = false;
  String? _validationError;

  void _setActiveController(TextEditingController controller, bool isNumpad) {
    setState(() {
      activeController = controller;
      _isNumpadMode = isNumpad;
      _validationError = null;
    });
  }

  void _handleNextField() {
    if (activeController == nameCtrl) {
      _setActiveController(waCtrl, true);
    } else if (activeController == waCtrl) {
      _setActiveController(emailCtrl, false);
    } else {
      setState(() => activeController = null);
      if (nameCtrl.text.isNotEmpty &&
          (waCtrl.text.isNotEmpty || emailCtrl.text.isNotEmpty)) {
        _submitData();
      }
    }
  }

  void _submitData() {
    setState(() => activeController = null);

    if (nameCtrl.text.trim().isEmpty) {
      setState(() {
        _validationError = "Silakan isi Nama Lengkap terlebih dahulu!";
      });
      return;
    }

    if (waCtrl.text.trim().isEmpty && emailCtrl.text.trim().isEmpty) {
      setState(() {
        _validationError =
            "Mohon isi minimal salah satu kontak (WhatsApp atau Email)!";
      });
      return;
    }

    setState(() => _validationError = null);

    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => FrameSelectionScreen(
          userName: nameCtrl.text.trim(),
          userWA: waCtrl.text.trim(),
          userEmail: emailCtrl.text.trim(),
        ),
      ),
    );
  }

  @override
  void dispose() {
    nameCtrl.dispose();
    waCtrl.dispose();
    emailCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final primary = AppConfig.primaryColor;

    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        iconTheme: const IconThemeData(color: Colors.white, size: 28),
        leading: IconButton(
          icon: Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: Colors.black.withOpacity(0.4),
              shape: BoxShape.circle,
            ),
            child: const Icon(Icons.arrow_back_rounded, color: Colors.white),
          ),
          onPressed: () => Navigator.pop(context),
        ),
        title: _buildStepIndicator(primary),
        centerTitle: true,
      ),
      extendBodyBehindAppBar: true,
      body: GestureDetector(
        onTap: () {
          if (activeController != null) {
            setState(() => activeController = null);
          }
        },
        behavior: HitTestBehavior.translucent,
        child: Container(
          decoration: const BoxDecoration(
            gradient: RadialGradient(
              colors: [Color(0xFF1E1F2A), Color(0xFF0F1015)],
              center: Alignment.center,
              radius: 1.5,
            ),
          ),
          child: Column(
            children: [
              Expanded(
                child: Center(
                  child: SingleChildScrollView(
                    physics: const BouncingScrollPhysics(),
                    padding: const EdgeInsets.symmetric(
                        horizontal: 24, vertical: 80),
                    child: Container(
                      constraints: const BoxConstraints(maxWidth: 620),
                      padding: const EdgeInsets.all(36),
                      decoration: BoxDecoration(
                        color: const Color(0xFF181924),
                        borderRadius: BorderRadius.circular(28),
                        border: Border.all(
                          color: Colors.white.withOpacity(0.1),
                          width: 1.5,
                        ),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withOpacity(0.6),
                            blurRadius: 36,
                            offset: const Offset(0, 16),
                          ),
                        ],
                      ),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          // Header Form
                          Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Container(
                                padding: const EdgeInsets.all(10),
                                decoration: BoxDecoration(
                                  color: primary.withOpacity(0.18),
                                  shape: BoxShape.circle,
                                ),
                                child: Icon(Icons.send_rounded,
                                    color: primary, size: 26),
                              ),
                              const SizedBox(width: 12),
                              const Text(
                                "Data Pengiriman",
                                style: TextStyle(
                                  fontSize: 30,
                                  fontWeight: FontWeight.w900,
                                  color: Colors.white,
                                  letterSpacing: 0.8,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 8),
                          Text(
                            "Hasil foto & video soft file akan dikirimkan otomatis ke kontak Anda.",
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              fontSize: 15,
                              color: Colors.white.withOpacity(0.65),
                              height: 1.4,
                            ),
                          ),

                          if (_validationError != null) ...[
                            const SizedBox(height: 18),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 16, vertical: 12),
                              decoration: BoxDecoration(
                                color: Colors.redAccent.withOpacity(0.15),
                                borderRadius: BorderRadius.circular(14),
                                border: Border.all(
                                    color: Colors.redAccent.withOpacity(0.5)),
                              ),
                              child: Row(
                                children: [
                                  const Icon(Icons.error_outline_rounded,
                                      color: Colors.redAccent, size: 22),
                                  const SizedBox(width: 10),
                                  Expanded(
                                    child: Text(
                                      _validationError!,
                                      style: const TextStyle(
                                        color: Colors.redAccent,
                                        fontSize: 14,
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],

                          const SizedBox(height: 28),

                          // Field: Nama Lengkap
                          _buildTextField(
                            controller: nameCtrl,
                            label: "Nama Lengkap",
                            hint: "Ketik nama Anda",
                            icon: Icons.person_rounded,
                            isNumpad: false,
                            isRequired: true,
                            primary: primary,
                          ),
                          const SizedBox(height: 18),

                          // Field: WhatsApp
                          _buildTextField(
                            controller: waCtrl,
                            label: "Nomor WhatsApp",
                            hint: "Contoh: 08123456789",
                            icon: Icons.chat_bubble_rounded,
                            isNumpad: true,
                            badge: "Rekomendasi Utama",
                            primary: primary,
                          ),
                          const SizedBox(height: 18),

                          // Field: Email
                          _buildTextField(
                            controller: emailCtrl,
                            label: "Alamat Email",
                            hint: "nama@email.com (opsional)",
                            icon: Icons.email_rounded,
                            isNumpad: false,
                            primary: primary,
                          ),
                          const SizedBox(height: 32),

                          // Action Button: Lanjut Pilih Frame
                          SizedBox(
                            height: 64,
                            child: ElevatedButton(
                              style: ElevatedButton.styleFrom(
                                backgroundColor: primary,
                                foregroundColor: Colors.white,
                                elevation: 8,
                                shadowColor: primary.withOpacity(0.55),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(18),
                                ),
                              ),
                              onPressed: _submitData,
                              child: const Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Text(
                                    "LANJUT PILIH FRAME",
                                    style: TextStyle(
                                      fontSize: 18,
                                      fontWeight: FontWeight.w900,
                                      letterSpacing: 1.2,
                                    ),
                                  ),
                                  SizedBox(width: 12),
                                  Icon(Icons.arrow_forward_rounded, size: 24),
                                ],
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),

              // Interactive Smart Custom Keyboard
              if (activeController != null)
                CustomKeyboard(
                  isNumpad: _isNumpadMode,
                  onKeyTap: (val) {
                    setState(() {
                      activeController!.text += val;
                      _validationError = null;
                    });
                  },
                  onBackspace: () {
                    if (activeController!.text.isNotEmpty) {
                      setState(() {
                        activeController!.text = activeController!.text
                            .substring(0, activeController!.text.length - 1);
                      });
                    }
                  },
                  onClear: () {
                    setState(() {
                      activeController!.clear();
                    });
                  },
                  onToggleMode: () {
                    setState(() {
                      _isNumpadMode = !_isNumpadMode;
                    });
                  },
                  onSubmit: _handleNextField,
                  onClose: () {
                    setState(() {
                      activeController = null;
                    });
                  },
                ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildStepIndicator(Color primary) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
      decoration: BoxDecoration(
        color: Colors.black.withOpacity(0.45),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: Colors.white.withOpacity(0.12)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
            decoration: BoxDecoration(
              color: primary,
              borderRadius: BorderRadius.circular(10),
            ),
            child: const Text(
              "Langkah 1/4",
              style: TextStyle(
                color: Colors.white,
                fontSize: 12,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
          const SizedBox(width: 8),
          const Text(
            "Isi Data Diri",
            style: TextStyle(
              color: Colors.white,
              fontSize: 13,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTextField({
    required TextEditingController controller,
    required String label,
    required String hint,
    required IconData icon,
    required bool isNumpad,
    required Color primary,
    bool isRequired = false,
    String? badge,
  }) {
    final bool isActive = activeController == controller;
    final bool hasText = controller.text.isNotEmpty;

    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: () => _setActiveController(controller, isNumpad),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
        decoration: BoxDecoration(
          color: isActive ? const Color(0xFF222433) : const Color(0xFF1C1D28),
          borderRadius: BorderRadius.circular(18),
          border: Border.all(
            color: isActive
                ? primary
                : (hasText
                    ? Colors.white.withOpacity(0.3)
                    : Colors.white.withOpacity(0.12)),
            width: isActive ? 2.2 : 1.2,
          ),
          boxShadow: isActive
              ? [
                  BoxShadow(
                    color: primary.withOpacity(0.25),
                    blurRadius: 16,
                    offset: const Offset(0, 4),
                  ),
                ]
              : [],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(
                  icon,
                  size: 18,
                  color: isActive ? primary : Colors.white60,
                ),
                const SizedBox(width: 8),
                Text(
                  label,
                  style: TextStyle(
                    color: isActive ? Colors.white : Colors.white70,
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                if (isRequired) ...[
                  const SizedBox(width: 4),
                  const Text(
                    "*Wajib",
                    style: TextStyle(
                      color: Colors.amberAccent,
                      fontSize: 11,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
                const Spacer(),
                if (badge != null)
                  Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                    decoration: BoxDecoration(
                      color: const Color(0xFF00E676).withOpacity(0.15),
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(
                          color: const Color(0xFF00E676).withOpacity(0.4)),
                    ),
                    child: Text(
                      badge,
                      style: const TextStyle(
                        color: Color(0xFF00E676),
                        fontSize: 11,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                Expanded(
                  child: Text(
                    hasText ? controller.text : hint,
                    style: TextStyle(
                      color: hasText
                          ? Colors.white
                          : Colors.white.withOpacity(0.3),
                      fontSize: 19,
                      fontWeight:
                          hasText ? FontWeight.bold : FontWeight.normal,
                      letterSpacing: 0.5,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                if (hasText)
                  InkWell(
                    onTap: () {
                      setState(() {
                        controller.clear();
                      });
                    },
                    borderRadius: BorderRadius.circular(16),
                    child: Container(
                      padding: const EdgeInsets.all(4),
                      decoration: BoxDecoration(
                        color: Colors.white.withOpacity(0.12),
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(
                        Icons.close_rounded,
                        size: 16,
                        color: Colors.white70,
                      ),
                    ),
                  )
                else if (isActive)
                  Container(
                    width: 2,
                    height: 20,
                    color: primary,
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
