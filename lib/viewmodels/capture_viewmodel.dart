import 'dart:async';
import 'dart:convert';
import 'dart:math';
import 'package:photobox_pro/config/app_config.dart';
import 'package:flutter/foundation.dart';
import 'package:photobox_pro/services/socket_services.dart';
import 'package:photobox_pro/services/storage_services.dart';

/// Top-level function required for compute() — runs in a separate isolate
/// to avoid blocking the UI thread with heavy base64 decoding.
Uint8List _decodeBase64Frame(String data) => base64Decode(data);

class CaptureViewModel extends ChangeNotifier {
  static const int totalSessionDuration = 600;

  final SocketService _socketService;
  final StorageService _storageService;

  final ValueNotifier<Uint8List?> liveView = ValueNotifier(null);

  /// Session countdown timer — ticks every second.
  /// Uses ValueNotifier so only the timer widget rebuilds, not the full screen.
  final ValueNotifier<int> sessionDurationNotifier =
      ValueNotifier(totalSessionDuration);

  /// Capture countdown (5,4,3,2,1) — ticks every second during capture.
  /// Uses ValueNotifier so only the countdown overlay rebuilds.
  final ValueNotifier<int> countdownNotifier = ValueNotifier(0);

  List<String> capturedPhotos = [];

  /// Kept in sync with countdownNotifier for logic checks in Consumer builder.
  int countdown = 0;

  bool isCapturing = false;
  String? tempPreviewPhoto;
  bool isFinalizing = false;
  bool isSessionExpired = false;
  bool isMirror = false;

  final String _key = base64Url.encode(List<int>.generate(16, _randomByte));
  static final _random = Random.secure();
  static int _randomByte(int _) => _random.nextInt(256);
  bool _disposed = false;
  Timer? _captureTimeout;
  int _attempt = 0;
  String? error;
  bool preparing = false;
  Completer<Map?>? _result;

  bool _isProcessingFrame = false;

  Timer? sessionTimer;
  Timer? countdownTimer;

  late Map<String, dynamic> frameConfig;
  late String userName, userWA, userEmail;

  CaptureViewModel(this._socketService, this._storageService);

  /// Backward-compatible getter for code that reads sessionDuration directly.
  int get sessionDuration => sessionDurationNotifier.value;

  Future<void> initSession(
      Map<String, dynamic> frame, String name, String wa, String email) async {
    frameConfig = frame;
    userName = name;
    userWA = wa;
    userEmail = email;

    final settings = await _storageService.loadSettings();
    if (_disposed) return;
    isMirror = settings['setting_mirror'];

    _startSessionTimer();
    _setupCameraListeners();
    _listen('connect', _connect);
    if (_socketService.connected) _connect(null);
  }

  void _connect(dynamic _) {
    if (_disposed || isSessionExpired) return;
    if (!isFinalizing) {
      error = null;
      notifyListeners();
    }
    _socketService
        .emit('start-new-session', {'userName': userName, 'key': _key});
    if (!isFinalizing && !isCapturing) {
      _socketService.emit('set-mirror', isMirror);
      _socketService.emit('start-liveview');
    }
  }

