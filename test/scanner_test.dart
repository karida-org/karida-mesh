import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:karida_mesh/app/qr_scanner.dart';
import 'package:karida_mesh/l10n/app_localizations.dart';
import 'package:karida_mesh/theme/mesh_theme.dart';
import 'package:material_ui/material_ui.dart';
import 'package:qr_code_scanner_plus/qr_code_scanner_plus.dart';

void main() {
  final messenger =
      TestWidgetsFlutterBinding.ensureInitialized().defaultBinaryMessenger;
  late bool allowed;
  late List<Object?> asked;
  late List<int> views;
  late List<String> found;

  MethodChannel view(int id) =>
      MethodChannel('net.touchcapture.qr.flutterqrplus/qrview_$id');

  setUp(() {
    asked = [];
    views = [];
    found = [];
    messenger.setMockMethodCallHandler(const MethodChannel('mesh/phone'), (
      call,
    ) async {
      asked.add(call.arguments);
      return allowed;
    });
    messenger.setMockMethodCallHandler(SystemChannels.platform_views, (
      call,
    ) async {
      if (call.method != 'create') return null;
      final id = (call.arguments as Map)['id'] as int;
      views.add(id);
      messenger.setMockMethodCallHandler(view(id), (_) async => null);
      return id;
    });
  });

  Future<void> open(WidgetTester t) async {
    await t.pumpWidget(
      MaterialApp(
        theme: MeshTheme.light,
        localizationsDelegates: L10n.localizationsDelegates,
        supportedLocales: L10n.supportedLocales,
        home: QrScanner(found.add),
      ),
    );
    await t.pumpAndSettle();
  }

  /// What the phone reports.
  Future<void> report(int id, String method, Object? arguments) =>
      messenger.handlePlatformMessage(
        view(id).name,
        const StandardMethodCodec().encodeMethodCall(
          MethodCall(method, arguments),
        ),
        (_) {},
      );

  void leaveAndReturn(WidgetTester t) {
    for (final s in [
      AppLifecycleState.inactive,
      AppLifecycleState.hidden,
      AppLifecycleState.paused,
      AppLifecycleState.hidden,
      AppLifecycleState.inactive,
      AppLifecycleState.resumed,
    ]) {
      t.binding.handleAppLifecycleStateChanged(s);
    }
  }

  testWidgets('reads a code', (t) async {
    allowed = true;
    await open(t);
    expect(asked, [true]);
    await report(views.single, 'onRecognizeQR', {
      'code': 'hello',
      'type': 'QR_CODE',
    });
    await t.pump();
    expect(found, ['hello']);
  });

  testWidgets('refused: no camera view, and asks only when wanted', (t) async {
    allowed = false;
    await open(t);
    expect(find.textContaining('may not use the camera'), findsOneWidget);
    expect(find.byType(QRView), findsNothing);
    leaveAndReturn(t);
    await t.pumpAndSettle();
    expect(asked, [true, false]);
    allowed = true;
    await t.tap(find.text('Try again'));
    await t.pumpAndSettle();
    expect(asked, [true, false, true]);
    expect(find.byType(QRView), findsOneWidget);
  });

  testWidgets('a new camera view after coming back', (t) async {
    allowed = true;
    await open(t);
    leaveAndReturn(t);
    await t.pumpAndSettle();
    expect(views, hasLength(2));
    await report(views.last, 'onRecognizeQR', {
      'code': 'again',
      'type': 'QR_CODE',
    });
    await t.pump();
    expect(found, ['again']);
  });

  testWidgets('no camera', (t) async {
    allowed = true;
    await open(t);
    await report(views.single, 'onCameraError', 'broken');
    await t.pump();
    expect(
      find.text('The camera is not available. You can paste the link instead.'),
      findsOneWidget,
    );
    expect(find.text('Try again'), findsOneWidget);
  });
}
