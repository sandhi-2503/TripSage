import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;

// ─────────────────────────────────────────────
//  Weather Data Models
// ─────────────────────────────────────────────

class WeatherData {
  final String city;
  final String country;
  final double tempC;
  final double feelsLikeC;
  final double tempMin;
  final double tempMax;
  final String condition;       // "Clear", "Rain", "Clouds", etc.
  final String description;     // "clear sky", "light rain", etc.
  final int humidity;
  final double windSpeed;       // m/s
  final int windDeg;
  final double visibility;      // km
  final int pressure;           // hPa
  final int cloudiness;         // %
  final DateTime sunrise;
  final DateTime sunset;
  final DateTime lastUpdated;

  const WeatherData({
    required this.city, required this.country,
    required this.tempC, required this.feelsLikeC,
    required this.tempMin, required this.tempMax,
    required this.condition, required this.description,
    required this.humidity, required this.windSpeed,
    required this.windDeg, required this.visibility,
    required this.pressure, required this.cloudiness,
    required this.sunrise, required this.sunset,
    required this.lastUpdated,
  });

  factory WeatherData.fromJson(Map<String, dynamic> j) => WeatherData(
    city: j['name'] ?? '',
    country: (j['sys'] ?? {})['country'] ?? '',
    tempC: ((j['main'] ?? {})['temp'] ?? 0).toDouble(),
    feelsLikeC: ((j['main'] ?? {})['feels_like'] ?? 0).toDouble(),
    tempMin: ((j['main'] ?? {})['temp_min'] ?? 0).toDouble(),
    tempMax: ((j['main'] ?? {})['temp_max'] ?? 0).toDouble(),
    condition: ((j['weather'] as List?)?.firstOrNull ?? {})['main'] ?? 'Clear',
    description: ((j['weather'] as List?)?.firstOrNull ?? {})['description'] ?? '',
    humidity: (j['main'] ?? {})['humidity'] ?? 0,
    windSpeed: ((j['wind'] ?? {})['speed'] ?? 0).toDouble(),
    windDeg: ((j['wind'] ?? {})['deg'] ?? 0) as int,
    visibility: ((j['visibility'] ?? 10000) / 1000).toDouble(),
    pressure: (j['main'] ?? {})['pressure'] ?? 1013,
    cloudiness: (j['clouds'] ?? {})['all'] ?? 0,
    sunrise: DateTime.fromMillisecondsSinceEpoch(((j['sys'] ?? {})['sunrise'] ?? 0) * 1000),
    sunset: DateTime.fromMillisecondsSinceEpoch(((j['sys'] ?? {})['sunset'] ?? 0) * 1000),
    lastUpdated: DateTime.now(),
  );

  String get tempDisplay => '${tempC.round()}°C';
  String get feelsLikeDisplay => '${feelsLikeC.round()}°C';
  String get windDisplay => '${(windSpeed * 3.6).round()} km/h';
  String get windDir {
    const dirs = ['N', 'NE', 'E', 'SE', 'S', 'SW', 'W', 'NW'];
    return dirs[((windDeg + 22) / 45).floor() % 8];
  }
  String get conditionCap =>
      description.isNotEmpty ? description[0].toUpperCase() + description.substring(1) : condition;
  String get updatedText {
    final diff = DateTime.now().difference(lastUpdated);
    if (diff.inMinutes == 0) return 'Just updated';
    return 'Updated ${diff.inMinutes}m ago';
  }
}

class ForecastDay {
  final DateTime date;
  final double tempMax;
  final double tempMin;
  final String condition;
  final String description;
  final int humidity;
  final double windSpeed;
  final double pop; // probability of precipitation

  const ForecastDay({
    required this.date, required this.tempMax, required this.tempMin,
    required this.condition, required this.description,
    required this.humidity, required this.windSpeed, required this.pop,
  });
}

