import 'dart:convert';

import 'package:http/http.dart' as http;

class GeocodingService {
  static Future<Map<String, double>> buscarCoordenadas(
    String cidade,
    String uf,
  ) async {
    final url = Uri.parse(
      'https://geocoding-api.open-meteo.com/v1/search'
      '?name=$cidade'
      '&count=1'
      '&language=pt'
      '&format=json',
    );

    final response = await http.get(url);

    if (response.statusCode != 200) {
      throw Exception("Erro ao buscar coordenadas.");
    }

    final json = jsonDecode(response.body);

    if (json["results"] == null || json["results"].isEmpty) {
      throw Exception("Cidade não encontrada.");
    }

    final cidadeEncontrada = json["results"].first;

    return {
      "latitude": cidadeEncontrada["latitude"].toDouble(),
      "longitude": cidadeEncontrada["longitude"].toDouble(),
    };
  }
}