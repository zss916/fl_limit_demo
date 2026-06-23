import 'dart:io';

import 'package:device_info_plus/device_info_plus.dart';
import 'package:system_info2/system_info2.dart';

enum DevicePerformance { high, medium, low }

class DevicePerformanceService {
  static final DevicePerformanceService _instance =
      DevicePerformanceService._internal();
  factory DevicePerformanceService() => _instance;
  DevicePerformanceService._internal();

  DevicePerformance _performance = DevicePerformance.medium;

  DevicePerformance get performance => _performance;

  bool get isHighPerformance => _performance == DevicePerformance.high;
  bool get isMediumPerformance => _performance == DevicePerformance.medium;
  bool get isLowPerformance => _performance == DevicePerformance.low;

  Future<void> initialize() async {
    _performance = await _detectPerformance();
  }

  Future<DevicePerformance> _detectPerformance() async {
    try {
      if (Platform.isAndroid) {
        return await _detectAndroidPerformance();
      } else if (Platform.isIOS) {
        return await _detectIOSPerformance();
      }
      return DevicePerformance.medium;
    } catch (_) {
      return DevicePerformance.medium;
    }
  }

  Future<DevicePerformance> _detectAndroidPerformance() async {
    final androidInfo = await DeviceInfoPlugin().androidInfo;
    //final totalRam = androidInfo.totalPhysicalMemory ?? 0;
    final totalRam = SysInfo.getTotalPhysicalMemory();

    final cores = androidInfo.supported64BitAbis.length;

    if (totalRam >= 6 * 1024 * 1024 * 1024 && cores >= 8) {
      return DevicePerformance.high;
    } else if (totalRam >= 3 * 1024 * 1024 * 1024 && cores >= 4) {
      return DevicePerformance.medium;
    } else {
      return DevicePerformance.low;
    }
  }

  Future<DevicePerformance> _detectIOSPerformance() async {
    final iosInfo = await DeviceInfoPlugin().iosInfo;
    final model = iosInfo.model.toLowerCase();

    final highEndModels = [
      'iphone14',
      'iphone15',
      'iphone16',
      'iphone12',
      'iphone13',
      'iphone14pro',
      'iphone15pro',
      'iphone16pro',
      'iphone11pro',
      'iphone12promax',
      'iphone13promax',
      'iphone14promax',
      'iphone15promax',
      'iphone16promax',
      'ipadpro',
    ];

    final lowEndModels = [
      'iphone6',
      'iphone7',
      'iphone8',
      'iphone5',
      'iphone4',
      'iphone se',
      'iphone se2',
      'ipadmini1',
      'ipadmini2',
      'ipadmini3',
      'ipadmini4',
      'ipadmini5',
      'ipadmini6',
    ];

    if (highEndModels.any((m) => model.contains(m))) {
      return DevicePerformance.high;
    } else if (lowEndModels.any((m) => model.contains(m))) {
      return DevicePerformance.low;
    } else {
      return DevicePerformance.medium;
    }
  }

  int getImageCacheSize() {
    switch (_performance) {
      case DevicePerformance.high:
        return 100 * 1024 * 1024;
      case DevicePerformance.medium:
        return 50 * 1024 * 1024;
      case DevicePerformance.low:
        return 25 * 1024 * 1024;
    }
  }

  int getMaxConcurrentLoads() {
    switch (_performance) {
      case DevicePerformance.high:
        return 8;
      case DevicePerformance.medium:
        return 6;
      case DevicePerformance.low:
        return 4;
    }
  }

  Duration getImageCacheExpireTime() {
    switch (_performance) {
      case DevicePerformance.high:
        return const Duration(days: 14);
      case DevicePerformance.medium:
        return const Duration(days: 7);
      case DevicePerformance.low:
        return const Duration(days: 3);
    }
  }

  int getListViewCacheExtent() {
    switch (_performance) {
      case DevicePerformance.high:
        return 500;
      case DevicePerformance.medium:
        return 300;
      case DevicePerformance.low:
        return 200;
    }
  }

  bool shouldUseComplexAnimations() {
    return _performance != DevicePerformance.low;
  }

  bool shouldUseBlurEffects() {
    return _performance == DevicePerformance.high;
  }

  bool shouldUseShadows() {
    return _performance != DevicePerformance.low;
  }

  double getAnimationDurationMultiplier() {
    switch (_performance) {
      case DevicePerformance.high:
        return 1.0;
      case DevicePerformance.medium:
        return 1.2;
      case DevicePerformance.low:
        return 1.5;
    }
  }

  int getMaxImageResolution() {
    switch (_performance) {
      case DevicePerformance.high:
        return 1920;
      case DevicePerformance.medium:
        return 1280;
      case DevicePerformance.low:
        return 800;
    }
  }
}
