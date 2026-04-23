import 'package:geolocator/geolocator.dart';

import '../localization/locale_text.dart';
import '../network/network_exceptions.dart';

class DeviceLocation {
  const DeviceLocation({
    required this.latitude,
    required this.longitude,
    required this.accuracy,
    this.speedKmh,
  });

  final double latitude;
  final double longitude;
  final double accuracy;
  final double? speedKmh;
}

class DeviceLocationService {
  Future<DeviceLocation> getCurrentLocation() async {
    final serviceEnabled = await Geolocator.isLocationServiceEnabled();
    if (!serviceEnabled) {
      throw ApiException(
        localeText(
          ar: 'خدمة الموقع (GPS) غير مفعلة في الهاتف.',
          en: 'Location services (GPS) are disabled on this device.',
        ),
      );
    }

    var permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
    }

    if (permission == LocationPermission.denied) {
      throw ApiException(
        localeText(
          ar: 'تم رفض إذن الموقع. يرجى السماح بالوصول للموقع.',
          en: 'Location permission denied. Please allow location access.',
        ),
      );
    }

    if (permission == LocationPermission.deniedForever) {
      throw ApiException(
        localeText(
          ar: 'إذن الموقع مرفوض بشكل دائم. فعّله من إعدادات الهاتف.',
          en: 'Location permission is permanently denied. Enable it in settings.',
        ),
      );
    }

    final position = await Geolocator.getCurrentPosition(
      locationSettings: const LocationSettings(accuracy: LocationAccuracy.best),
    );

    final speedMps = position.speed.isFinite ? position.speed : 0.0;
    final speedKmh = speedMps > 0 ? speedMps * 3.6 : null;

    return DeviceLocation(
      latitude: position.latitude,
      longitude: position.longitude,
      accuracy: position.accuracy,
      speedKmh: speedKmh,
    );
  }
}
