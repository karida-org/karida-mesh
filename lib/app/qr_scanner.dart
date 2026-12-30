import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';
import 'package:qr_code_scanner_plus/qr_code_scanner_plus.dart';

import '../l10n/app_localizations.dart';
import '../theme/mesh_theme.dart';
import 'phone.dart';

/// The camera, reading QR codes. [found] can be called many times with the
/// same text. The camera view is only there while the camera is allowed.
class QrScanner extends StatefulWidget {
  const QrScanner(this.found, {super.key});
  final ValueChanged<String> found;

  @override
  State<QrScanner> createState() => _QrScannerState();
}

class _QrScannerState extends State<QrScanner> {
  late final AppLifecycleListener _life;

  /// Null until the phone or the user has answered.
  bool? _allowed;

  /// Nobody could see the app since the last look at the camera.
  bool _away = false;

  @override
  void initState() {
    super.initState();
    _life = AppLifecycleListener(onStateChange: _onLife);
    unawaited(_check(ask: true));
  }

  @override
  void dispose() {
    _life.dispose();
    super.dispose();
  }

  void _onLife(AppLifecycleState s) {
    switch (s) {
      case AppLifecycleState.inactive: // For example a question of the phone.
        break;
      // With a new screen, "resumed" can come right after "detached".
      case AppLifecycleState.resumed:
        if (!_away) return;
        _away = false;
        unawaited(_comeBack());
      default:
        _away = true;
    }
  }

  /// Android may have closed the screen in the meantime, and the old camera
  /// view belongs to that one. So every return gets a new view, but only after
  /// the old one is gone: two at once take the camera away from each other.
  Future<void> _comeBack() async {
    setState(() => _allowed = null);
    await WidgetsBinding.instance.endOfFrame;
    if (mounted) await _check(ask: false);
  }

  Future<void> _check({required bool ask}) async {
    final allowed = await Phone.camera(ask: ask);
    if (mounted) setState(() => _allowed = allowed);
  }

  @override
  Widget build(BuildContext context) {
    final t = L10n.of(context);
    return switch (_allowed) {
      null => ColoredBox(color: MeshColors.of(context).skyTint),
      false => _refused(t),
      true => QRView(
        key: const ValueKey('camera'),
        formatsAllowed: const [BarcodeFormat.qrcode],
        cameraErrorMessage: t.noCamera,
        cameraRetryLabel: t.tryAgain,
        // The package closes the stream together with the view.
        onQRViewCreated: (c) => c.scannedDataStream.listen((code) {
          if (code.code case final text? when mounted) widget.found(text);
        }),
      ),
    };
  }

  Widget _refused(L10n t) => ColoredBox(
    color: MeshColors.of(context).skyTint,
    child: Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Flexible(
              child: SingleChildScrollView(
                child: Text(t.cameraRefused, textAlign: TextAlign.center),
              ),
            ),
            // An iPhone asks only once. Android can ask again.
            if (defaultTargetPlatform == TargetPlatform.iOS)
              TextButton(
                onPressed: Phone.openSettings,
                child: Text(t.openSettings),
              )
            else
              TextButton(
                onPressed: () => _check(ask: true),
                child: Text(t.tryAgain),
              ),
          ],
        ),
      ),
    ),
  );
}
