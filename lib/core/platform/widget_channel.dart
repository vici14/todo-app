import 'package:flutter/services.dart';

class WidgetBridge {
  static const MethodChannel _channel =
      MethodChannel('com.example.todoapp/widget');

  Future<void> refreshWidget() async {
    try {
      await _channel.invokeMethod('refreshWidget');
    } on PlatformException {
      // Widget refresh failed - widget might not be added
    }
  }

  Future<void> writeData(String key, String value) async {
    try {
      await _channel.invokeMethod('writeData', {
        'key': key,
        'value': value,
      });
    } on PlatformException {
      // Data write failed
    }
  }
}
