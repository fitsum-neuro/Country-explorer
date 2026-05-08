import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../models/country.dart';
import '../services/country_api_service.dart';

class DetailScreen extends StatefulWidget {
  final String alpha3Code;
  
  const DetailScreen({super.key, required this.alpha3Code});

  @override
  State<DetailScreen> createState() => _DetailScreenState();
}

class _DetailScreenState extends State<DetailScreen> {
  final CountryApiService _apiService = CountryApiService();
  late Future<Country> _countryFuture;

  @override
  void initState() {
    super.initState();
    _countryFuture = _apiService.fetchByCode(widget.alpha3Code);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('details')),
      body: FutureBuilder<Country>(
        future: _countryFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator(color: Color(0xFF00F5FF)));
          }
          if (snapshot.hasError) {
            return Center(
              child: Text(
                'error loading details: ${snapshot.error}',
                style: const TextStyle(color: Color(0xFFFFB800)),
              ),
            );
          }
          if (!snapshot.hasData) {
            return const Center(child: Text('no data.'));
          }

          final country = snapshot.data!;
          final numberFormat = NumberFormat.decimalPattern(); // makes population look nice

          return SingleChildScrollView(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children:[
                Center(
                  child: Text(
                    country.flagEmoji,
                    style: const TextStyle(fontSize: 80),
                  ),
                ),
                const SizedBox(height: 16),
                Center(
                  child: Text(
                    country.name,
                    style: const TextStyle(
                      fontSize: 28, 
                      fontWeight: FontWeight.bold, 
                      color: Color(0xFF00F5FF)
                    ),
                    textAlign: TextAlign.center,
                  ),
                ),
                Center(
                  child: Text(
                    country.officialName,
                    style: const TextStyle(fontSize: 16, color: Colors.white54, fontStyle: FontStyle.italic),
                    textAlign: TextAlign.center,
                  ),
                ),
                const SizedBox(height: 30),
                _buildInfoRow(Icons.location_city, 'capital', country.capital),
                _buildInfoRow(Icons.public, 'region', '${country.region} (${country.subregion})'),
                _buildInfoRow(Icons.people, 'population', numberFormat.format(country.population)),
                _buildInfoRow(Icons.attach_money, 'currencies', country.currencies.join(', ')),
                _buildInfoRow(Icons.language, 'languages', country.languages.join(', ')),
                _buildInfoRow(Icons.map, 'area', '${numberFormat.format(country.area)} km²'),
                _buildInfoRow(Icons.access_time, 'timezones', country.timezones.join(', ')),
                _buildInfoRow(Icons.border_all, 'borders', country.borders.isEmpty ? 'none' : country.borders.join(', ')),
                _buildInfoRow(Icons.code, 'ISO code', country.alpha3Code),
              ],
            ),
          );
        },
      ),
    );
  }

  // helper widget for the neon styling
  Widget _buildInfoRow(IconData icon, String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 12.0),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children:[
          Icon(icon, color: const Color(0xFFFFB800), size: 24),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children:[
                Text(
                  label.toUpperCase(),
                  style: const TextStyle(
                    color: Color(0xFF00F5FF),
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                    letterSpacing: 1.2,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  value,
                  style: const TextStyle(color: Colors.white, fontSize: 16),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}