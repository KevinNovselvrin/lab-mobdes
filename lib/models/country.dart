class Country {
  final String name;
  final String flag;
  final String capital;
  final String region;
  final int population;
  final String code;
  final List<String> languages;
  final List<String> currencies;

  Country({
    required this.name,
    required this.flag,
    required this.capital,
    required this.region,
    required this.population,
    required this.code,
    required this.languages,
    required this.currencies,
  });

  factory Country.fromJson(Map<String, dynamic> json) {
    final nameObj = json['name'] as Map<String, dynamic>? ?? {};
    final flagsObj = json['flags'] as Map<String, dynamic>? ?? {};
    final capitalList = json['capital'] as List<dynamic>? ?? [];
    final languagesObj = json['languages'] as Map<String, dynamic>? ?? {};
    final currenciesObj = json['currencies'] as Map<String, dynamic>? ?? {};

    return Country(
      name: (nameObj['common'] ?? 'Unknown').toString(),
      flag: (flagsObj['png'] ?? flagsObj['svg'] ?? '').toString(),
      capital: capitalList.isNotEmpty ? capitalList.first.toString() : '-',
      region: (json['region'] ?? 'Unknown').toString(),
      population: (json['population'] ?? 0) is int
          ? json['population'] as int
          : int.tryParse(json['population'].toString()) ?? 0,
      code: (json['cca2'] ?? '').toString(),
      languages: languagesObj.values.map((e) => e.toString()).toList(),
      currencies: currenciesObj.values
          .map((e) => (e as Map<String, dynamic>)['name']?.toString() ?? '')
          .where((e) => e.isNotEmpty)
          .toList(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'name': name,
      'flag': flag,
      'capital': capital,
      'region': region,
      'population': population,
      'code': code,
      'languages': languages,
      'currencies': currencies,
    };
  }

  factory Country.fromCache(Map<String, dynamic> json) {
    return Country(
      name: (json['name'] ?? 'Unknown').toString(),
      flag: (json['flag'] ?? '').toString(),
      capital: (json['capital'] ?? '-').toString(),
      region: (json['region'] ?? 'Unknown').toString(),
      population: int.tryParse(json['population'].toString()) ?? 0,
      code: (json['code'] ?? '').toString(),
      languages: (json['languages'] as List<dynamic>? ?? [])
          .map((e) => e.toString())
          .toList(),
      currencies: (json['currencies'] as List<dynamic>? ?? [])
          .map((e) => e.toString())
          .toList(),
    );
  }
}