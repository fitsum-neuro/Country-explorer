import 'dart:async';
import 'dart:io';
import 'package:flutter/material.dart';
import '../models/country.dart';
import '../services/country_api_service.dart';
import '../services/api_exception.dart';
import 'search_screen.dart';
import 'detail_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final CountryApiService _apiService = CountryApiService();
  late Future<List<Country>> _countriesFuture;
  
  // for pagination bonus
  final ScrollController _scrollController = ScrollController();
  int _displayLimit = 15;

  @override
  void initState() {
    super.initState();
    _loadData();
    
    _scrollController.addListener(() {
      if (_scrollController.position.pixels == _scrollController.position.maxScrollExtent) {
        setState(() {
          _displayLimit += 15; // load 15 more
        });
      }
    });
  }

  void _loadData() {
    setState(() {
      _displayLimit = 15;
      _countriesFuture = _apiService.fetchAllCountries();
    });
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  // helper to get the exact err msg the rubric asks for
  String _getErrorMessage(Object error) {
    if (error is SocketException) return 'No internet connection';
    if (error is TimeoutException) return 'Request timed out. Please try again.';
    if (error is ApiException) return 'HTTP ${error.statusCode}: ${error.message}';
    if (error is FormatException) return 'Unexpected data format received';
    return 'An unexpected error occurred: $error';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('countries'),
        actions:[
          IconButton(
            icon: const Icon(Icons.search, color: Color(0xFF00F5FF)),
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => const SearchScreen()),
              );
            },
          )
        ],
      ),
      body: FutureBuilder<List<Country>>(
        future: _countriesFuture,
        builder: (context, snapshot) {
          // state 1: waiting
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(
              child: CircularProgressIndicator(color: Color(0xFF00F5FF)),
            );
          }
          
          // state 2: error
          if (snapshot.hasError) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children:[
                    const Icon(Icons.error_outline, color: Color(0xFFFFB800), size: 50),
                    const SizedBox(height: 16),
                    Text(
                      _getErrorMessage(snapshot.error!),
                      textAlign: TextAlign.center,
                      style: const TextStyle(color: Colors.white, fontSize: 16),
                    ),
                    const SizedBox(height: 16),
                    ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF00F5FF),
                        foregroundColor: Colors.black,
                      ),
                      onPressed: _loadData, // retry button
                      child: const Text('Retry'),
                    )
                  ],
                ),
              ),
            );
          }

          final countries = snapshot.data;
          
          // state 3: no data / null
          if (countries == null || countries.isEmpty) {
            return const Center(
              child: Text('no countries found.', style: TextStyle(color: Colors.white70)),
            );
          }

          // state 4: data
          final displayList = countries.take(_displayLimit).toList();

          return ListView.builder(
            controller: _scrollController,
            itemCount: displayList.length + (displayList.length < countries.length ? 1 : 0),
            itemBuilder: (context, index) {
              // show loading spinner at bottom if more items exist
              if (index == displayList.length) {
                return const Padding(
                  padding: EdgeInsets.all(16.0),
                  child: Center(
                    child: CircularProgressIndicator(color: Color(0xFFFFB800)),
                  ),
                );
              }

              final country = displayList[index];
              return ListTile(
                leading: Text(country.flagEmoji, style: const TextStyle(fontSize: 30)),
                title: Text(
                  country.name,
                  style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
                ),
                subtitle: Text(country.region, style: const TextStyle(color: Colors.white60)),
                trailing: const Icon(Icons.chevron_right, color: Color(0xFF00F5FF)),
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
        },
      ),
    );
  }
}