import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/weather.dart';
import '../models/forecast.dart';

class WeatherService {
  static const String _apiKey = 'dca86b56daa76dc3d26cc49e8a1aed98';
  static const String _baseUrl = 'https://api.openweathermap.org/data/2.5';

  Future<Weather> getCurrentWeather(String city) async {
    final url = '$_baseUrl/weather?q=$city&appid=$_apiKey&units=metric';
    final response = await http.get(Uri.parse(url));

    if (response.statusCode == 200) {
      return Weather.fromJson(json.decode(response.body));
    } else if (response.statusCode == 401) {
      throw Exception(
        'Invalid API key. Please check your OpenWeatherMap API key',
      );
    } else {
      throw Exception('Failed to load weather data: ${response.statusCode}');
    }
  }

  Future<Weather> getCurrentWeatherByLocation(double lat, double lon) async {
    final url =
        '$_baseUrl/weather?lat=$lat&lon=$lon&appid=$_apiKey&units=metric';
    final response = await http.get(Uri.parse(url));

    if (response.statusCode == 200) {
      return Weather.fromJson(json.decode(response.body));
    } else if (response.statusCode == 401) {
      throw Exception(
        'Invalid API key. Please check your OpenWeatherMap API key',
      );
    } else {
      throw Exception('Failed to load weather data: ${response.statusCode}');
    }
  }

  Future<Forecast> getForecast(String city) async {
    final url = '$_baseUrl/forecast?q=$city&appid=$_apiKey&units=metric';
    final response = await http.get(Uri.parse(url));

    if (response.statusCode == 200) {
      return Forecast.fromJson(json.decode(response.body));
    } else if (response.statusCode == 401) {
      throw Exception(
        'Invalid API key. Please check your OpenWeatherMap API key',
      );
    } else {
      throw Exception('Failed to load forecast data: ${response.statusCode}');
    }
  }
}
