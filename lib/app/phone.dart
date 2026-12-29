import 'package:flutter/services.dart';

/// The few things only the phone itself can do.
abstract final class Phone {
  static const _channel = MethodChannel('mesh/phone');

  static Future<Map<String, Object?>> info() async {
    try {
      return await _channel.invokeMapMethod<String, Object?>('info') ??
          const {};
    } on MissingPluginException {
      return const {};
    }
  }

  /// Android only: true once after a screen was created.
  static Future<bool> isNewScreen() async {
    try {
      return await _channel.invokeMethod<bool>('isNewScreen') ?? false;
    } on MissingPluginException {
      return false;
    }
  }

  /// Whether the app may use the camera. With [ask] the user is asked if that
  /// is still open.
  static Future<bool> camera({required bool ask}) async {
    try {
      return await _channel.invokeMethod<bool>('camera', ask) ?? false;
    } on MissingPluginException {
      return false;
    }
  }

  /// Android only: the permanent notification. Returns the reason if refused.
  static Future<String?> keepAlive({required bool on}) async {
    try {
      return await _channel.invokeMethod<String>('keepAlive', on);
    } on MissingPluginException {
      return null;
    }
  }
}
