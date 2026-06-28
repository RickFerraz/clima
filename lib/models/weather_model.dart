class WeatherModel {
  final double temperaturaAtual;
  final double temperaturaMaxima;
  final double temperaturaMinima;
  final double velocidadeVento;
  final int umidade;
  final int codigoClima;

  WeatherModel({
    required this.temperaturaAtual,
    required this.temperaturaMaxima,
    required this.temperaturaMinima,
    required this.velocidadeVento,
    required this.umidade,
    required this.codigoClima,
  });

  factory WeatherModel.fromJson(Map<String, dynamic> json) {
    return WeatherModel(
      temperaturaAtual: (json["current"]["temperature_2m"] as num).toDouble(),
      velocidadeVento: (json["current"]["wind_speed_10m"] as num).toDouble(),
      umidade: json["current"]["relative_humidity_2m"],
      temperaturaMaxima:
          (json["daily"]["temperature_2m_max"][0] as num).toDouble(),
      temperaturaMinima:
          (json["daily"]["temperature_2m_min"][0] as num).toDouble(),
      codigoClima: json["current"]["weather_code"],
    );
  }
}