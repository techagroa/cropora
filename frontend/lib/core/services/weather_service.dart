import 'dart:async';
import 'dart:convert';

import 'package:geolocator/geolocator.dart';
import 'package:http/http.dart' as http;

enum WeatherBackdropType {
  clearDay,
  partlyCloudy,
  cloudy,
  rainy,
  stormy,
  night,
}

class LiveWeatherData {
  const LiveWeatherData({
    required this.locationLabel,
    required this.regionLabel,
    required this.temperatureC,
    required this.feelsLikeC,
    required this.conditionText,
    required this.isDay,
    required this.weatherCode,
  });

  final String locationLabel;
  final String regionLabel;
  final double temperatureC;
  final double feelsLikeC;
  final String conditionText;
  final bool isDay;
  final int weatherCode;

  WeatherBackdropType get backdropType {
    if (weatherCode >= 95) return WeatherBackdropType.stormy;
    if ((weatherCode >= 51 && weatherCode <= 67) ||
        (weatherCode >= 80 && weatherCode <= 82)) {
      return WeatherBackdropType.rainy;
    }
    if (!isDay) return WeatherBackdropType.night;
    if (weatherCode == 0 || weatherCode == 1) {
      return WeatherBackdropType.clearDay;
    }
    if (weatherCode == 2) return WeatherBackdropType.partlyCloudy;
    return WeatherBackdropType.cloudy;
  }
}

class WeatherService {
  WeatherService({http.Client? client})
    : _client = client ?? http.Client(),
      _ownsClient = client == null;

  final http.Client _client;
  final bool _ownsClient;

  Future<LiveWeatherData> fetchCurrentWeather() async {
    final serviceEnabled = await Geolocator.isLocationServiceEnabled();
    if (!serviceEnabled) {
      throw StateError('Location services are disabled.');
    }

    var permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
    }
    if (permission == LocationPermission.denied ||
        permission == LocationPermission.deniedForever) {
      throw StateError('Location permission is not granted.');
    }

    final pos = await Geolocator.getCurrentPosition(
      locationSettings: const LocationSettings(
        accuracy: LocationAccuracy.medium,
        timeLimit: Duration(seconds: 10),
      ),
    );

    final place = await _reverseGeocode(pos.latitude, pos.longitude);
    final uri = Uri.parse(
      'https://api.open-meteo.com/v1/forecast'
      '?latitude=${pos.latitude}&longitude=${pos.longitude}'
      '&current=temperature_2m,apparent_temperature,weather_code,is_day'
      '&timezone=auto',
    );

    final response = await _client
        .get(uri)
        .timeout(const Duration(seconds: 12));
    if (response.statusCode < 200 || response.statusCode >= 300) {
      throw http.ClientException(
        'Weather request failed (${response.statusCode}).',
      );
    }

    final decoded = jsonDecode(response.body);
    if (decoded is! Map<String, dynamic> || decoded['current'] is! Map) {
      throw const FormatException('Invalid weather response format.');
    }

    final current = Map<String, dynamic>.from(decoded['current'] as Map);
    final rawTemp = current['temperature_2m'];
    final rawFeels = current['apparent_temperature'];
    final rawCode = current['weather_code'];
    final rawIsDay = current['is_day'];

    if (rawTemp is! num || rawFeels is! num || rawCode is! num) {
      throw const FormatException('Missing live weather fields.');
    }

    final code = rawCode.toInt();
    final isDay = (rawIsDay is num ? rawIsDay.toInt() : 1) == 1;

    return LiveWeatherData(
      locationLabel: place.$1 ?? 'Current Location',
      regionLabel: place.$2 ?? '',
      temperatureC: rawTemp.toDouble(),
      feelsLikeC: rawFeels.toDouble(),
      conditionText: _describeWeatherCode(code),
      isDay: isDay,
      weatherCode: code,
    );
  }

  Future<(String?, String?)> _reverseGeocode(double lat, double lon) async {
    final uri = Uri.parse(
      'https://nominatim.openstreetmap.org/reverse'
      '?format=jsonv2&lat=$lat&lon=$lon&zoom=10',
    );
    final res = await _client
        .get(uri, headers: {'User-Agent': 'CroporaApp/1.0'})
        .timeout(const Duration(seconds: 8));
    if (res.statusCode < 200 || res.statusCode >= 300) {
      return (null, null);
    }

    final data = jsonDecode(res.body);
    if (data is! Map<String, dynamic>) return (null, null);
    final addr = data['address'];
    if (addr is! Map<String, dynamic>) return (null, null);

    final city =
        (addr['city'] ??
                addr['town'] ??
                addr['village'] ??
                addr['municipality'] ??
                addr['county'] ??
                addr['state_district'])
            ?.toString();
    final country = addr['country']?.toString();
    return (city, country);
  }

  String _describeWeatherCode(int code) {
    if (code == 0) return 'Clear Sky';
    if (code == 1) return 'Mainly Clear';
    if (code == 2) return 'Partly Cloudy';
    if (code == 3) return 'Overcast';
    if (code == 45 || code == 48) return 'Foggy';
    if (code >= 51 && code <= 57) return 'Drizzle';
    if (code >= 61 && code <= 67) return 'Rain';
    if (code >= 80 && code <= 82) return 'Rain Showers';
    if (code >= 95) return 'Thunderstorm';
    return 'Conditions Live';
  }

  void dispose() {
    if (_ownsClient) _client.close();
  }
}