class ForecastData {
  final List<ForecastDay> days;
  final List<HourlyForecast> hourly;
  const ForecastData({required this.days, required this.hourly});
}

class HourlyForecast {
  final DateTime time;
  final double tempC;
  final String condition;
  final double pop;
  const HourlyForecast({required this.time, required this.tempC, required this.condition, required this.pop});
}

// ─────────────────────────────────────────────
//  Weather Service
// ─────────────────────────────────────────────

class WeatherService {
  // ⚠️ Replace with your OpenWeatherMap API key (free at openweathermap.org)
  static const String _apiKey = 'c591055a61f78d8d326924b6966db775';
  static const String _base = 'https://api.openweathermap.org/data/2.5';

  // Cache to avoid repeat API calls
  static final Map<String, _CachedWeather> _cache = {};

  static bool get hasApiKey => _apiKey != 'YOUR_OPENWEATHERMAP_API_KEY' && _apiKey.isNotEmpty;

  static Future<WeatherData?> getCurrentWeather(String city) async {
    if (!hasApiKey) {
      debugPrint('WeatherService: No API key set — using mock data');
      return _mockWeather(city);
    }

    final cacheKey = city.toLowerCase().trim();
    final cached = _cache[cacheKey];
    if (cached != null && DateTime.now().difference(cached.fetchedAt).inMinutes < 15) {
      return cached.weather;
    }

    try {
      final uri = Uri.parse('$_base/weather?q=$city&appid=$_apiKey&units=metric');
      final response = await http.get(uri).timeout(const Duration(seconds: 8));
      if (response.statusCode == 200) {
        final data = WeatherData.fromJson(jsonDecode(response.body));
        _cache[cacheKey] = _CachedWeather(data, DateTime.now());
        return data;
      } else if (response.statusCode == 404) {
        // City not found — try first word of city name
        final firstWord = city.split(',').first.split(' ').first;
        if (firstWord != city) return getCurrentWeather(firstWord);
        return _mockWeather(city);
      }
      debugPrint('Weather API error ${response.statusCode}: ${response.body}');
    } catch (e) {
      debugPrint('Weather fetch error: $e');
    }
    return _mockWeather(city);
  }

  static Future<ForecastData?> getForecast(String city) async {
    if (!hasApiKey) return _mockForecast(city);

    try {
      final uri = Uri.parse('$_base/forecast?q=$city&appid=$_apiKey&units=metric&cnt=40');
      final response = await http.get(uri).timeout(const Duration(seconds: 8));
      if (response.statusCode == 200) {
        final body = jsonDecode(response.body);
        final list = (body['list'] as List<dynamic>);

        // Group by day for 5-day forecast
        final Map<String, List<dynamic>> byDay = {};
        for (final item in list) {
          final dt = DateTime.fromMillisecondsSinceEpoch(item['dt'] * 1000);
          final key = '${dt.year}-${dt.month}-${dt.day}';
          byDay.putIfAbsent(key, () => []).add(item);
        }

        final days = byDay.entries.take(5).map((e) {
          final items = e.value;
          final temps = items.map((i) => (i['main']['temp'] as num).toDouble()).toList();
          final pops = items.map((i) => (i['pop'] as num? ?? 0).toDouble()).toList();
          final cond = items[items.length ~/ 2]['weather'][0]['main'] as String;
          final desc = items[items.length ~/ 2]['weather'][0]['description'] as String;
          return ForecastDay(
            date: DateTime.fromMillisecondsSinceEpoch(items[0]['dt'] * 1000),
            tempMax: temps.reduce((a, b) => a > b ? a : b),
            tempMin: temps.reduce((a, b) => a < b ? a : b),
            condition: cond, description: desc,
            humidity: (items[0]['main']['humidity'] as num).toInt(),
            windSpeed: (items[0]['wind']['speed'] as num).toDouble(),
            pop: pops.reduce((a, b) => a > b ? a : b),
          );
        }).toList();

        final hourly = list.take(8).map((item) => HourlyForecast(
          time: DateTime.fromMillisecondsSinceEpoch(item['dt'] * 1000),
          tempC: (item['main']['temp'] as num).toDouble(),
          condition: item['weather'][0]['main'] as String,
          pop: (item['pop'] as num? ?? 0).toDouble(),
        )).toList();

        return ForecastData(days: days, hourly: hourly);
      }
    } catch (e) {
      debugPrint('Forecast error: $e');
    }
    return _mockForecast(city);
  }

