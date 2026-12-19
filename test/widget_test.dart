import 'dart:ui' show PointerDeviceKind;

import 'package:flutter/material.dart';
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

class _ReadySocket extends SocketService {
  dynamic Function(dynamic)? onReady;

  @override
  void once(String event, dynamic Function(dynamic) handler) =>
      onReady = handler;

  @override
  void emit(String event, [dynamic data]) {
    if (event == 'preflight-check') onReady?.call({'ok': true});
  }
}
