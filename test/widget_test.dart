import 'dart:ui' show PointerDeviceKind;

import 'package:flutter/material.dart';
import 'package:photobox_pro/viewmodels/capture_viewmodel.dart';
import 'package:photobox_pro/services/storage_services.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:photobox_pro/services/socket_services.dart';
import 'package:photobox_pro/views/welcome_screen.dart';
import 'package:photobox_pro/views/qr_result_screen.dart';
import 'package:provider/provider.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:photobox_pro/main.dart';

void main() {
  test('scroll behavior accepts kiosk pointer devices', () {
    const behavior = PhotoboxScrollBehavior();

    expect(behavior.dragDevices, contains(PointerDeviceKind.touch));
    expect(behavior.dragDevices, contains(PointerDeviceKind.stylus));
    expect(behavior.dragDevices, contains(PointerDeviceKind.mouse));
  });

  testWidgets('startup recovers from a late API, timeout and camera delay',
      (tester) async {
    dotenv.testLoad(fileInput: 'BOX_ID=box-a');
    final socket = _CaptureSocket()..connected = false;
    await tester.binding.setSurfaceSize(const Size(1366, 768));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    await tester.pumpWidget(Provider<SocketService>.value(
      value: socket,
      child: const MaterialApp(home: WelcomeScreen()),
    ));
    expect(find.textContaining('Menunggu API'), findsOneWidget);
    expect(socket.sent, isEmpty);
    socket.connected = true;
    socket.handlers['connect']!(null);
    final old = socket.sent['preflight-check']['requestId'];
    await tester.pump(const Duration(seconds: 8));
    expect(find.text('PERIKSA ULANG'), findsOneWidget);
    await tester.pump(const Duration(seconds: 5));
    final respond = socket.handlers['preflight-result']!;
    respond({'ok': true, 'requestId': old});
    await tester.pump();
    expect(find.text('MEMERIKSA SISTEM...'), findsOneWidget);
    respond({
      'ok': false,
      'checks': {
        'camera': {'ok': false, 'detail': 'Kamera belum siap'}
      }
    });
    await tester.pump();
    expect(find.text('Kamera belum siap'), findsOneWidget);
    await tester.pump(const Duration(seconds: 5));
    respond({'ok': true});
    await tester.pump();
    expect(find.text('SENTUH UNTUK MULAI'), findsOneWidget);
    await tester.pumpWidget(const SizedBox());
    expect(socket.handlers, isEmpty);
  });

  testWidgets('guest can enter and correct a name on the touchscreen',
      (tester) async {
    dotenv.testLoad(fileInput: 'BOX_ID=box-event');
    final socket = _ReadySocket();
    await tester.binding.setSurfaceSize(const Size(1280, 800));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    await tester.pumpWidget(Provider<SocketService>.value(
      value: socket,
      child: const MaterialApp(home: WelcomeScreen()),
    ));
    await tester.pump();
    await tester.tap(find.text('SENTUH UNTUK MULAI'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 350));
    expect(find.text('.com'), findsNothing);
    expect(find.text('@'), findsNothing);
    for (final key in ['A', 'N', 'I']) {
      await tester.tap(find.text(key));
      await tester.pump();
    }
    final field = tester.widget<TextField>(find.byType(TextField));
    expect(field.controller!.text, 'ANI');
    await tester.tap(find.byIcon(Icons.backspace_rounded));
    await tester.pump();
    expect(field.controller!.text, 'AN');
  });

  testWidgets('capture and QR retries keep the session and ignore late replies',
      (tester) async {
    dotenv.testLoad(fileInput: 'BOX_ID=box-event');
    final socket = _CaptureSocket();
    final vm = CaptureViewModel(socket, _Settings());
    await vm.initSession({'name': 'frame', 'slot_count': 1}, 'ANI', '', '');
    final key = socket.sent['start-new-session']['key'];
    vm.startCaptureSequence();
    await tester.pump(const Duration(seconds: 5));
    socket.handlers['photo-error']!({'requestId': 1});
    expect(vm.isCapturing, isFalse);
    expect(vm.error, isNotNull);
    vm.startCaptureSequence();
    await tester.pump(const Duration(seconds: 35));
    expect(vm.isCapturing, isFalse);
    vm.startCaptureSequence();
    await tester.pump(const Duration(seconds: 5));
    expect(socket.sent['take-photo']['key'], key);
    socket.handlers['photo-ready']!(
        {'requestId': 3, 'url': 'https://example.test/photos/ANI/IMG.jpg'});
    vm.acceptPhoto();
    final pending = vm.prepareResult();
    await tester.pump(const Duration(seconds: 46));
    expect(await pending, isNull);
    expect(vm.preparing, isFalse);
    socket.handlers['connect']!(null);
    expect(socket.sent['start-new-session']['key'], key);
    final retry = vm.prepareResult();
    socket.handlers['session-error']!({'requestId': 4});
    socket.handlers['session-results-ready']!({
      'requestId': 5,
      'ok': true,
      'downloadUrl': 'https://example.test/d/ANI',
      'qrCodeDataUrl': 'data:image/png;base64,AA=='
    });
    expect((await retry)?['ok'], isTrue);
    vm.dispose();
    expect(socket.handlers, isEmpty);
  });

  testWidgets('QR result waits for the next guest button', (tester) async {
    dotenv.testLoad(fileInput: 'BOX_ID=box-event');
    await tester.pumpWidget(const MaterialApp(
      home: QRResultScreen(downloadUrl: 'https://example.test/d/guest'),
    ));
    await tester.pump(const Duration(minutes: 2));
    expect(find.byType(QRResultScreen), findsOneWidget);
    expect(find.text('SELESAI (TAMU BERIKUTNYA)'), findsOneWidget);
  });
}

class _ReadySocket extends _CaptureSocket {
  @override
  void emit(String event, [dynamic data]) {
    if (event == 'preflight-check') handlers['preflight-result']!({'ok': true});
  }
}

class _Settings extends StorageService {
  @override
  Future<Map<String, dynamic>> loadSettings() async =>
      {'setting_mirror': false};
}

class _CaptureSocket extends SocketService {
  final sent = <String, dynamic>{};
  final handlers = <String, dynamic Function(dynamic)>{};

  @override
  bool connected = true;
  @override
  void on(String event, dynamic Function(dynamic) handler) =>
      handlers[event] = handler;
  @override
  void off(String event, [dynamic Function(dynamic)? handler]) =>
      handlers.remove(event);
  @override
  void emit(String event, [dynamic data]) => sent[event] = data;
}