  // ── Mock data when no API key ──────────────────────────────
  static WeatherData _mockWeather(String city) {
    final dest = city.split(',').first.toLowerCase().trim();
    // Season-aware mock data per known destinations
    final mockMap = {
      'goa': _w('Goa', 'IN', 32, 35, 'Clear', 'clear sky', 70, 4.2, 45, 95),
      'goa beaches': _w('Goa', 'IN', 32, 35, 'Clear', 'clear sky', 70, 4.2, 45, 95),
      'jaipur': _w('Jaipur', 'IN', 28, 33, 'Clear', 'sunny', 38, 3.1, 8, 65),
      'jaipur pink city': _w('Jaipur', 'IN', 28, 33, 'Clear', 'sunny', 38, 3.1, 8, 65),
      'kerala': _w('Kochi', 'IN', 27, 29, 'Clouds', 'broken clouds', 82, 5.8, 78, 93),
      'kerala backwaters': _w('Kochi', 'IN', 27, 29, 'Clouds', 'broken clouds', 82, 5.8, 78, 93),
      'varanasi': _w('Varanasi', 'IN', 26, 29, 'Haze', 'haze', 68, 2.5, 10, 89),
      'varanasi ghats': _w('Varanasi', 'IN', 26, 29, 'Haze', 'haze', 68, 2.5, 10, 89),
      'ladakh': _w('Leh', 'IN', 14, 16, 'Clear', 'clear sky', 28, 6.0, 220, 100),
      'leh–ladakh': _w('Leh', 'IN', 14, 16, 'Clear', 'clear sky', 28, 6.0, 220, 100),
      'ooty': _w('Ooty', 'IN', 18, 21, 'Clouds', 'overcast clouds', 76, 3.5, 14, 97),
      'ooty nilgiris': _w('Ooty', 'IN', 18, 21, 'Clouds', 'overcast clouds', 76, 3.5, 14, 97),
      'shimla': _w('Shimla', 'IN', 12, 16, 'Clear', 'clear sky', 52, 4.2, 320, 99),
      'manali': _w('Manali', 'IN', 8, 11, 'Snow', 'light snow', 65, 5.5, 260, 99),
      'darjeeling': _w('Darjeeling', 'IN', 14, 17, 'Clouds', 'scattered clouds', 78, 4.0, 90, 98),
      'kodaikanal': _w('Kodaikanal', 'IN', 17, 20, 'Clouds', 'light rain', 82, 3.2, 180, 97),
      'munnar': _w('Munnar', 'IN', 19, 23, 'Rain', 'moderate rain', 88, 4.5, 180, 98),
      'munnar hills': _w('Munnar', 'IN', 19, 23, 'Rain', 'moderate rain', 88, 4.5, 180, 98),
      'andaman islands': _w('Port Blair', 'IN', 30, 34, 'Clouds', 'few clouds', 78, 7.2, 180, 100),
      'rishikesh': _w('Rishikesh', 'IN', 24, 28, 'Clear', 'clear sky', 55, 3.8, 15, 96),
      'jog falls': _w('Shimoga', 'IN', 28, 31, 'Rain', 'heavy rain', 88, 5.5, 270, 95),
      'mysore palace': _w('Mysore', 'IN', 28, 32, 'Clear', 'clear sky', 60, 3.0, 90, 96),
      'golden temple': _w('Amritsar', 'IN', 22, 27, 'Haze', 'haze', 60, 3.5, 50, 94),
      'mumbai': _w('Mumbai', 'IN', 31, 34, 'Clouds', 'scattered clouds', 74, 5.8, 220, 97),
      'delhi': _w('New Delhi', 'IN', 26, 30, 'Haze', 'haze', 55, 3.2, 310, 95),
      'hyderabad': _w('Hyderabad', 'IN', 30, 34, 'Clear', 'clear sky', 50, 4.0, 180, 95),
      'bangalore': _w('Bangalore', 'IN', 26, 30, 'Clouds', 'scattered clouds', 60, 3.5, 90, 97),
      'paris': _w('Paris', 'FR', 14, 17, 'Clouds', 'overcast clouds', 72, 5.2, 270, 99),
      'london': _w('London', 'GB', 12, 14, 'Rain', 'light rain', 80, 6.1, 230, 100),
      'bali': _w('Bali', 'ID', 28, 31, 'Clouds', 'broken clouds', 75, 4.5, 90, 100),
      'tokyo': _w('Tokyo', 'JP', 16, 19, 'Clear', 'clear sky', 58, 4.2, 110, 100),
      'dubai': _w('Dubai', 'AE', 38, 42, 'Clear', 'clear sky', 35, 5.0, 90, 100),
    };
    return mockMap[dest] ?? _w(city.split(',').first, 'IN', 28, 30, 'Clear', 'clear sky', 60, 4.0, 180, 100);
  }

