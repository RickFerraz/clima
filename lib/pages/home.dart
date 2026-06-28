import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';

import '../models/weather_model.dart';
import '../services/weather_service.dart';
import '../services/geocoding_service.dart';

class Home extends StatefulWidget {
  const Home({super.key});

  @override
  State<Home> createState() => _HomeState();
}

class _HomeState extends State<Home> {
  WeatherModel? weather;

  bool loading = false;

  String cidade = "Minha localização";

  String ufSelecionada = "PR";

  final TextEditingController cidadeController = TextEditingController();

  final List<String> estados = [
    "AC",
    "AL",
    "AP",
    "AM",
    "BA",
    "CE",
    "DF",
    "ES",
    "GO",
    "MA",
    "MT",
    "MS",
    "MG",
    "PA",
    "PB",
    "PR",
    "PE",
    "PI",
    "RJ",
    "RN",
    "RS",
    "RO",
    "RR",
    "SC",
    "SP",
    "SE",
    "TO"
  ];

  @override
  void initState() {
    super.initState();
    buscarLocalizacao();
  }

  Future<void> buscarLocalizacao() async {
    setState(() => loading = true);

    bool serviceEnabled = await Geolocator.isLocationServiceEnabled();

    if (!serviceEnabled) {
      setState(() => loading = false);
      return;
    }

    LocationPermission permission = await Geolocator.checkPermission();

    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
    }

    Position position = await Geolocator.getCurrentPosition(
      desiredAccuracy: LocationAccuracy.high,
    );

    weather = await WeatherService.fetchWeather(
      position.latitude,
      position.longitude,
    );

    cidade = "Minha localização";

