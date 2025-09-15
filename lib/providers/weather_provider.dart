import 'dart:async';
import 'package:flutter/material.dart';
import '../models/weather.dart';
import '../models/forecast.dart';
import '../services/weather_service.dart';
import '../services/preferences_service.dart';
import '../services/notification_service.dart';

class WeatherProvider with ChangeNotifier {
  Weather? _currentWeather;
  Forecast? _forecast;
  bool _isLoading = false;
  String? _error;

  Weather? get currentWeather => _currentWeather;
  Forecast? get forecast => _forecast;
  bool get isLoading => _isLoading;
  String? get error => _error;

  final WeatherService _weatherService = WeatherService();
  final PreferencesService _preferencesService = PreferencesService();

  Future<void> fetchWeather(String city) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      _currentWeather = await _weatherService.getCurrentWeather(city);
      _forecast = await _weatherService.getForecast(city);
      await _checkForRainAlert();
    } catch (e) {
      _error = e.toString();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> fetchWeatherByLocation(double lat, double lon) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      _currentWeather = await _weatherService.getCurrentWeatherByLocation(lat, lon);
      // For forecast by location, we can use the city name from current weather
      if (_currentWeather != null) {
        _forecast = await _weatherService.getForecast(_currentWeather!.cityName);
        await _checkForRainAlert();
      }
    } catch (e) {
      _error = e.toString();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<String> getUnits() async {
    return await _preferencesService.getUnits();
  }

  Future<void> setUnits(String units) async {
    await _preferencesService.setUnits(units);
    notifyListeners();
  }

  Future<void> _checkForRainAlert() async {
    if (_forecast != null && _forecast!.daily.isNotEmpty && _currentWeather != null) {
      // Check if rain is forecasted for tomorrow (index 1 in the daily list)
      if (_forecast!.daily.length > 1 && _forecast!.daily[1].willRain) {
        await NotificationService.sendRainAlert(_currentWeather!.cityName);
      }
    }
  }

  Future<void> _checkRealTimeRain() async {
    if (_currentWeather != null) {
      // Check if it's currently raining
      if (_currentWeather!.description.toLowerCase().contains('rain') ||
          _currentWeather!.description.toLowerCase().contains('drizzle') ||
          _currentWeather!.description.toLowerCase().contains('shower')) {
        await NotificationService.sendRealTimeRainAlert(_currentWeather!.cityName);
      }
    }
  }

  // Method to start real-time rain monitoring
  void startRealTimeRainMonitoring() {
    // Check every 15 minutes for real-time rain
    Timer.periodic(const Duration(minutes: 15), (timer) async {
      if (_currentWeather != null) {
        await _checkRealTimeRain();
      }
    });

    // Refresh current weather data every 30 minutes to keep monitoring accurate
    Timer.periodic(const Duration(minutes: 30), (timer) async {
      if (_currentWeather != null) {
        try {
          // Refresh current weather data
          final refreshedWeather = await _weatherService.getCurrentWeather(_currentWeather!.cityName);
          if (refreshedWeather != null) {
            _currentWeather = refreshedWeather;
            notifyListeners();
            await _checkRealTimeRain();
          }
        } catch (e) {
          print('Error refreshing weather data: $e');
        }
      }
    });
  }

  // Method to clear weather data and return to search screen
  void clearWeather() {
    _currentWeather = null;
    _forecast = null;
    _error = null;
    notifyListeners();
  }
}
