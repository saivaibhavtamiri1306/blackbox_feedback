import 'dart:io';
import 'dart:ui';

import 'package:device_info_plus/device_info_plus.dart';

class DeviceInfoService {
  final DeviceInfoPlugin _plugin = DeviceInfoPlugin();

  Future<String> getDeviceSummary() async {
    final views = PlatformDispatcher.instance.views;
    final resolution = views.isNotEmpty
        ? '${views.first.physicalSize.width.toInt()}x${views.first.physicalSize.height.toInt()}'
        : 'Unknown';

    if (Platform.isAndroid) {
      final info = await _plugin.androidInfo;
      final type = info.isPhysicalDevice ? 'Physical' : 'Emulator';
      return '${info.manufacturer.toUpperCase()} ${info.model} | '
          'Android ${info.version.release} (SDK ${info.version.sdkInt}) | '
          '$resolution ($type)';
    } else if (Platform.isIOS) {
      final info = await _plugin.iosInfo;
      final type = info.isPhysicalDevice ? 'Physical' : 'Simulator';
      return 'Apple ${info.utsname.machine} | '
          'iOS ${info.systemVersion} | $resolution ($type)';
    }
    return '${Platform.operatingSystem.toUpperCase()} | $resolution';
  }
}
