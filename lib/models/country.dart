class Country {
  final String name;
  final String officialName; // extra detail
  final String flagEmoji;
  final String flagUrl; // extra detail
  final String region;
  final String subregion; // extra detail
  final String capital;
  final int population;
  final List<String> currencies;
  final List<String> languages;
  final double area;
  final List<String> timezones;
  final String alpha3Code;
  final List<String> borders; // extra detail

  const Country({
    required this.name,
    required this.officialName,
    required this.flagEmoji,
    required this.flagUrl,
    required this.region,
    required this.subregion,
    required this.capital,
    required this.population,
    required this.currencies,
    required this.languages,
    required this.area,
    required this.timezones,
    required this.alpha3Code,
    required this.borders,
  });

  // the factory method. we dont trust the api so we cast evrything safely
  factory Country.fromJson(Map<String, dynamic> json) {
    final nameMap = json['name'] as Map<String, dynamic>? ?? {};
    final flagsMap = json['flags'] as Map<String, dynamic>? ?? {};

    // safely extract nested maps for currencies
    final List<String> parsedCurrencies = [];
    if (json['currencies'] != null) {
      final currMap = json['currencies'] as Map<String, dynamic>;
      currMap.forEach((key, value) {
        final valMap = value as Map<String, dynamic>? ?? {};
        final currName = valMap['name'] as String? ?? 'Unknown';
        parsedCurrencies.add(currName);
      });
    }

    // extract languages map into a list of strings
    final List<String> parsedLangs =[];
    if (json['languages'] != null) {
      final langMap = json['languages'] as Map<String, dynamic>;
      langMap.forEach((key, value) {
        parsedLangs.add(value as String);
      });
    }

    // capital is an array in this api
    final caps = json['capital'] as List<dynamic>? ??[];
    final capitalStr = caps.isNotEmpty ? caps.first as String : 'N/A';

    final borderList = json['borders'] as List<dynamic>? ?? [];
    final tzList = json['timezones'] as List<dynamic>? ??[];

    return Country(
      name: nameMap['common'] as String? ?? 'Unknown',
      officialName: nameMap['official'] as String? ?? 'Unknown',
      flagEmoji: json['flag'] as String? ?? '🌍',
      flagUrl: flagsMap['png'] as String? ?? '',
      region: json['region'] as String? ?? 'Unknown',
      subregion: json['subregion'] as String? ?? 'Unknown',
      capital: capitalStr,
      population: json['population'] as int? ?? 0,
      currencies: parsedCurrencies,
      languages: parsedLangs,
      // area can come back as int or double depending on the country, so we cast to num first
      area: (json['area'] as num? ?? 0).toDouble(),
      timezones: tzList.map((e) => e as String).toList(),
      alpha3Code: json['cca3'] as String? ?? 'N/A',
      borders: borderList.map((e) => e as String).toList(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'name': {'common': name, 'official': officialName},
      'flag': flagEmoji,
      'flags': {'png': flagUrl},
      'region': region,
      'subregion': subregion,
      'capital': [capital],
      'population': population,
      'currencies': currencies.asMap().map((i, c) => MapEntry(c, {'name': c})),
      'languages': languages.asMap().map((i, l) => MapEntry(i.toString(), l)),
      'area': area,
      'timezones': timezones,
      'cca3': alpha3Code,
      'borders': borders,
    };
  }

  Country copyWith({
    String? name,
    String? officialName,
    String? flagEmoji,
    String? flagUrl,
    String? region,
    String? subregion,
    String? capital,
    int? population,
    List<String>? currencies,
    List<String>? languages,
    double? area,
    List<String>? timezones,
    String? alpha3Code,
    List<String>? borders,
  }) {
    return Country(
      name: name ?? this.name,
      officialName: officialName ?? this.officialName,
      flagEmoji: flagEmoji ?? this.flagEmoji,
      flagUrl: flagUrl ?? this.flagUrl,
      region: region ?? this.region,
      subregion: subregion ?? this.subregion,
      capital: capital ?? this.capital,
      population: population ?? this.population,
      currencies: currencies ?? this.currencies,
      languages: languages ?? this.languages,
      area: area ?? this.area,
      timezones: timezones ?? this.timezones,
      alpha3Code: alpha3Code ?? this.alpha3Code,
      borders: borders ?? this.borders,
    );
  }
}