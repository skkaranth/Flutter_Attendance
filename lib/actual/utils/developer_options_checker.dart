import 'package:flutter/services.dart';

class DeveloperOptionsChecker {
  static const platform = MethodChannel('com.example.devoptions/check');

  static Future<bool> isDeveloperOptionsEnabled() async {
    try {
      final result = await platform.invokeMethod('isDeveloperOptionsEnabled');
      return result ?? false;
    } on PlatformException {
      return false;
    }
  }
}