  void _startSessionTimer() {
    sessionTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      final current = sessionDurationNotifier.value;
      if (current <= 1) {
        sessionDurationNotifier.value = 0;
        _expireSession();
        return;
      }
      sessionDurationNotifier.value = current - 1;
      // Only the session timer ValueListenableBuilder rebuilds.
      // The rest of the screen stays untouched.
    });
  }

  void _expireSession() {
    sessionTimer?.cancel();
    countdownTimer?.cancel();
    countdown = 0;
    countdownNotifier.value = 0;
    isCapturing = false;
    isSessionExpired = true;
    _socketService.emit('stop-liveview');
    _captureTimeout?.cancel();
    if (_socketService.connected) _socketService.emit('end-session', _key);
    notifyListeners(); // Full rebuild needed to show expired overlay
  }

  final _listeners = <String, dynamic Function(dynamic)>{};

  void _listen(String event, dynamic Function(dynamic) callback) {
    _listeners[event] = callback;
    _socketService.on(event, callback);
  }

  void _setupCameraListeners() {
    _listen('liveview-frame', (data) async {
      if (_isProcessingFrame ||
          isFinalizing ||
          isSessionExpired ||
          (isCapturing && countdown == 0)) return;
      _isProcessingFrame = true;
      try {
        final bytes = await compute(_decodeBase64Frame, data as String);
        if (!_disposed) liveView.value = bytes;
      } on FormatException {
        // Skip a damaged preview frame.
      } finally {
        _isProcessingFrame = false;
      }
    });

    _listen('photo-ready', (data) {
      if (isFinalizing || isSessionExpired || tempPreviewPhoto != null) return;
      if (data['requestId'] != null &&
          (!isCapturing || data['requestId'] != _attempt)) return;
      final url = Uri.tryParse(data['url']?.toString() ?? '');
      if (url == null || !url.path.startsWith('/photos/')) {
        _captureFailed();
        return;
      }
      countdownTimer?.cancel();
      _captureTimeout?.cancel();
      isCapturing = true;
      countdown = 0;
      countdownNotifier.value = 0;
      error = null;
      tempPreviewPhoto =
          Uri.parse(AppConfig.socketBaseUrl).resolve(url.path).toString();
      notifyListeners();
    });
    _listen('photo-error', (data) {
      if (data['requestId'] == _attempt) _captureFailed();
    });
    _listen('session-results-ready', (data) {
      if (data['requestId'] == _attempt) _finishRequest(data);
    });
    _listen('session-error', (data) {
      if (data['requestId'] == _attempt) _finishRequest(null);
    });
    _listen('disconnect', (_) {
      _finishRequest(null);
      _captureFailed();
      liveView.value = null;
    });
  }

  void _captureFailed() {
    if (!isCapturing || tempPreviewPhoto != null) return;
    countdownTimer?.cancel();
    _captureTimeout?.cancel();
    countdown = 0;
    countdownNotifier.value = 0;
    isCapturing = false;
    error = 'Foto belum diterima. Periksa kamera lalu tekan tombol foto lagi.';
    if (_socketService.connected) _socketService.emit('start-liveview');
    notifyListeners();
  }

  void startCaptureSequence() {
    if (capturedPhotos.length >= frameConfig['slot_count'] ||
        isCapturing ||
        isFinalizing ||
        isSessionExpired) return;
    if (!_socketService.connected) {
      error = 'Koneksi terputus. Tunggu hingga kamera tersambung kembali.';
      notifyListeners();
      return;
    }
    _attempt++;
    error = null;
    isCapturing = true;
    countdown = 5;
    countdownNotifier.value = 5;
    notifyListeners(); // Needed: shows countdown overlay, hides shutter button

    countdownTimer?.cancel();
    countdownTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (countdown > 1) {
        countdown--;
        countdownNotifier.value = countdown;
        // Only the countdown ValueListenableBuilder rebuilds the number display.
      } else {
        timer.cancel();
        countdownTimer = null;
        countdown = 0;
        countdownNotifier.value = 0;
        _socketService.emit('stop-liveview');
        _captureTimeout = Timer(const Duration(seconds: 30), _captureFailed);
        _socketService.emit('take-photo', {'key': _key, 'requestId': _attempt});
        notifyListeners(); // Needed: triggers flash effect (isCapturing && countdown==0)
      }
    });
  }

  void acceptPhoto() {
    if (tempPreviewPhoto != null) {
      capturedPhotos.add(tempPreviewPhoto!);
      tempPreviewPhoto = null;
      isCapturing = false;
      notifyListeners();
      if (capturedPhotos.length != frameConfig['slot_count']) {
        _socketService.emit('start-liveview');
      }
    }
  }

  void retakePhoto() {
    tempPreviewPhoto = null;
    isCapturing = false;
    notifyListeners();
    _socketService.emit('start-liveview');
  }

  void removePhoto(int index) {
    capturedPhotos.removeAt(index);
    notifyListeners();
    if (!isSessionExpired && !isFinalizing) {
      _socketService.emit('start-liveview');
    }
  }

  void swapPhotos(int oldIndex, int newIndex) {
    if (oldIndex < 0 ||
        oldIndex >= capturedPhotos.length ||
        newIndex < 0 ||
        newIndex >= capturedPhotos.length ||
        oldIndex == newIndex) {
      return;
    }
    final temp = capturedPhotos[oldIndex];
    capturedPhotos[oldIndex] = capturedPhotos[newIndex];
    capturedPhotos[newIndex] = temp;
    notifyListeners();
  }

  void _finishRequest(Map? result) {
    final pending = _result;
    _result = null;
    pending?.complete(result);
  }

  Future<Map?> prepareResult() async {
    if (preparing ||
        isCapturing ||
        isSessionExpired ||
        capturedPhotos.isEmpty) {
      return null;
    }
    sessionTimer?.cancel();
    isFinalizing = true;
    preparing = true;
    error = null;
    notifyListeners();
    Map? result;
    if (_socketService.connected) {
      final pending = Completer<Map?>();
      _result = pending;
      _socketService.emit('stop-liveview');
      _socketService.emit('send-results', {
        'key': _key,
        'requestId': ++_attempt,
        'photos': List.of(capturedPhotos),
        'frameName': frameConfig['name'],
        'generateGif': true,
      });
      result = await pending.future
          .timeout(const Duration(seconds: 45), onTimeout: () => null);
      _result = null;
    }
    if (_disposed) return null;
    if (result?['ok'] == true &&
        result?['downloadUrl'] is String &&
        result?['qrCodeDataUrl'] is String) return result;
    preparing = false;
    error = 'QR belum tersedia. Periksa koneksi lalu coba lagi.';
    notifyListeners();
    return null;
  }

  @override
  void dispose() {
    _disposed = true;
    _finishRequest(null);
    _captureTimeout?.cancel();
    sessionTimer?.cancel();
    countdownTimer?.cancel();
    _listeners.forEach(_socketService.off);
    if (_socketService.connected) _socketService.emit('end-session', _key);
    liveView.dispose();
    sessionDurationNotifier.dispose();
    countdownNotifier.dispose();
    super.dispose();
  }
}
