import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:previsao_tempo/models/weather_model.dart';

class WeatherService {
  static Future<WeatherModel> fetchWeather(
    double latitude,
    double longitude,
  ) async {
    final url = Uri.parse(
      'https://api.open-meteo.com/v1/forecast'
      '?latitude=$latitude'
      '&longitude=$longitude'
      '&current=temperature_2m,relative_humidity_2m,weather_code,wind_speed_10m'
      '&daily=temperature_2m_max,temperature_2m_min'
      '&timezone=auto',
    );

    final response = await http.get(url);

    if (response.statusCode != 200) {
      throw Exception('Erro ao buscar previsão do tempo.');
    }

    final json = jsonDecode(response.body);

    return WeatherModel.fromJson(json);
  }
}