  static WeatherData _w(String city, String country, double temp, double feelsLike, String cond, String desc, int hum, double wind, int windDeg, double vis) {
    final now = DateTime.now();
    return WeatherData(
      city: city, country: country, tempC: temp, feelsLikeC: feelsLike,
      tempMin: temp - 3, tempMax: temp + 3, condition: cond, description: desc,
      humidity: hum, windSpeed: wind / 3.6, windDeg: windDeg, visibility: vis / 10,
      pressure: 1013, cloudiness: cond == 'Clear' ? 5 : 60,
      sunrise: DateTime(now.year, now.month, now.day, 6, 15),
      sunset: DateTime(now.year, now.month, now.day, 18, 30),
      lastUpdated: now,
    );
  }

  static ForecastData _mockForecast(String city) {
    final base = _mockWeather(city);
    final conditions = ['Clear', 'Clouds', 'Rain', 'Clouds', 'Clear'];
    final descs = ['sunny', 'partly cloudy', 'light rain', 'mostly cloudy', 'clear sky'];
    final days = List.generate(5, (i) => ForecastDay(
      date: DateTime.now().add(Duration(days: i)),
      tempMax: base.tempC + (i.isEven ? 2 : -1),
      tempMin: base.tempC - 4,
      condition: conditions[i % conditions.length],
      description: descs[i % descs.length],
      humidity: base.humidity + (i * 3),
      windSpeed: base.windSpeed,
      pop: i == 2 ? 0.7 : (i == 3 ? 0.4 : 0.1),
    ));
    final hourly = List.generate(8, (i) => HourlyForecast(
      time: DateTime.now().add(Duration(hours: i * 3)),
      tempC: base.tempC + (i < 4 ? i * 0.5 : (7 - i) * 0.5),
      condition: i == 2 || i == 5 ? 'Clouds' : 'Clear',
      pop: i == 2 ? 0.3 : 0.0,
    ));
    return ForecastData(days: days, hourly: hourly);
  }
}

class _CachedWeather {
  final WeatherData weather;
  final DateTime fetchedAt;
  _CachedWeather(this.weather, this.fetchedAt);
}

// ─────────────────────────────────────────────
//  Weather Icons Helper
// ─────────────────────────────────────────────

