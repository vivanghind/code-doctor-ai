import 'package:device_info_plus/device_info_plus.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';

class DeviceInfo {
  static final DeviceInfoPlugin _deviceInfoPlugin = DeviceInfoPlugin();

  static Future<String> getDeviceId() async {
    try {
      if (GetPlatform.isAndroid) {
        // Fetch Android Device ID
        AndroidDeviceInfo androidInfo = await _deviceInfoPlugin.androidInfo;
        return androidInfo.id ?? 'Unknown Android ID';
      } else if (GetPlatform.isIOS) {
        // Fetch iOS Device ID (UUID)
        IosDeviceInfo iosInfo = await _deviceInfoPlugin.iosInfo;
        return iosInfo.identifierForVendor ?? 'Unknown iOS ID';
      }
    } on PlatformException {
      return 'Failed to get device info';
    }
    return 'Unknown Device ID';
  }
}
