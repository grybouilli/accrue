import 'package:flutter/services.dart';

enum MicStatus { granted, denied, permanentlyDenied }

class MicPermission {
  static const _channel = MethodChannel('accrue/mic_permission');

  static MicStatus _parse(String? s) => switch (s) {
    'granted' => MicStatus.granted,
    'permanentlyDenied' => MicStatus.permanentlyDenied,
    _ => MicStatus.denied,
  };

  static Future<MicStatus> status() async =>
      _parse(await _channel.invokeMethod<String>('status'));

  static Future<MicStatus> request() async =>
      _parse(await _channel.invokeMethod<String>('request'));

  static Future<void> openSettings() => _channel.invokeMethod('openSettings');
}