class WeatherIcon {
  static String emoji(String condition) {
    switch (condition.toLowerCase()) {
      case 'clear': return '☀️';
      case 'clouds': return '⛅';
      case 'rain': return '🌧️';
      case 'drizzle': return '🌦️';
      case 'thunderstorm': return '⛈️';
      case 'snow': return '❄️';
      case 'mist': case 'fog': case 'haze': return '🌫️';
      case 'smoke': case 'dust': case 'sand': return '💨';
      case 'tornado': return '🌪️';
      default: return '🌤️';
    }
  }

  static Color conditionColor(String condition) {
    switch (condition.toLowerCase()) {
      case 'clear': return const Color(0xFFFBBF24);
      case 'clouds': return const Color(0xFF94A3B8);
      case 'rain': case 'drizzle': return const Color(0xFF60A5FA);
      case 'thunderstorm': return const Color(0xFF7C3AED);
      case 'snow': return const Color(0xFFBAE6FD);
      case 'mist': case 'fog': case 'haze': return const Color(0xFF9CA3AF);
      default: return const Color(0xFF009688);
    }
  }

  static List<Color> bgGradient(String condition, bool isDark) {
    if (isDark) {
      switch (condition.toLowerCase()) {
        case 'clear': return [const Color(0xFF1A1500), const Color(0xFF2D2200)];
        case 'clouds': return [const Color(0xFF111827), const Color(0xFF1F2937)];
        case 'rain': case 'drizzle': return [const Color(0xFF0C1B33), const Color(0xFF0F2A4A)];
        case 'thunderstorm': return [const Color(0xFF150B2E), const Color(0xFF200B40)];
        case 'snow': return [const Color(0xFF0F1E2E), const Color(0xFF142538)];
        default: return [const Color(0xFF0D1929), const Color(0xFF101827)];
      }
    } else {
      switch (condition.toLowerCase()) {
        case 'clear': return [const Color(0xFFFEF3C7), const Color(0xFFFDE68A)];
        case 'clouds': return [const Color(0xFFE2E8F0), const Color(0xFFCBD5E1)];
        case 'rain': case 'drizzle': return [const Color(0xFFDBEAFE), const Color(0xFFBFDBFE)];
        case 'thunderstorm': return [const Color(0xFFEDE9FE), const Color(0xFFDDD6FE)];
        case 'snow': return [const Color(0xFFE0F2FE), const Color(0xFFBAE6FD)];
        default: return [const Color(0xFFE0F7F5), const Color(0xFFC7F0EB)];
      }
    }
  }
}

// ─────────────────────────────────────────────
//  Weather Card Widget (full featured)
// ─────────────────────────────────────────────

class WeatherCard extends StatefulWidget {
  final String destination;
  final Color accentColor;
  final bool isDark;

  const WeatherCard({
    super.key,
    required this.destination,
    required this.accentColor,
    required this.isDark,
  });

  @override
  State<WeatherCard> createState() => _WeatherCardState();
}

class _WeatherCardState extends State<WeatherCard> {
  WeatherData? _weather;
  ForecastData? _forecast;
  bool _loading = true;
  String? _error;
  bool _showForecast = false;

  @override
  void initState() {
    super.initState();
    _fetchWeather();
  }

  @override
  void didUpdateWidget(WeatherCard old) {
    super.didUpdateWidget(old);
    if (old.destination != widget.destination) _fetchWeather();
  }

  Future<void> _fetchWeather() async {
    setState(() { _loading = true; _error = null; });
    try {
      final results = await Future.wait([
        WeatherService.getCurrentWeather(widget.destination),
        WeatherService.getForecast(widget.destination),
      ]);
      if (mounted) setState(() {
        _weather = results[0] as WeatherData?;
        _forecast = results[1] as ForecastData?;
        _loading = false;
      });
    } catch (e) {
      if (mounted) setState(() { _error = 'Weather unavailable'; _loading = false; });
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_loading) return _loadingCard();
    if (_error != null || _weather == null) return _errorCard();
    return _buildCard(_weather!, _forecast);
  }

