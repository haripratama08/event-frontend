import 'dart:async';

import 'package:flutter/material.dart';
import 'package:photobox_pro/config/app_config.dart';
import 'package:photobox_pro/services/socket_services.dart';
import 'package:photobox_pro/widgets/app_close_button.dart';
import 'package:provider/provider.dart';

import 'frame_selection_screen.dart';
import '../widgets/custom_keyboard.dart';

class WelcomeScreen extends StatefulWidget {
  const WelcomeScreen({Key? key}) : super(key: key);

  @override
  State<WelcomeScreen> createState() => _WelcomeScreenState();
}

class _WelcomeScreenState extends State<WelcomeScreen>
    with SingleTickerProviderStateMixin {
  static const _checkOrder = [
    'api',
    'camera',
    'camera_port',
    'storage',
    'frames',
    'network'
  ];

  static const _checkLabels = {
    'api': 'API / Port',
    'camera': 'Kamera Utama',
    'camera_port': 'Port Kamera',
    'storage': 'Penyimpanan Foto',
    'frames': 'Folder Frame',
    'network': 'Koneksi QR',
  };

  static const _checkIcons = {
    'api': Icons.dns_rounded,
    'camera': Icons.camera_alt_rounded,
    'camera_port': Icons.settings_input_hdmi_rounded,
    'storage': Icons.folder_special_rounded,
    'frames': Icons.photo_library_rounded,
    'network': Icons.qr_code_2_rounded,
  };

  Timer? _preflightTimeout;
  Map<String, dynamic> _checks = {};
  bool _checking = true;
  bool _ready = false;
  String? _error;
  bool _showDetails = false;

  late AnimationController _pulseController;
  late Animation<double> _pulseAnimation;

  bool get _isBoxA => AppConfig.boxId == 'box-a';

  @override
  void initState() {
    super.initState();
    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2200),
    )..repeat(reverse: true);

    _pulseAnimation = Tween<double>(begin: 1.0, end: 1.04).animate(
      CurvedAnimation(parent: _pulseController, curve: Curves.easeInOut),
    );

    WidgetsBinding.instance.addPostFrameCallback((_) => _runPreflight());
  }

  void _runPreflight() {
    if (!mounted) return;
    _preflightTimeout?.cancel();
    setState(() {
      _checking = true;
      _ready = false;
      _error = null;
    });

    final socket = context.read<SocketService>();
    socket.once('preflight-result', (data) {
      if (!mounted) return;
      try {
        final payload =
            data is Map ? Map<String, dynamic>.from(data) : <String, dynamic>{};
        final checks = payload['checks'] is Map
            ? Map<String, dynamic>.from(payload['checks'] as Map)
            : <String, dynamic>{};
        final error = payload['error'];
        _preflightTimeout?.cancel();
        setState(() {
          _checks = checks;
          _checking = false;
          _ready = payload['ok'] == true;
          _error = error is String ? error : null;
        });
      } catch (_) {
        _preflightTimeout?.cancel();
        setState(() {
          _checking = false;
          _ready = false;
          _error = 'Respons pemeriksaan sistem tidak dapat dibaca. Coba lagi.';
        });
      }
    });

    _preflightTimeout = Timer(const Duration(seconds: 8), () {
      if (!mounted || !_checking) return;
      setState(() {
        _checking = false;
        _ready = false;
        _error = 'API tidak merespons pemeriksaan kesiapan.';
      });
    });
    socket.emit('preflight-check');
  }

  @override
  void dispose() {
    _pulseController.dispose();
    _preflightTimeout?.cancel();
    super.dispose();
  }

  void _startSession() {
    if (!_ready || _checking) return;
    _showFastNameInputDialog();
  }

  void _proceedToSession(String rawName) {
    final cleanName = rawName.trim().isEmpty ? 'GUEST' : rawName.trim();

    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => FrameSelectionScreen(
          userName: cleanName,
          userWA: '',
          userEmail: '',
        ),
      ),
    );
  }

  void _showFastNameInputDialog() {
    showDialog<String>(
      context: context,
      builder: (_) => const _GuestNameDialog(),
    ).then((name) {
      if (mounted && name != null) _proceedToSession(name);
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor:
          _isBoxA ? const Color(0xFFC71C00) : const Color(0xFF92E0FF),
      body: LayoutBuilder(
        builder: (context, constraints) {
          final screenHeight = constraints.maxHeight;

          // Safe Zone Calculation: Zero Collision with background graphics
          final double safeTop = _isBoxA
              ? (240.0 / 800.0) * screenHeight
              : (150.0 / 900.0) * screenHeight;

          final double safeBottom = _isBoxA
              ? (645.0 / 800.0) * screenHeight
              : (780.0 / 900.0) * screenHeight;

          final double safeHeight = safeBottom - safeTop;

          return Stack(
            children: [
              // 1. Pristine Graphic Background Asset
              Positioned.fill(
                child: Image.asset(
                  AppConfig.welcomeAsset,
                  fit: BoxFit.fill,
                ),
              ),

              // 2. Interactive UI strictly inside Vertical Safe Zone
              Positioned(
                top: safeTop,
                left: 0,
                right: 0,
                height: safeHeight,
                child: Center(
                  child: SingleChildScrollView(
                    physics: const BouncingScrollPhysics(),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 24),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          _buildStartButton(),
                          const SizedBox(height: 16),
                          if (_ready && !_showDetails)
                            _buildCompactStatusPill()
                          else
                            _buildPreflightPanel(),
                        ],
                      ),
                    ),
                  ),
                ),
              ),

              // 3. Discreet Floating AppCloseButton
              Positioned(
                top: 20,
                right: 20,
                child: AppCloseButton(
                  margin: EdgeInsets.zero,
                  backgroundColor: Colors.black.withOpacity(0.45),
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _buildStartButton() {
    final Color btnBg = _ready
        ? (_isBoxA ? const Color(0xFFF5C500) : const Color(0xFF0039C8))
        : const Color(0xFF2A2C38);

    final Color btnFg = _isBoxA ? const Color(0xFF420700) : Colors.white;

    final Color borderColor = _ready
        ? (_isBoxA ? const Color(0xFFFFF2A3) : Colors.white.withOpacity(0.75))
        : Colors.white.withOpacity(0.15);

    final Color shadowColor = _ready
        ? (_isBoxA
            ? const Color(0xFFF5C500).withOpacity(0.55)
            : const Color(0xFF0039C8).withOpacity(0.45))
        : Colors.transparent;

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        ScaleTransition(
          scale: _ready ? _pulseAnimation : const AlwaysStoppedAnimation(1.0),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 300),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(45),
              boxShadow: _ready
                  ? [
                      BoxShadow(
                        color: shadowColor,
                        blurRadius: 36,
                        spreadRadius: 3,
                        offset: const Offset(0, 6),
                      ),
                    ]
                  : [],
            ),
            child: ElevatedButton(
              style: ElevatedButton.styleFrom(
                padding:
                    const EdgeInsets.symmetric(horizontal: 68, vertical: 24),
                backgroundColor: btnBg,
                foregroundColor: btnFg,
                disabledBackgroundColor:
                    const Color(0xFF1E202B).withOpacity(0.85),
                disabledForegroundColor: Colors.white38,
                elevation: _ready ? 14 : 0,
                side: BorderSide(color: borderColor, width: 2.5),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(45),
                ),
              ),
              onPressed: _ready ? _startSession : null,
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (_checking) ...[
                    SizedBox(
                      width: 28,
                      height: 28,
                      child: CircularProgressIndicator(
                        strokeWidth: 3.0,
                        color: btnFg,
                      ),
                    ),
                    const SizedBox(width: 16),
                  ] else if (_ready) ...[
                    Icon(
                      Icons.camera_alt_rounded,
                      color: btnFg,
                      size: 34,
                    ),
                    const SizedBox(width: 14),
                  ],
                  Text(
                    _checking ? 'MEMERIKSA SISTEM...' : 'SENTUH UNTUK MULAI',
                    style: TextStyle(
                      color: btnFg,
                      fontSize: 26,
                      fontWeight: FontWeight.w900,
                      letterSpacing: 1.5,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
        if (_ready) ...[
          const SizedBox(height: 12),
          Text(
            "Ketuk layar untuk memulai pengalaman photobox Anda",
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.w600,
              color: _isBoxA
                  ? const Color(0xFFFFE0B2)
                  : Colors.white.withOpacity(0.9),
              shadows: const [
                Shadow(color: Colors.black54, blurRadius: 6),
              ],
            ),
          ),
        ],
      ],
    );
  }

  Widget _buildCompactStatusPill() {
    final Color pillBg =
        _isBoxA ? const Color(0xDD300500) : const Color(0xDD002277);

    final Color textColor = _isBoxA ? Colors.white : Colors.white;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      decoration: BoxDecoration(
        color: pillBg,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: const Color(0xFF00E676).withOpacity(0.4),
          width: 1.2,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.35),
            blurRadius: 16,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 9,
            height: 9,
            decoration: const BoxDecoration(
              color: Color(0xFF00E676),
              shape: BoxShape.circle,
              boxShadow: [
                BoxShadow(color: Color(0xFF00E676), blurRadius: 6),
              ],
            ),
          ),
          const SizedBox(width: 8),
          Text(
            "Sistem Siap Digunakan",
            style: TextStyle(
              color: textColor,
              fontSize: 13,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(width: 10),
          InkWell(
            onTap: () => setState(() => _showDetails = true),
            borderRadius: BorderRadius.circular(10),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.12),
                borderRadius: BorderRadius.circular(8),
              ),
              child: const Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.info_outline_rounded,
                      color: Colors.white70, size: 14),
                  SizedBox(width: 4),
                  Text(
                    "Status",
                    style: TextStyle(
                      color: Colors.white70,
                      fontSize: 11,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPreflightPanel() {
    final Color panelBg =
        _isBoxA ? const Color(0xDD300500) : const Color(0xEEFFFFFF);

    final Color titleColor = _isBoxA ? Colors.white : const Color(0xFF0039C8);
    final Color subtitleColor = _isBoxA
        ? const Color(0xFFFFF0C2).withOpacity(0.8)
        : const Color(0xFF0039C8).withOpacity(0.75);

    return Container(
      width: 520,
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
      decoration: BoxDecoration(
        color: panelBg,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(
          color: _ready
              ? const Color(0xFF00E676).withOpacity(0.4)
              : (_checking
                  ? const Color(0xFFFFC800).withOpacity(0.4)
                  : Colors.redAccent.withOpacity(0.4)),
          width: 1.5,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.35),
            blurRadius: 24,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header Status Badge & Title
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(7),
                      decoration: BoxDecoration(
                        color: _checking
                            ? const Color(0xFFFFC800).withOpacity(0.18)
                            : (_ready
                                ? const Color(0xFF00E676).withOpacity(0.18)
                                : Colors.redAccent.withOpacity(0.18)),
                        shape: BoxShape.circle,
                      ),
                      child: Icon(
                        _checking
                            ? Icons.sync_rounded
                            : (_ready
                                ? Icons.verified_rounded
                                : Icons.warning_amber_rounded),
                        color: _checking
                            ? const Color(0xFFFFC800)
                            : (_ready
                                ? const Color(0xFF00E676)
                                : Colors.redAccent),
                        size: 20,
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            _checking
                                ? 'Pemeriksaan Sistem'
                                : (_ready
                                    ? 'Semua Komponen Siap'
                                    : 'Sistem Belum Siap'),
                            style: TextStyle(
                              color: titleColor,
                              fontSize: 15,
                              fontWeight: FontWeight.bold,
                              letterSpacing: 0.3,
                            ),
                          ),
                          Text(
                            _checking
                                ? 'Memeriksa perangkat & layanan...'
                                : (_ready
                                    ? 'Semua modul beroperasi normal'
                                    : 'Periksa komponen berlabel merah/kuning'),
                            style: TextStyle(
                              color: subtitleColor,
                              fontSize: 11.5,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  IconButton(
                    icon: Icon(
                      _showDetails
                          ? Icons.keyboard_arrow_up_rounded
                          : Icons.keyboard_arrow_down_rounded,
                      color: titleColor.withOpacity(0.8),
                      size: 22,
                    ),
                    onPressed: () =>
                        setState(() => _showDetails = !_showDetails),
                    tooltip: 'Detail Status',
                  ),
                  if (!_checking)
                    IconButton(
                      icon: Icon(
                        Icons.refresh_rounded,
                        color: titleColor.withOpacity(0.8),
                        size: 20,
                      ),
                      onPressed: _runPreflight,
                      tooltip: 'Periksa Ulang',
                    ),
                ],
              ),
            ],
          ),

          if (_error != null) ...[
            const SizedBox(height: 10),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              decoration: BoxDecoration(
                color: Colors.redAccent.withOpacity(0.15),
                borderRadius: BorderRadius.circular(10),
                border: Border.all(
                  color: Colors.redAccent.withOpacity(0.35),
                  width: 1,
                ),
              ),
              child: Row(
                children: [
                  const Icon(Icons.error_outline_rounded,
                      color: Colors.redAccent, size: 16),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      _error!,
                      style: const TextStyle(
                        color: Colors.redAccent,
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],

          // Quick Hardware Summary Chips (Always Visible when panel is open)
          if (!_checking) ...[
            const SizedBox(height: 10),
            Container(
              height: 1,
              color: titleColor.withOpacity(0.12),
            ),
            const SizedBox(height: 8),
            _buildQuickHardwareChips(titleColor),
          ],

          // Expandable Detailed Checklist Rows
          if (!_checking && _showDetails) ...[
            const SizedBox(height: 8),
            Container(
              height: 1,
              color: titleColor.withOpacity(0.12),
            ),
            const SizedBox(height: 8),
            ConstrainedBox(
              constraints: const BoxConstraints(maxHeight: 180),
              child: ListView(
                shrinkWrap: true,
                children: _checkOrder.map(_buildCheckRow).toList(),
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildQuickHardwareChips(Color titleColor) {
    final primaryChecks = ['camera', 'network', 'api', 'storage'];
    return Wrap(
      spacing: 8,
      runSpacing: 6,
      children: primaryChecks.map((key) {
        final check = _checks[key] is Map
            ? Map<String, dynamic>.from(_checks[key] as Map)
            : <String, dynamic>{};
        final ok = check['ok'] == true;
        final icon = _checkIcons[key] ?? Icons.check_circle_outline;
        final label = _checkLabels[key] ?? key;

        final Color dotColor = ok ? const Color(0xFF00E676) : Colors.redAccent;
        final Color textColor = _isBoxA
            ? Colors.white70
            : const Color(0xFF0039C8).withOpacity(0.85);

        return Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
          decoration: BoxDecoration(
            color: (_isBoxA ? Colors.white : const Color(0xFF0039C8))
                .withOpacity(0.06),
            borderRadius: BorderRadius.circular(14),
            border: Border.all(
              color: dotColor.withOpacity(0.35),
              width: 1,
            ),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 7,
                height: 7,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: dotColor,
                ),
              ),
              const SizedBox(width: 6),
              Icon(icon, size: 14, color: textColor),
              const SizedBox(width: 5),
              Text(
                label,
                style: TextStyle(
                  color: textColor,
                  fontSize: 11.5,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        );
      }).toList(),
    );
  }

  Widget _buildCheckRow(String key) {
    final check = _checks[key] is Map
        ? Map<String, dynamic>.from(_checks[key] as Map)
        : <String, dynamic>{};
    final ok = check['ok'] == true;
    final required = check['required'] != false;
    final isSearching = check['searching'] == true;
    final icon = _checkIcons[key] ?? Icons.widgets_rounded;
    final label = _checkLabels[key] ?? key;
    final message = check['message']?.toString() ?? 'Tidak ada status';

    Color statusColor;
    String statusText;
    if (ok) {
      statusColor = const Color(0xFF00E676);
      statusText = message.isNotEmpty && message != 'OK' ? message : 'Ready';
    } else if (isSearching) {
      statusColor = const Color(0xFFFFC800);
      statusText = 'Mencari...';
    } else {
      statusColor = required ? Colors.redAccent : const Color(0xFFFFC800);
      statusText = message;
    }

    final Color textColor =
        _isBoxA ? Colors.white.withOpacity(0.9) : const Color(0xFF0039C8);

    return Container(
      margin: const EdgeInsets.symmetric(vertical: 2.5),
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: (_isBoxA ? Colors.white : const Color(0xFF0039C8))
            .withOpacity(0.04),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(
          color: ok ? Colors.transparent : statusColor.withOpacity(0.3),
          width: 1,
        ),
      ),
      child: Row(
        children: [
          Icon(icon, color: ok ? statusColor : statusColor, size: 15),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              label,
              style: TextStyle(
                color: textColor,
                fontSize: 12,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          Text(
            statusText,
            style: TextStyle(
              color: statusColor,
              fontSize: 11,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }
}

class _GuestNameDialog extends StatefulWidget {
  const _GuestNameDialog();

  @override
  State<_GuestNameDialog> createState() => _GuestNameDialogState();
}

class _GuestNameDialogState extends State<_GuestNameDialog> {
  final nameController = TextEditingController();
  bool showKeyboard = true;

  void _editName(String key) {
    final value = nameController.value;
    final selection = value.selection;
    var start = selection.isValid ? selection.start : value.text.length;
    final end = selection.isValid ? selection.end : start;
    if (key.isEmpty && start == end && start > 0) {
      start -= value.text.substring(0, start).characters.last.length;
    }
    final text = value.text.replaceRange(start, end, key);
    if (text.characters.length > 15) return;
    nameController.value = TextEditingValue(
        text: text,
        selection: TextSelection.collapsed(offset: start + key.length));
  }

  @override
  void dispose() {
    nameController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      scrollable: true,
      backgroundColor: const Color(0xFF141724),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(24),
        side: const BorderSide(color: Color(0xFF282F48), width: 1.5),
      ),
      titlePadding: const EdgeInsets.fromLTRB(28, 28, 28, 10),
      contentPadding: const EdgeInsets.fromLTRB(28, 10, 28, 20),
      actionsPadding: const EdgeInsets.fromLTRB(28, 10, 28, 28),
      title: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: AppConfig.primaryColor.withOpacity(0.2),
              shape: BoxShape.circle,
            ),
            child: Icon(Icons.person_rounded,
                color: AppConfig.primaryColor, size: 28),
          ),
          const SizedBox(width: 14),
          const Expanded(
            child: Text(
              "Masukkan Nama Tamu",
              style: TextStyle(
                color: Colors.white,
                fontSize: 20,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ],
      ),
      content: SizedBox(
          width: 740,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                "Nama memudahkan Anda mencari & mengklaim file foto jika kedaluwarsa.",
                style: TextStyle(
                  color: Colors.white.withOpacity(0.65),
                  fontSize: 14,
                  height: 1.4,
                ),
              ),
              const SizedBox(height: 18),
              TextField(
                controller: nameController,
                autofocus: true,
                keyboardType: TextInputType.none,
                onTap: () => setState(() => showKeyboard = true),
                onSubmitted: (_) => Navigator.pop(context, nameController.text),
                maxLength: 15,
                textCapitalization: TextCapitalization.words,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 18,
                  fontWeight: FontWeight.w600,
                ),
                decoration: InputDecoration(
                  filled: true,
                  fillColor: const Color(0xFF0C0E17),
                  hintText: "Contoh: Budi, Sarah",
                  hintStyle: TextStyle(color: Colors.white.withOpacity(0.3)),
                  counterStyle: TextStyle(color: Colors.white.withOpacity(0.4)),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(16),
                    borderSide: const BorderSide(color: Color(0xFF282F48)),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(16),
                    borderSide:
                        BorderSide(color: AppConfig.primaryColor, width: 2),
                  ),
                  contentPadding:
                      const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
                ),
              ),
              if (showKeyboard)
                FittedBox(
                  fit: BoxFit.scaleDown,
                  child: SizedBox(
                      width: 740,
                      child: CustomKeyboard(
                        onKeyTap: _editName,
                        onBackspace: () => _editName(''),
                        onClear: nameController.clear,
                        onClose: () => setState(() => showKeyboard = false),
                        onSubmit: () =>
                            Navigator.pop(context, nameController.text),
                      )),
                ),
            ],
          )),
      actions: [
        Row(
          children: [
            Expanded(
              child: OutlinedButton(
                style: OutlinedButton.styleFrom(
                  side: BorderSide(color: Colors.white.withOpacity(0.25)),
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                ),
                onPressed: () {
                  Navigator.pop(context, 'GUEST');
                },
                child: const Text(
                  "LEWATI (GUEST)",
                  style: TextStyle(
                    color: Colors.white70,
                    fontWeight: FontWeight.bold,
                    fontSize: 14,
                  ),
                ),
              ),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppConfig.primaryColor,
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                  elevation: 6,
                ),
                onPressed: () {
                  final name = nameController.text.trim();
                  Navigator.pop(context, name);
                },
                child: const Text(
                  "LANJUTKAN",
                  style: TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                    fontSize: 14,
                  ),
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }
}
