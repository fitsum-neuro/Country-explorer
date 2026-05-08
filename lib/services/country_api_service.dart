import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/country.dart';
import 'api_exception.dart';

class CountryApiService {
  final String _baseUrl = 'restcountries.com';
  final Duration _timeout = const Duration(seconds: 10);
  
  final Map<String, String> _headers = {
    'Content-Type': 'application/json',
    'Accept': 'application/json',
  };

  // throws error if status is not ok
  void _checkResponse(http.Response response) {
    if (response.statusCode != 200) {
      throw ApiException(
        'server returned non-200 status. prolly broken.',
        response.statusCode,
      );
    }
  }

  Future<List<Country>> fetchAllCountries() async {
    // keeping payload small for the list view but bringing back cca3 for navigation
    final uri = Uri.https(_baseUrl, '/v3.1/all', {
      'fields': 'name,flags,flag,region,population,cca3'
    });

    final response = await http
        .get(uri, headers: _headers)
        .timeout(_timeout);

    _checkResponse(response);

    final List<dynamic> decoded = jsonDecode(response.body);
    return decoded.map((json) => Country.fromJson(json as Map<String, dynamic>)).toList();
  }

  Future<List<Country>> searchByName(String name) async {
    final uri = Uri.https(_baseUrl, '/v3.1/name/$name');

    final response = await http
        .get(uri, headers: _headers)
        .timeout(_timeout);

    _checkResponse(response);

    final List<dynamic> decoded = jsonDecode(response.body);
    return decoded.map((json) => Country.fromJson(json as Map<String, dynamic>)).toList();
  }

  Future<Country> fetchByCode(String code) async {
    final uri = Uri.https(_baseUrl, '/v3.1/alpha/$code');

    final response = await http
        .get(uri, headers: _headers)
        .timeout(_timeout);

    _checkResponse(response);

    // alpha code endpoint returns a list with one item usually
    final List<dynamic> decoded = jsonDecode(response.body);
    final countryJson = decoded.first as Map<String, dynamic>;
    return Country.fromJson(countryJson);
  }
}