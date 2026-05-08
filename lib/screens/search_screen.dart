import 'dart:async';
import 'package:flutter/material.dart';
import '../models/country.dart';
import '../services/country_api_service.dart';
import 'detail_screen.dart';

class SearchScreen extends StatefulWidget {
  const SearchScreen({super.key});

  @override
  State<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends State<SearchScreen> {
  final CountryApiService _apiService = CountryApiService();
  List<Country> _results =[];
  bool _isLoading = false;
  String? _errorMsg;
  Timer? _debounce;

  // debounce logic. waits 400ms after u stop typing
  void _onSearchChanged(String query) {
    if (_debounce?.isActive ?? false) _debounce!.cancel();
    
    if (query.trim().isEmpty) {
      setState(() {
        _results =[];
        _errorMsg = null;
      });
      return;
    }

    _debounce = Timer(const Duration(milliseconds: 400), () {
      _performSearch(query);
    });
  }

  Future<void> _performSearch(String query) async {
    setState(() {
      _isLoading = true;
      _errorMsg = null;
    });

    try {
      final results = await _apiService.searchByName(query);
      // required mounted check after async gap
      if (!mounted) return;
      setState(() {
        _results = results;
        _isLoading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _isLoading = false;
        // catchall for simplicity in search, home screen handles the big errors
        _errorMsg = 'Failed to fetch results. ${e.toString()}';
      });
    }
  }

  @override
  void dispose() {
    _debounce?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: TextField(
          autofocus: true,
          style: const TextStyle(color: Colors.white),
          decoration: const InputDecoration(
            hintText: 'search country...',
            hintStyle: TextStyle(color: Colors.white38),
            border: InputBorder.none,
          ),
          onChanged: _onSearchChanged,
        ),
      ),
      body: _buildBody(),
    );
  }

  Widget _buildBody() {
    if (_isLoading) {
      return const Center(child: CircularProgressIndicator(color: Color(0xFF00F5FF)));
    }

    if (_errorMsg != null) {
      return Center(
        child: Text(_errorMsg!, style: const TextStyle(color: Color(0xFFFFB800))),
      );
    }

    if (_results.isEmpty) {
      return const Center(
        child: Text('type something to search', style: TextStyle(color: Colors.white54)),
      );
    }

    return ListView.builder(
      itemCount: _results.length,
      itemBuilder: (context, index) {
        final country = _results[index];
        return ListTile(
          leading: Text(country.flagEmoji, style: const TextStyle(fontSize: 30)),
          title: Text(country.name, style: const TextStyle(color: Colors.white)),
          subtitle: Text(country.region, style: const TextStyle(color: Colors.white60)),
          onTap: () {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (context) => DetailScreen(alpha3Code: country.alpha3Code),
              ),
            );
          },
        );
      },
    );
  }
}