    setState(() {
      loading = false;
    });
  }

  Future<void> buscarCidade() async {
    if (cidadeController.text.trim().isEmpty) return;

    setState(() => loading = true);

    final coordenadas = await GeocodingService.buscarCoordenadas(
      cidadeController.text,
      ufSelecionada,
    );

    weather = await WeatherService.fetchWeather(
      coordenadas["latitude"]!,
      coordenadas["longitude"]!,
    );

    cidade = cidadeController.text;

    setState(() {
      loading = false;
    });
  }

  IconData getWeatherIcon(int code) {
    if (code == 0) return Icons.wb_sunny;

    if (code <= 3) return Icons.cloud;

    if (code >= 45 && code <= 48) return Icons.foggy;

    if (code >= 51 && code <= 67) return Icons.grain;

    if (code >= 71 && code <= 77) return Icons.ac_unit;

    if (code >= 80 && code <= 99) return Icons.thunderstorm;

    return Icons.cloud;
  }

  String getDescricao(int code) {
    if (code == 0) return "Ensolarado";

    if (code <= 3) return "Parcialmente nublado";

    if (code >= 45 && code <= 48) return "Neblina";

    if (code >= 51 && code <= 67) return "Chuva";

    if (code >= 71 && code <= 77) return "Neve";

    if (code >= 80 && code <= 99) return "Tempestade";

    return "Indefinido";
  }

  Widget infoCard(
    IconData icon,
    String titulo,
    String valor,
  ) {
    return Expanded(
      child: Card(
        elevation: 5,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
        ),
        child: Padding(
          padding: const EdgeInsets.symmetric(
            vertical: 20,
          ),
          child: Column(
            children: [
              Icon(
                icon,
                color: Colors.blue,
                size: 34,
              ),
              const SizedBox(height: 10),
              Text(
                titulo,
                style: const TextStyle(
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 5),
              Text(
                valor,
                style: const TextStyle(
                  fontSize: 18,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
    @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: RefreshIndicator(
        onRefresh: () async {
          if (cidade == "Minha localização") {
            await buscarLocalizacao();
          } else {
            await buscarCidade();
          }
        },
        child: Container(
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              colors: [
                Color(0xff2193b0),
                Color(0xff6dd5ed),
              ],
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
            ),
          ),
          child: SafeArea(
            child: loading
                ? const Center(
                    child: CircularProgressIndicator(
                      color: Colors.white,
                    ),
                  )
                : SingleChildScrollView(
                    physics: const AlwaysScrollableScrollPhysics(),
                    padding: const EdgeInsets.all(20),
                    child: Column(
                      children: [
                        const SizedBox(height: 10),

                        const Text(
                          "Previsão do Tempo",
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 28,
                            fontWeight: FontWeight.bold,
                          ),
                        ),

                        const SizedBox(height: 25),

                        Card(
                          elevation: 12,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(25),
                          ),
                          child: Padding(
                            padding: const EdgeInsets.all(25),
                            child: Column(
                              children: [
                                Text(
                                  cidade,
                                  textAlign: TextAlign.center,
                                  style: const TextStyle(
                                    fontSize: 24,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),

                                const SizedBox(height: 8),

                                Text(
                                  "${DateTime.now().day.toString().padLeft(2, '0')}/"
                                  "${DateTime.now().month.toString().padLeft(2, '0')}/"
                                  "${DateTime.now().year}",
                                  style: TextStyle(
                                    color: Colors.grey.shade600,
                                  ),
                                ),

                                const SizedBox(height: 20),

                                Icon(
                                  getWeatherIcon(
                                    weather?.codigoClima ?? 0,
                                  ),
                                  color: Colors.orange,
                                  size: 90,
                                ),

                                const SizedBox(height: 15),

                                Text(
                                  "${weather?.temperaturaAtual.toStringAsFixed(0) ?? '--'}°C",
                                  style: const TextStyle(
                                    fontSize: 54,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),

                                const SizedBox(height: 8),

                                Text(
                                  getDescricao(
                                    weather?.codigoClima ?? 0,
                                  ),
                                  style: TextStyle(
                                    fontSize: 20,
                                    color: Colors.grey.shade700,
                                  ),
                                ),

                                const SizedBox(height: 10),

                                Text(
                                  "Atualizado às "
                                  "${TimeOfDay.now().format(context)}",
                                  style: TextStyle(
                                    color: Colors.grey.shade600,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),

                        const SizedBox(height: 20),

                        Row(
                          children: [
                            infoCard(
                              Icons.arrow_upward,
                              "Máxima",
                              "${weather?.temperaturaMaxima.toStringAsFixed(0) ?? '--'}°",
                            ),
                            const SizedBox(width: 15),
                            infoCard(
                              Icons.arrow_downward,
                              "Mínima",
                              "${weather?.temperaturaMinima.toStringAsFixed(0) ?? '--'}°",
                            ),
                          ],
                        ),

                        const SizedBox(height: 15),

                        Row(
                          children: [
                            infoCard(
                              Icons.water_drop,
                              "Umidade",
                              "${weather?.umidade ?? '--'}%",
                            ),
                            const SizedBox(width: 15),
                            infoCard(
                              Icons.air,
                              "Vento",
                              "${weather?.velocidadeVento.toStringAsFixed(0) ?? '--'} km/h",
                            ),
                          ],
                        ),

                        const SizedBox(height: 30),
                                                Card(
                          elevation: 10,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(25),
                          ),
                          child: Padding(
                            padding: const EdgeInsets.all(20),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              children: [
                                const Text(
                                  "Pesquisar cidade",
                                  style: TextStyle(
                                    fontWeight: FontWeight.bold,
                                    fontSize: 18,
                                  ),
                                ),

                                const SizedBox(height: 20),

                                TextField(
                                  controller: cidadeController,
                                  decoration: InputDecoration(
                                    labelText: "Cidade",
                                    prefixIcon: const Icon(Icons.location_city),
                                    border: OutlineInputBorder(
                                      borderRadius: BorderRadius.circular(15),
                                    ),
                                  ),
                                ),

                                const SizedBox(height: 15),

                                DropdownButtonFormField<String>(
                                  value: ufSelecionada,
                                  decoration: InputDecoration(
                                    labelText: "UF",
                                    prefixIcon: const Icon(Icons.map),
                                    border: OutlineInputBorder(
                                      borderRadius: BorderRadius.circular(15),
                                    ),
                                  ),
                                  items: estados
                                      .map(
                                        (estado) => DropdownMenuItem(
                                          value: estado,
                                          child: Text(estado),
                                        ),
                                      )
                                      .toList(),
                                  onChanged: (valor) {
                                    setState(() {
                                      ufSelecionada = valor!;
                                    });
                                  },
                                ),

                                const SizedBox(height: 20),

                                SizedBox(
                                  height: 50,
                                  child: ElevatedButton.icon(
                                    onPressed: buscarCidade,
                                    icon: const Icon(Icons.search),
                                    label: const Text(
                                      "Buscar",
                                      style: TextStyle(fontSize: 18),
                                    ),
                                    style: ElevatedButton.styleFrom(
                                      backgroundColor: Colors.blue,
                                      foregroundColor: Colors.white,
                                      shape: RoundedRectangleBorder(
                                        borderRadius:
                                            BorderRadius.circular(15),
                                      ),
                                    ),
                                  ),
                                ),

                                const SizedBox(height: 12),

                                SizedBox(
                                  height: 50,
                                  child: OutlinedButton.icon(
                                    onPressed: buscarLocalizacao,
                                    icon: const Icon(Icons.my_location),
                                    label: const Text(
                                      "Usar minha localização",
                                      style: TextStyle(fontSize: 18),
                                    ),
                                    style: OutlinedButton.styleFrom(
                                      shape: RoundedRectangleBorder(
                                        borderRadius:
                                            BorderRadius.circular(15),
                                      ),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),

                        const SizedBox(height: 30),

                        Text(
                          "↓ Puxe para baixo para atualizar ↓",
                          style: TextStyle(
                            color: Colors.white.withOpacity(0.9),
                            fontSize: 16,
                            fontWeight: FontWeight.w500,
                          ),
                        ),

                        const SizedBox(height: 30),
                                              ],
                    ),
                  ),
          ),
        ),
      ),
    );
  }

  @override
  void dispose() {
    cidadeController.dispose();
    super.dispose();
  }
}