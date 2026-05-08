import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';

void main() {
  runApp(
    ChangeNotifierProvider<WeatherModel>(
      create: (BuildContext context) => WeatherModel(),
      builder: (BuildContext context, Widget? child) {
        return const MaterialApp(
          home: WeatherApp(),
          debugShowCheckedModeBanner: false,
        );
      },
    ),
  );
}

/// DATA_MODEL
class WeatherModel extends ChangeNotifier {
  final TextEditingController _cityController = TextEditingController();
  String _currentWeatherResult = 'Enter a city to check the weather.';
  bool _isLoading = false;
  String? _errorMessage;

  TextEditingController get cityController => _cityController;
  String get currentWeatherResult => _currentWeatherResult;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  // Initial values are set directly in the field declarations.
  // The constructor is empty as no parameters are passed from outside.
  WeatherModel();

  Future<void> fetchWeather(String city) async {
    if (city.trim().isEmpty) {
      _errorMessage = 'Please enter a valid city name.';
      _currentWeatherResult = 'Enter a city to check the weather.';
      _isLoading = false; // Ensure loading is false
      notifyListeners();
      return;
    }

    _isLoading = true;
    _errorMessage = null;
    _currentWeatherResult = 'Fetching weather for $city...';
    notifyListeners();

    const String apiKey = "3a912212abae72a527ed7e0b58840dcb"; // Replace with your actual OpenWeatherMap API key
    final String url =
        "https://api.openweathermap.org/data/2.5/weather?q=$city&appid=$apiKey&units=metric";

    try {
      final http.Response res = await http.get(Uri.parse(url));
      final Map<String, dynamic> data =
      jsonDecode(res.body) as Map<String, dynamic>;

      if (res.statusCode == 200) {
        final double temp = (data['main']['temp'] as num).toDouble();
        final String description = data['weather'][0]['description'] as String;
        _currentWeatherResult =
        '$city: ${temp.toStringAsFixed(1)}°C, ${description[0].toUpperCase()}${description.substring(1)}';
      } else if (res.statusCode == 404) {
        _errorMessage = 'City not found. Please try again.';
        _currentWeatherResult = 'City not found.';
      } else {
        _errorMessage =
        'Failed to fetch weather. Status code: ${res.statusCode}.';
        _currentWeatherResult = 'Weather data unavailable.';
      }
    } catch (e) {
      _errorMessage = 'Error fetching weather data: ${e.toString()}.';
      _currentWeatherResult = 'Weather data unavailable.';
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  @override
  void dispose() {
    _cityController.dispose();
    super.dispose();
  }
}

class WeatherApp extends StatelessWidget {
  const WeatherApp({super.key});

  @override
  Widget build(BuildContext context) {
    final WeatherModel weatherModel = Provider.of<WeatherModel>(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Weather Checker'),
        centerTitle: true,
        backgroundColor: Colors.lightBlue.shade700,
        foregroundColor: Colors.white,
      ),
      body: Padding(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            TextField(
              controller: weatherModel.cityController,
              decoration: InputDecoration(
                labelText: 'Enter city or country',
                hintText: 'e.g., London, Tokyo',
                prefixIcon: const Icon(Icons.location_city),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(10.0),
                ),
                filled: true,
                fillColor: Colors.grey.shade100,
              ),
              onSubmitted: (String value) {
                weatherModel.fetchWeather(value);
              },
              textInputAction: TextInputAction.search,
            ),
            const SizedBox(height: 20),
            ElevatedButton.icon(
              onPressed: weatherModel.isLoading
                  ? null
                  : () {
                weatherModel
                    .fetchWeather(weatherModel.cityController.text);
              },
              icon: weatherModel.isLoading
                  ? const SizedBox(
                width: 20,
                height: 20,
                child: CircularProgressIndicator(
                  strokeWidth: 2,
                  valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                ),
              )
                  : const Icon(Icons.cloud_queue),
              label: Text(weatherModel.isLoading ? 'Checking...' : 'Check Weather'),
              style: ElevatedButton.styleFrom(
                padding: const EdgeInsets.symmetric(vertical: 15),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10.0),
                ),
                backgroundColor: Colors.lightBlue.shade700,
                foregroundColor: Colors.white,
                textStyle: const TextStyle(fontSize: 18),
              ),
            ),
            const SizedBox(height: 30),
            if (weatherModel.errorMessage != null)
              Padding(
                padding: const EdgeInsets.only(bottom: 10.0),
                child: Text(
                  weatherModel.errorMessage!,
                  style: TextStyle(
                    color: Colors.red.shade700,
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                  textAlign: TextAlign.center,
                ),
              ),
            Card(
              elevation: 5,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(15.0),
              ),
              color: Colors.lightBlue.shade50,
              child: Padding(
                padding: const EdgeInsets.all(20.0),
                child: Column(
                  children: <Widget>[
                    const Icon(
                      Icons.thermostat_outlined,
                      size: 40,
                      color: Colors.lightBlue,
                    ),
                    const SizedBox(height: 10),
                    Text(
                      weatherModel.currentWeatherResult,
                      style: const TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.bold,
                        color: Colors.black87,
                      ),
                      textAlign: TextAlign.center,
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}