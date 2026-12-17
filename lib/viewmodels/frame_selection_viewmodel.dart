import 'dart:async';

import 'package:flutter/material.dart';
import 'package:photobox_pro/services/socket_services.dart';

class FrameSelectionViewModel extends ChangeNotifier {
  final SocketService _socketService;

  List<Map<String, dynamic>> frames = [];
  bool isLoading = true;
  String? error;
  Timer? _timeout;
  bool _disposed = false;

  FrameSelectionViewModel(this._socketService) {
    _socketService.on('frames-list', _onFrames);
    fetchFrames();
  }

  void fetchFrames() {
    _timeout?.cancel();
    isLoading = true;
    error = null;
    notifyListeners();
    _socketService.emit('get-frames');
    _timeout = Timer(const Duration(seconds: 10), () {
      if (_disposed) return;
      isLoading = false;
      error = 'Tidak dapat memuat frame. Periksa koneksi API lalu coba lagi.';
      notifyListeners();
    });
  }

  void _onFrames(dynamic data) {
    if (_disposed) return;
    _timeout?.cancel();
    try {
      frames = (data as List)
          .map((item) => Map<String, dynamic>.from(item as Map))
          .where((frame) =>
              frame['asset_path'] is String && frame['asset_path'].isNotEmpty)
          .toList();
      error = null;
    } catch (_) {
      frames = [];
      error = 'Data frame tidak dapat dibaca. Coba lagi.';
    }
    isLoading = false;
    notifyListeners();
  }

  @override
  void dispose() {
    _disposed = true;
    _timeout?.cancel();
    _socketService.socket.off('frames-list', _onFrames);
    super.dispose();
  }
}
