import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import '../models/country.dart';

class CountryService {
  static const String baseUrl = 'https://restcountries.com/v3.1';

  static const List<String> regions = [
    'Africa',
    'Americas',
    'Asia',
    'Europe',
    'Oceania',
    'Antarctic',
  ];

  Future<List<Country>> fetchCountries() async {
    final uri = Uri.parse(
      '$baseUrl/all?fields=name,flags,capital,region,population,cca2,languages,currencies',
    );

    final response = await http.get(uri).timeout(const Duration(seconds: 12));

    if (response.statusCode != 200) {
      throw Exception('Failed to load countries');
    }

    final decoded = jsonDecode(response.body);

    if (decoded is! List) {
      throw Exception('Unexpected API response');
    }

    return decoded
        .map((item) => Country.fromJson(item as Map<String, dynamic>))
        .toList();
  }

  Future<void> saveCache(List<Country> countries) async {
    final prefs = await SharedPreferences.getInstance();
    final cacheData = countries.map((c) => c.toJson()).toList();
    await prefs.setString('countries_cache', jsonEncode(cacheData));
  }

  Future<List<Country>> loadCache() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString('countries_cache');

    if (raw == null || raw.isEmpty) return [];

    final decoded = jsonDecode(raw);

    if (decoded is! List) return [];

    return decoded
        .map((item) => Country.fromCache(item as Map<String, dynamic>))
        .toList();
  }
}