  Widget _loadingCard() => Container(
    height: 120,
    decoration: BoxDecoration(
      color: widget.isDark ? const Color(0xFF0D1929) : const Color(0xFFF0F4F8),
      borderRadius: BorderRadius.circular(16),
    ),
    child: Center(child: Column(mainAxisSize: MainAxisSize.min, children: [
      SizedBox(width: 24, height: 24, child: CircularProgressIndicator(color: widget.accentColor, strokeWidth: 2)),
      const SizedBox(height: 8),
      Text('Fetching weather...', style: TextStyle(color: widget.isDark ? Colors.white38 : Colors.black38, fontSize: 12)),
    ])),
  );

  Widget _errorCard() => Container(
    height: 80,
    decoration: BoxDecoration(color: widget.isDark ? const Color(0xFF0D1929) : const Color(0xFFF0F4F8), borderRadius: BorderRadius.circular(16)),
    child: Row(mainAxisAlignment: MainAxisAlignment.center, children: [
      const Text('🌡️', style: TextStyle(fontSize: 22)),
      const SizedBox(width: 10),
      Text('Weather data unavailable', style: TextStyle(color: widget.isDark ? Colors.white38 : Colors.black38, fontSize: 13)),
      const SizedBox(width: 10),
      GestureDetector(onTap: _fetchWeather, child: Icon(Icons.refresh, color: widget.accentColor, size: 18)),
    ]),
  );

