import 'package:flutter/material.dart';
import 'package:photobox_pro/config/app_config.dart';
import 'package:photobox_pro/services/socket_services.dart';
import 'package:provider/provider.dart';

import '../viewmodels/frame_selection_viewmodel.dart';
import 'studio_capture_screen.dart';

class FrameSelectionScreen extends StatefulWidget {
  final String userName, userWA, userEmail;

  const FrameSelectionScreen({
    Key? key,
    required this.userName,
    required this.userWA,
    required this.userEmail,
  }) : super(key: key);

  @override
  State<FrameSelectionScreen> createState() => _FrameSelectionScreenState();
}

class _FrameSelectionScreenState extends State<FrameSelectionScreen> {
  final ScrollController _frameScrollController = ScrollController();
  int _selectedIndex = 0;

  @override
  void dispose() {
    _frameScrollController.dispose();
    super.dispose();
  }

  void _scrollFramesBy(double distance) {
    if (!_frameScrollController.hasClients) return;
    final position = _frameScrollController.position;
    final target = (_frameScrollController.offset + distance)
        .clamp(position.minScrollExtent, position.maxScrollExtent)
        .toDouble();
    _frameScrollController.animateTo(
      target,
      duration: const Duration(milliseconds: 350),
      curve: Curves.easeOutCubic,
    );
  }

