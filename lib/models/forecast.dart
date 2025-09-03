class Forecast {
  final List<DailyForecast> daily;

  Forecast({required this.daily});

  factory Forecast.fromJson(Map<String, dynamic> json) {
    List<DailyForecast> dailyList = [];
    for (var item in json['list']) {
      // Group by date
      DateTime date = DateTime.fromMillisecondsSinceEpoch(item['dt'] * 1000);
      String dateStr = date.toIso8601String().substring(0, 10);
      if (dailyList.isEmpty || dailyList.last.date != dateStr) {
        dailyList.add(DailyForecast.fromJson(item, dateStr));
      }
    }
    return Forecast(daily: dailyList.take(5).toList()); // Take 5 days
  }
}

class DailyForecast {
  final String date;
  final double tempMax;
  final double tempMin;
  final String description;
  final String icon;
  final bool willRain;

  DailyForecast({
    required this.date,
    required this.tempMax,
    required this.tempMin,
    required this.description,
    required this.icon,
    required this.willRain,
  });

  factory DailyForecast.fromJson(Map<String, dynamic> json, String date) {
    return DailyForecast(
      date: date,
      tempMax: json['main']['temp_max'].toDouble(),
      tempMin: json['main']['temp_min'].toDouble(),
      description: json['weather'][0]['description'],
      icon: json['weather'][0]['icon'],
      willRain: json['weather'][0]['main'].toLowerCase().contains('rain'),
    );
  }
}