  Widget _buildCard(WeatherData w, ForecastData? forecast) {
    final grad = WeatherIcon.bgGradient(w.condition, widget.isDark);
    final condColor = WeatherIcon.conditionColor(w.condition);
    final textColor = widget.isDark ? Colors.white : Colors.black87;
    final subtextColor = widget.isDark ? Colors.white60 : Colors.black54;
    final cardColor = widget.isDark ? Colors.white.withOpacity(0.06) : Colors.black.withOpacity(0.05);

    return AnimatedContainer(
      duration: const Duration(milliseconds: 400),
      decoration: BoxDecoration(
        gradient: LinearGradient(colors: grad, begin: Alignment.topLeft, end: Alignment.bottomRight),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: condColor.withOpacity(0.25)),
        boxShadow: [BoxShadow(color: condColor.withOpacity(0.15), blurRadius: 20, offset: const Offset(0, 4))],
      ),
      child: Column(children: [
        // ── Main row ──
        Padding(padding: const EdgeInsets.all(18), child: Column(children: [
          Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
            // Left: emoji + condition
            Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(WeatherIcon.emoji(w.condition), style: const TextStyle(fontSize: 52)),
              const SizedBox(height: 4),
              Container(padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4), decoration: BoxDecoration(color: condColor.withOpacity(0.2), borderRadius: BorderRadius.circular(20)),
                child: Text(w.conditionCap, style: TextStyle(color: condColor, fontSize: 11, fontWeight: FontWeight.w600))),
            ]),
            const Spacer(),
            // Right: temperature + location
            Column(crossAxisAlignment: CrossAxisAlignment.end, children: [
              Text('${w.tempC.round()}°C', style: TextStyle(color: textColor, fontSize: 42, fontWeight: FontWeight.w800, height: 1.0)),
              const SizedBox(height: 2),
              Text('Feels like ${w.feelsLikeC.round()}°C', style: TextStyle(color: subtextColor, fontSize: 11)),
              const SizedBox(height: 4),
              Row(children: [
                Icon(Icons.location_on_rounded, color: subtextColor, size: 12),
                const SizedBox(width: 2),
                Text('${w.city}, ${w.country}', style: TextStyle(color: subtextColor, fontSize: 12, fontWeight: FontWeight.w500)),
              ]),
              const SizedBox(height: 2),
              Row(children: [
                Icon(Icons.arrow_downward_rounded, color: const Color(0xFF60A5FA), size: 10),
                Text('${w.tempMin.round()}° ', style: TextStyle(color: subtextColor, fontSize: 10)),
                Icon(Icons.arrow_upward_rounded, color: const Color(0xFFFCA5A5), size: 10),
                Text('${w.tempMax.round()}°', style: TextStyle(color: subtextColor, fontSize: 10)),
              ]),
            ]),
          ]),
          const SizedBox(height: 14),

          // ── Stats row ──
          Row(children: [
            _statChip('💧', 'Humidity', '${w.humidity}%', cardColor, textColor, subtextColor),
            const SizedBox(width: 8),
            _statChip('🌬️', 'Wind', '${w.windDisplay} ${w.windDir}', cardColor, textColor, subtextColor),
            const SizedBox(width: 8),
            _statChip('👁️', 'Visibility', '${w.visibility.round()} km', cardColor, textColor, subtextColor),
          ]),
          const SizedBox(height: 8),
          Row(children: [
            _statChip('🌡️', 'Pressure', '${w.pressure} hPa', cardColor, textColor, subtextColor),
            const SizedBox(width: 8),
            _statChip('☁️', 'Cloud Cover', '${w.cloudiness}%', cardColor, textColor, subtextColor),
            const SizedBox(width: 8),
            _statChip('🕒', 'Updated', w.updatedText, cardColor, textColor, subtextColor),
          ]),
          const SizedBox(height: 10),

          // ── Sunrise / Sunset ──
          Row(children: [
            Expanded(child: _sunRow('🌅 Sunrise', _timeStr(w.sunrise), cardColor, textColor, subtextColor)),
            const SizedBox(width: 8),
            Expanded(child: _sunRow('🌇 Sunset', _timeStr(w.sunset), cardColor, textColor, subtextColor)),
          ]),
        ])),

        // ── Forecast toggle ──
        if (forecast != null) ...[
          Divider(color: condColor.withOpacity(0.15), height: 1),
          GestureDetector(
            onTap: () => setState(() => _showForecast = !_showForecast),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 11),
              child: Row(children: [
                Text(_showForecast ? 'Hide Forecast' : '5-Day Forecast', style: TextStyle(color: textColor, fontSize: 13, fontWeight: FontWeight.w600)),
                const Spacer(),
                Icon(_showForecast ? Icons.expand_less : Icons.expand_more, color: subtextColor, size: 18),
              ]),
            ),
          ),
          if (_showForecast) ...[
            Divider(color: condColor.withOpacity(0.1), height: 1),
            // ── Hourly ──
            if (forecast.hourly.isNotEmpty) ...[
              Padding(padding: const EdgeInsets.fromLTRB(18, 12, 18, 4), child: Text('Next 24 Hours', style: TextStyle(color: subtextColor, fontSize: 11, fontWeight: FontWeight.w600))),
              SizedBox(height: 95, child: ListView.builder(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: 14),
                itemCount: forecast.hourly.length,
                itemBuilder: (_, i) {
                  final h = forecast.hourly[i];
                  return Container(width: 60, margin: const EdgeInsets.only(right: 8), padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 4),
                    decoration: BoxDecoration(color: cardColor, borderRadius: BorderRadius.circular(12)),
                    child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
                      Text(i == 0 ? 'Now' : '${h.time.hour.toString().padLeft(2,'0')}:00', style: TextStyle(color: subtextColor, fontSize: 9, fontWeight: FontWeight.w500)),
                      const SizedBox(height: 4),
                      Text(WeatherIcon.emoji(h.condition), style: const TextStyle(fontSize: 18)),
                      const SizedBox(height: 4),
                      Text('${h.tempC.round()}°', style: TextStyle(color: textColor, fontSize: 12, fontWeight: FontWeight.w700)),
                      if (h.pop > 0.1) Text('${(h.pop * 100).round()}%', style: const TextStyle(color: Color(0xFF60A5FA), fontSize: 9)),
                    ]));
                },
              )),
              const SizedBox(height: 8),
            ],
            // ── Daily ──
            Padding(padding: const EdgeInsets.fromLTRB(18, 4, 18, 4), child: Text('5-Day Outlook', style: TextStyle(color: subtextColor, fontSize: 11, fontWeight: FontWeight.w600))),
            LimitedBox(
              maxHeight: 250,
              child: SingleChildScrollView(
                physics: const BouncingScrollPhysics(),
                child: Column(
                  children: [
                    for (final day in forecast.days)
                      Padding(padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 3), child: Container(
                          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),                        decoration: BoxDecoration(color: cardColor, borderRadius: BorderRadius.circular(12)),
                        child: Row(
  crossAxisAlignment: CrossAxisAlignment.center,
  children: [
                          SizedBox(width: 36, child: Text(_dayName(day.date), style: TextStyle(color: textColor, fontSize: 12, fontWeight: FontWeight.w600))),
                          const SizedBox(width: 10),
                          Text(WeatherIcon.emoji(day.condition), style: const TextStyle(fontSize: 16)),
                          const SizedBox(width: 8),
Expanded(
  child: Text(
    day.description[0].toUpperCase() + day.description.substring(1),
    maxLines: 1,
    overflow: TextOverflow.ellipsis, style: TextStyle(color: subtextColor, fontSize: 10))),
                          if (day.pop > 0.1) ...[
                            const Text('🌧️', style: TextStyle(fontSize: 11)),
                            Text(' ${(day.pop * 100).round()}%', style: const TextStyle(color: Color(0xFF60A5FA), fontSize: 10)),
                            const SizedBox(width: 6),
                          ],
                          FittedBox(
  child: Row(
    children: [
      Text('${day.tempMin.round()}°',
          style: TextStyle(color: Color(0xFF60A5FA), fontSize: 12, fontWeight: FontWeight.w600)),
      Text('/',
          style: TextStyle(color: subtextColor, fontSize: 11)),
      Text('${day.tempMax.round()}°',
          style: TextStyle(color: Color(0xFFFCA5A5), fontSize: 12, fontWeight: FontWeight.w600)),
    ],
  ),
),
                        ]),
                      )),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 10),
          ],
        ],
      ]),
    );
  }

  Widget _statChip(String icon, String label, String value, Color bg, Color textColor, Color subtextColor) =>
    Expanded(child: Container(padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 8), decoration: BoxDecoration(color: bg, borderRadius: BorderRadius.circular(10)),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(children: [Text(icon, style: const TextStyle(fontSize: 11)), const SizedBox(width: 3), Text(label, style: TextStyle(color: subtextColor, fontSize: 9, fontWeight: FontWeight.w500))]),
        const SizedBox(height: 3),
        Text(value, style: TextStyle(color: textColor, fontSize: 11, fontWeight: FontWeight.w700)),
      ])));

  Widget _sunRow(String label, String time, Color bg, Color textColor, Color subtextColor) =>
    Container(padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 12), decoration: BoxDecoration(color: bg, borderRadius: BorderRadius.circular(10)),
      child: Row(children: [
        Text(label.split(' ')[0], style: const TextStyle(fontSize: 16)),
        const SizedBox(width: 8),
        Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(label.split(' ').skip(1).join(' '), style: TextStyle(color: subtextColor, fontSize: 9)),
          Text(time, style: TextStyle(color: textColor, fontSize: 13, fontWeight: FontWeight.w700)),
        ]),
      ]));

  String _timeStr(DateTime dt) {
    final h = dt.hour.toString().padLeft(2, '0');
    final m = dt.minute.toString().padLeft(2, '0');
    return '$h:$m';
  }

  String _dayName(DateTime dt) {
    final now = DateTime.now();
    final diff = dt.difference(DateTime(now.year, now.month, now.day)).inDays;
    if (diff == 0) return 'Today';
    if (diff == 1) return 'Tmrw';
    const days = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];
    return days[dt.weekday - 1];
  }
}