  void _proceedWithFrame(Map<String, dynamic> frame) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => StudioCaptureScreen(
          frameConfig: frame,
          userName: widget.userName,
          userWA: widget.userWA,
          userEmail: widget.userEmail,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final primary = AppConfig.primaryColor;

    return ChangeNotifierProvider(
      create: (context) =>
          FrameSelectionViewModel(context.read<SocketService>()),
      child: Consumer<FrameSelectionViewModel>(
        builder: (context, vm, child) {
          // Keep index bounded
          if (vm.frames.isNotEmpty && _selectedIndex >= vm.frames.length) {
            _selectedIndex = vm.frames.length - 1;
          }

          final selectedFrame =
              vm.frames.isNotEmpty ? vm.frames[_selectedIndex] : null;

          return Scaffold(
            extendBodyBehindAppBar: true,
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
                  child: const Icon(Icons.arrow_back_rounded,
                      color: Colors.white),
                ),
                onPressed: () => Navigator.pop(context),
              ),
              title: _buildStepIndicator(primary),
              centerTitle: true,
            ),
            body: Container(
              decoration: const BoxDecoration(
                gradient: RadialGradient(
                  colors: [Color(0xFF1E1F2A), Color(0xFF0F1015)],
                  center: Alignment.center,
                  radius: 1.5,
                ),
              ),
              child: SafeArea(
                child: Column(
                  children: [
                    // Header Title
                    Padding(
                      padding: const EdgeInsets.fromLTRB(24, 12, 24, 12),
                      child: Column(
                        children: [
                          const Text(
                            "Pilih Desain Frame",
                            style: TextStyle(
                              fontSize: 34,
                              fontWeight: FontWeight.w900,
                              color: Colors.white,
                              letterSpacing: 1.1,
                            ),
                          ),
                          const SizedBox(height: 6),
                          Text(
                            "Ketuk desain favoritmu, lalu tekan tombol Mulai Sesi di bawah.",
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              fontSize: 16,
                              color: Colors.white.withOpacity(0.65),
                            ),
                          ),
                        ],
                      ),
                    ),

                    // Frames Carousel Area
                    Expanded(
                      child: _buildContent(context, vm, primary),
                    ),

                    // Bottom Confirmation Action Bar
                    if (selectedFrame != null)
                      _buildBottomActionBar(selectedFrame, primary),
                  ],
                ),
              ),
            ),
          );
        },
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
              "Langkah 2/4",
              style: TextStyle(
                color: Colors.white,
                fontSize: 12,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
          const SizedBox(width: 8),
          const Text(
            "Pilih Frame",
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

  Widget _buildContent(
      BuildContext context, FrameSelectionViewModel vm, Color primary) {
    if (vm.isLoading) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            CircularProgressIndicator(
              color: primary,
              strokeWidth: 4,
            ),
            const SizedBox(height: 25),
            Text(
              "Memuat koleksi frame...",
              style: TextStyle(
                color: Colors.white.withOpacity(0.7),
                fontSize: 18,
                letterSpacing: 1.1,
              ),
            ),
          ],
        ),
      );
    }

    if (vm.error != null) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(vm.error!, textAlign: TextAlign.center,
                style: const TextStyle(color: Colors.white70, fontSize: 18)),
            const SizedBox(height: 20),
            ElevatedButton(onPressed: vm.fetchFrames, child: const Text('Coba lagi')),
          ],
        ),
      );
    }

    if (vm.frames.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.photo_library_outlined,
                size: 80, color: Colors.white.withOpacity(0.3)),
            const SizedBox(height: 20),
            Text(
              "Belum ada frame yang tersedia.",
              style:
                  TextStyle(color: Colors.white.withOpacity(0.6), fontSize: 20),
            ),
          ],
        ),
      );
    }

    return Stack(
      children: [
        GestureDetector(
          behavior: HitTestBehavior.opaque,
          onHorizontalDragUpdate: (details) {
            if (!_frameScrollController.hasClients) return;
            final position = _frameScrollController.position;
            final target = (_frameScrollController.offset - details.delta.dx)
                .clamp(position.minScrollExtent, position.maxScrollExtent)
                .toDouble();
            _frameScrollController.jumpTo(target);
          },
          onHorizontalDragEnd: (details) {
            if (!_frameScrollController.hasClients) return;
            final position = _frameScrollController.position;
            final target = (_frameScrollController.offset -
                    (details.primaryVelocity ?? 0) * 0.18)
                .clamp(position.minScrollExtent, position.maxScrollExtent)
                .toDouble();
            _frameScrollController.animateTo(
              target,
              duration: const Duration(milliseconds: 280),
              curve: Curves.easeOut,
            );
          },
          child: ListView.builder(
            controller: _frameScrollController,
            physics: const BouncingScrollPhysics(),
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 100, vertical: 16),
            itemCount: vm.frames.length,
            itemBuilder: (context, index) {
              final frame = vm.frames[index];
              final isSelected = index == _selectedIndex;
              return _buildFrameCard(context, frame, index, isSelected, primary);
            },
          ),
        ),

        // Scroll Left Button
        Positioned(
          left: 16,
          top: 0,
          bottom: 0,
          child: _buildScrollButton(
            icon: Icons.chevron_left_rounded,
            label: 'Frame sebelumnya',
            onPressed: () => _scrollFramesBy(-380),
          ),
        ),

        // Scroll Right Button
        Positioned(
          right: 16,
          top: 0,
          bottom: 0,
          child: _buildScrollButton(
            icon: Icons.chevron_right_rounded,
            label: 'Frame berikutnya',
            onPressed: () => _scrollFramesBy(380),
          ),
        ),
      ],
    );
  }

  Widget _buildScrollButton({
    required IconData icon,
    required String label,
    required VoidCallback onPressed,
  }) {
    return Center(
      child: Semantics(
        button: true,
        label: label,
        child: Material(
          color: Colors.black.withOpacity(0.65),
          shape: const CircleBorder(),
          elevation: 10,
          child: InkWell(
            customBorder: const CircleBorder(),
            onTap: onPressed,
            child: Container(
              width: 68,
              height: 68,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(color: Colors.white.withOpacity(0.2)),
              ),
              child: Icon(icon, color: Colors.white, size: 48),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildFrameCard(BuildContext context, Map<String, dynamic> frame,
      int index, bool isSelected, Color primary) {
    final slotCount = frame['slot_count'] ?? 4;

    return GestureDetector(
      onTap: () {
        setState(() {
          _selectedIndex = index;
        });
      },
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 250),
        width: 320,
        margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        decoration: BoxDecoration(
          color: const Color(0xFF191A25),
          borderRadius: BorderRadius.circular(24),
          border: Border.all(
            color: isSelected ? primary : Colors.white.withOpacity(0.12),
            width: isSelected ? 3.5 : 1.5,
          ),
          boxShadow: [
            BoxShadow(
              color: isSelected
                  ? primary.withOpacity(0.4)
                  : Colors.black.withOpacity(0.5),
              blurRadius: isSelected ? 28 : 18,
              offset: Offset(0, isSelected ? 10 : 8),
            ),
          ],
        ),
        clipBehavior: Clip.antiAlias,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Frame Image Preview & Badges
            Expanded(
              child: Stack(
                fit: StackFit.expand,
                children: [
                  Container(color: const Color(0xFF101116)),
                  Image.network(
                    frame['asset_path'],
                    fit: BoxFit.contain,
                    loadingBuilder: (context, child, loadingProgress) {
                      if (loadingProgress == null) return child;
                      return Center(
                        child: CircularProgressIndicator(
                          color: primary.withOpacity(0.6),
                        ),
                      );
                    },
                    errorBuilder: (context, error, stackTrace) => const Center(
                      child: Icon(Icons.broken_image_rounded,
                          size: 60, color: Colors.white24),
                    ),
                  ),

                  // Slot Count Badge
                  Positioned(
                    top: 14,
                    left: 14,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 12, vertical: 6),
                      decoration: BoxDecoration(
                        color: Colors.black.withOpacity(0.75),
                        borderRadius: BorderRadius.circular(14),
                        border:
                            Border.all(color: Colors.white.withOpacity(0.2)),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(Icons.camera_alt_rounded,
                              color: Colors.white, size: 16),
                          const SizedBox(width: 6),
                          Text(
                            "$slotCount Pose",
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 13,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),

                  // Selected Checkmark Badge
                  if (isSelected)
                    Positioned(
                      top: 14,
                      right: 14,
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 12, vertical: 6),
                        decoration: BoxDecoration(
                          color: primary,
                          borderRadius: BorderRadius.circular(14),
                          boxShadow: [
                            BoxShadow(
                              color: primary.withOpacity(0.6),
                              blurRadius: 10,
                            ),
                          ],
                        ),
                        child: const Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(Icons.check_circle_rounded,
                                color: Colors.white, size: 18),
                            SizedBox(width: 4),
                            Text(
                              "Terpilih",
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: 13,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                ],
              ),
            ),

            // Frame Title Area
            Container(
              decoration: BoxDecoration(
                color: isSelected ? primary : const Color(0xFF222433),
              ),
              padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 14),
              child: Column(
                children: [
                  Text(
                    frame['name'] ?? 'Untitled Frame',
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      letterSpacing: 0.8,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildBottomActionBar(Map<String, dynamic> frame, Color primary) {
    final frameName = frame['name'] ?? 'Frame';
    final slotCount = frame['slot_count'] ?? 4;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 14),
      decoration: BoxDecoration(
        color: const Color(0xFF14151C),
        border: Border(
          top: BorderSide(color: Colors.white.withOpacity(0.12), width: 1.5),
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.5),
            blurRadius: 20,
            offset: const Offset(0, -6),
          ),
        ],
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Row(
                  children: [
                    const Icon(Icons.auto_awesome_rounded,
                        color: Colors.amberAccent, size: 20),
                    const SizedBox(width: 8),
                    Text(
                      frameName,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
                const SizedBox(height: 4),
                Text(
                  "Sesi ini terdiri dari $slotCount kali jepretan foto.",
                  style: TextStyle(
                    color: Colors.white.withOpacity(0.65),
                    fontSize: 14,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 24),
          SizedBox(
            height: 60,
            child: ElevatedButton.icon(
              style: ElevatedButton.styleFrom(
                backgroundColor: primary,
                foregroundColor: Colors.white,
                elevation: 10,
                shadowColor: primary.withOpacity(0.6),
                padding:
                    const EdgeInsets.symmetric(horizontal: 36, vertical: 14),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(18),
                ),
              ),
              onPressed: () => _proceedWithFrame(frame),
              icon: const Icon(Icons.camera_alt_rounded, size: 26),
              label: const Text(
                "MULAI SESI FOTO",
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w900,
                  letterSpacing: 1.2,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
