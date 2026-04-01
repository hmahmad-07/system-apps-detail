import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

class AppInfoService {
  static const _channel = MethodChannel('app_info_channel');

  static Future<Map<String, dynamic>?> getAppAdditionalInfo(
      String packageName) async {
    try {
      final appInfo = await _channel.invokeMethod<Map<dynamic, dynamic>>(
          'getAppAdditionalInfo', packageName);
      return appInfo?.map((key, value) => MapEntry(key as String, value));
    } catch (e) {
      debugPrint('Error fetching app info: $e');
      return null;
    }
  }
}
