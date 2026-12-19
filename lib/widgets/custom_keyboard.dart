import 'package:flutter/material.dart';
import 'package:photobox_pro/config/app_config.dart';

class CustomKeyboard extends StatelessWidget {
  final Function(String) onKeyTap;
  final VoidCallback onBackspace;
  final VoidCallback onClose;
  final VoidCallback? onClear;
  final VoidCallback? onSubmit;
  final VoidCallback? onToggleMode;
  final bool isNumpad;
  final bool guestName;

  const CustomKeyboard({
    Key? key,
    required this.onKeyTap,
    required this.onBackspace,
    required this.onClose,
    this.onClear,
    this.onSubmit,
    this.onToggleMode,
    this.isNumpad = false,
    this.guestName = false,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final primary = AppConfig.primaryColor;

    return Container(
      decoration: BoxDecoration(
        color: const Color(0xFF14151C),
        border: Border(
          top: BorderSide(color: Colors.white.withOpacity(0.12), width: 1.5),
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.6),
            blurRadius: 20,
            offset: const Offset(0, -6),
          ),
        ],
      ),
      padding: const EdgeInsets.only(bottom: 18, top: 8, left: 16, right: 16),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Control Bar
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
            child: Row(
              children: [
                // Keyboard Mode Badge / Switcher
                if (onToggleMode != null)
                  InkWell(
                    onTap: onToggleMode,
                    borderRadius: BorderRadius.circular(12),
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 14, vertical: 6),
                      decoration: BoxDecoration(
                        color: Colors.white.withOpacity(0.08),
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                            color: Colors.white.withOpacity(0.15), width: 1),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            isNumpad
                                ? Icons.keyboard_alt_outlined
                                : Icons.dialpad_rounded,
                            color: Colors.white70,
                            size: 18,
                          ),
                          const SizedBox(width: 8),
                          Text(
                            isNumpad
                                ? "Ganti ke Huruf (ABC)"
                                : "Ganti ke Angka (123)",
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 13,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                const Spacer(),
                if (onClear != null)
                  TextButton.icon(
                    onPressed: onClear,
                    icon: const Icon(Icons.clear_all_rounded,
                        color: Colors.white54, size: 18),
                    label: const Text(
                      "Hapus Semua",
                      style: TextStyle(
                        color: Colors.white60,
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                const SizedBox(width: 8),
                TextButton.icon(
                  onPressed: onClose,
                  style: TextButton.styleFrom(
                    backgroundColor: primary.withOpacity(0.18),
                    padding:
                        const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                      side:
                          BorderSide(color: primary.withOpacity(0.4), width: 1),
                    ),
                  ),
                  icon: const Icon(Icons.keyboard_hide_rounded,
                      color: Colors.white, size: 18),
                  label: const Text(
                    "Tutup",
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 14,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 6),

          // Keyboard Body: Numpad vs QWERTY
          if (isNumpad)
            _buildNumpadLayout(primary)
          else
            _buildQwertyLayout(primary),
        ],
      ),
    );
  }

  Widget _buildNumpadLayout(Color primary) {
    return Container(
      constraints: const BoxConstraints(maxWidth: 580),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              _buildNumpadKey('1'),
              _buildNumpadKey('2'),
              _buildNumpadKey('3'),
            ],
          ),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              _buildNumpadKey('4'),
              _buildNumpadKey('5'),
              _buildNumpadKey('6'),
            ],
          ),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              _buildNumpadKey('7'),
              _buildNumpadKey('8'),
              _buildNumpadKey('9'),
            ],
          ),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              _buildNumpadKey('08', label: '08', flex: 1),
              _buildNumpadKey('0', flex: 1),
              _buildActionKey(
                icon: Icons.backspace_rounded,
                onTap: onBackspace,
                color: Colors.redAccent.shade400,
                flex: 1,
              ),
            ],
          ),
          if (onSubmit != null) ...[
            const SizedBox(height: 8),
            Container(
              margin: const EdgeInsets.symmetric(horizontal: 6),
              height: 54,
              width: double.infinity,
              child: ElevatedButton.icon(
                style: ElevatedButton.styleFrom(
                  backgroundColor: primary,
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                  elevation: 6,
                ),
                onPressed: onSubmit,
                icon: const Icon(Icons.check_circle_rounded, size: 22),
                label: const Text(
                  "SELESAI / LANJUT",
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    letterSpacing: 1.2,
                  ),
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildNumpadKey(String value, {String? label, int flex = 1}) {
    return Expanded(
      flex: flex,
      child: Container(
        height: 60,
        margin: const EdgeInsets.all(5),
        child: Material(
          color: const Color(0xFF242634),
          borderRadius: BorderRadius.circular(14),
          elevation: 3,
          child: InkWell(
            borderRadius: BorderRadius.circular(14),
            onTap: () => onKeyTap(value),
            splashColor: Colors.white24,
            child: Container(
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: Colors.white.withOpacity(0.12)),
              ),
              child: Center(
                child: Text(
                  label ?? value,
                  style: const TextStyle(
                    fontSize: 26,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildQwertyLayout(Color primary) {
    return Column(
      children: [
        _buildKeyboardRow(['1', '2', '3', '4', '5', '6', '7', '8', '9', '0']),
        _buildKeyboardRow(['Q', 'W', 'E', 'R', 'T', 'Y', 'U', 'I', 'O', 'P']),
        _buildKeyboardRow(['A', 'S', 'D', 'F', 'G', 'H', 'J', 'K', 'L']),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            _buildSpecialKey(
              label: guestName ? '-' : '@',
              width: 58,
              onTap: () => onKeyTap(guestName ? '-' : '@'),
            ),
            ...['Z', 'X', 'C', 'V', 'B', 'N', 'M', '.', '_']
                .map((k) => _buildKey(k)),
            _buildActionKey(
              icon: Icons.backspace_rounded,
              onTap: onBackspace,
              color: Colors.redAccent.shade400,
              width: 68,
            ),
          ],
        ),
        const SizedBox(height: 6),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            if (!guestName)
              _buildSpecialKey(
                label: '.com',
                width: 80,
                onTap: () => onKeyTap('.com'),
              ),
            const SizedBox(width: 8),
            _buildSpaceKey(width: guestName ? 460 : 380),
            const SizedBox(width: 8),
            if (onSubmit != null)
              _buildSubmitKey(primary, width: 120)
            else
              _buildSpecialKey(
                label: '-',
                width: 60,
                onTap: () => onKeyTap('-'),
              ),
          ],
        ),
      ],
    );
  }

  Widget _buildKeyboardRow(List<String> keys) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: keys.map((k) => _buildKey(k)).toList(),
    );
  }

  Widget _buildKey(String label, {double width = 50}) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 3, vertical: 3),
      width: width,
      height: 52,
      child: Material(
        color: const Color(0xFF252735),
        borderRadius: BorderRadius.circular(10),
        elevation: 2,
        child: InkWell(
          borderRadius: BorderRadius.circular(10),
          onTap: () => onKeyTap(label),
          splashColor: Colors.white24,
          child: Container(
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: Colors.white.withOpacity(0.12)),
            ),
            child: Center(
              child: Text(
                label,
                style: const TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildSpecialKey({
    required String label,
    required double width,
    required VoidCallback onTap,
  }) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 3, vertical: 3),
      width: width,
      height: 52,
      child: Material(
        color: const Color(0xFF1F212D),
        borderRadius: BorderRadius.circular(10),
        elevation: 2,
        child: InkWell(
          borderRadius: BorderRadius.circular(10),
          onTap: onTap,
          splashColor: Colors.white24,
          child: Container(
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: Colors.white.withOpacity(0.18)),
            ),
            child: Center(
              child: Text(
                label,
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: Colors.white70,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildActionKey({
    required IconData icon,
    required VoidCallback onTap,
    required Color color,
    double? width,
    int? flex,
  }) {
    Widget card = Material(
      color: color.withOpacity(0.85),
      borderRadius: BorderRadius.circular(12),
      elevation: 3,
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: onTap,
        splashColor: Colors.white30,
        child: Center(
          child: Icon(icon, color: Colors.white, size: 24),
        ),
      ),
    );

    if (flex != null) {
      return Expanded(
        flex: flex,
        child: Container(
          height: 60,
          margin: const EdgeInsets.all(5),
          child: card,
        ),
      );
    }

    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 4, vertical: 3),
      width: width ?? 64,
      height: 52,
      child: card,
    );
  }

  Widget _buildSpaceKey({required double width}) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 3, vertical: 3),
      width: width,
      height: 52,
      child: Material(
        color: const Color(0xFF252735),
        borderRadius: BorderRadius.circular(10),
        elevation: 2,
        child: InkWell(
          borderRadius: BorderRadius.circular(10),
          onTap: () => onKeyTap(' '),
          splashColor: Colors.white24,
          child: Container(
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: Colors.white.withOpacity(0.12)),
            ),
            child: const Center(
              child: Text(
                "SPASI",
                style: TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.bold,
                  letterSpacing: 2.0,
                  color: Colors.white54,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildSubmitKey(Color primary, {required double width}) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 3, vertical: 3),
      width: width,
      height: 52,
      child: Material(
        color: primary,
        borderRadius: BorderRadius.circular(10),
        elevation: 4,
        child: InkWell(
          borderRadius: BorderRadius.circular(10),
          onTap: onSubmit,
          splashColor: Colors.white30,
          child: const Center(
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.check_rounded, color: Colors.white, size: 20),
                SizedBox(width: 4),
                Text(
                  "OK",
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                    letterSpacing: 1.0,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
