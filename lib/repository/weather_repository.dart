import 'package:previsao_tempo/models/weather_model.dart';
import 'package:previsao_tempo/services/weather_service.dart';

class WeatherRepository {
  Future<WeatherModel> getWeather(
    double latitude,
    double longitude,
  ) async {
    return await WeatherService.fetchWeather(latitude, longitude);
  }
}