import 'package:flutter/foundation.dart';
import '../models/country.dart';
import '../services/country_service.dart';

class CountryProvider extends ChangeNotifier {
  final CountryService _service = CountryService();

  List<Country> _countries = [];
  List<Country> _filteredCountries = [];
  String _selectedRegion = 'All';
  String _searchQuery = '';
  bool _isLoading = false;
  bool _isOffline = false;
  String _message = '';

  List<Country> get countries => _countries;
  List<Country> get filteredCountries => _filteredCountries;
  String get selectedRegion => _selectedRegion;
  String get searchQuery => _searchQuery;
  bool get isLoading => _isLoading;
  bool get isOffline => _isOffline;
  String get message => _message;

  Future<void> initialize() async {
    await loadCountries();
  }

  Future<void> loadCountries({bool showLoading = true}) async {
    if (showLoading) {
      _isLoading = true;
      _message = '';
      notifyListeners();
    }

    try {
      final data = await _service.fetchCountries();
      _countries = data;
      _filteredCountries = _applyFilters(_countries);
      await _service.saveCache(data);
      _isOffline = false;
      _message = 'Data negara berhasil dimuat.';
    } catch (e) {
      _isOffline = true;
      final cached = await _service.loadCache();

      if (cached.isNotEmpty) {
        _countries = cached;
        _filteredCountries = _applyFilters(_countries);
        _message = 'Mode offline. Menampilkan data terakhir tersimpan.';
      } else {
        _countries = [];
        _filteredCountries = [];
        _message = 'Gagal memuat data negara. Coba lagi nanti.';
      }
    }

    _isLoading = false;
    notifyListeners();
  }

  Future<void> searchCountries(String query) async {
    _searchQuery = query;
    await Future.delayed(const Duration(milliseconds: 150));
    _filteredCountries = _applyFilters(_countries);
    notifyListeners();
  }

  Future<void> changeRegion(String region) async {
    _selectedRegion = region;
    _filteredCountries = _applyFilters(_countries);
    notifyListeners();
  }

  List<Country> _applyFilters(List<Country> source) {
    final q = _searchQuery.trim().toLowerCase();

    return source.where((country) {
      final matchSearch = q.isEmpty ||
          country.name.toLowerCase().contains(q) ||
          country.capital.toLowerCase().contains(q) ||
          country.region.toLowerCase().contains(q) ||
          country.code.toLowerCase().contains(q) ||
          country.languages.any((e) => e.toLowerCase().contains(q)) ||
          country.currencies.any((e) => e.toLowerCase().contains(q));

      final matchRegion = _selectedRegion == 'All' || country.region == _selectedRegion;

      return matchSearch && matchRegion;
    }).toList();
  }
}