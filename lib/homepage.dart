import 'dart:convert';
import 'package:aplikasi_nama_negara/combined.dart';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  Future<List<CombinedCountry>> listFuture = getCombinedCountries();

  static Future<List<CombinedCountry>> getCombinedCountries() async {
    var apiKey = '';
    String apiUrl = "https://api.countrystatecity.in/v1/countries";

    try {
      var response = await http.get(
        Uri.parse(apiUrl),
        headers: {'X-CSCAPI-KEY': apiKey},
      );

      if (response.statusCode == 200) {
        List<dynamic> jsonArray = json.decode(response.body);
        List<CombinedCountry> countries = [];

        for (var item in jsonArray) {
          if (item is Map<String, dynamic>) {
            CombinedCountry country = CombinedCountry.fromListCountries(item);

            if (country.countryName != null) {
              String? flagUrl = await getFlagForCountry(country.countryName!);
              if (flagUrl != null) {
                country.addFlag(flagUrl);
              }
            }

            countries.add(country);
          }
        }

        return countries;
      } else {
        throw Exception('Failed to load countries: ${response.statusCode}');
      }
    } catch (e) {
      print("Error: $e");
      throw Exception('Error fetching data: $e');
    }
  }

  static Future<String?> getFlagForCountry(String countryName) async {
    try {
      String apiUrl = "https://restcountries.com/v3.1/name/$countryName";

      var response = await http.get(Uri.parse(apiUrl));

      if (response.statusCode == 200) {
        List<dynamic> jsonArray = json.decode(response.body);

        if (jsonArray.isNotEmpty) {
          var countryData = jsonArray[0] as Map<String, dynamic>;
          return countryData['flags']['png'] ?? countryData['flags']['svg'];
        }
      }
    } catch (e) {
      print("Error fetching flag for $countryName: $e");
    }
    return null;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.amber,
        leading: Icon(Icons.flag_outlined),
        title: Text("Countries"),
      ),
      body: FutureBuilder<List<CombinedCountry>>(
        future: listFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  CircularProgressIndicator(),
                  SizedBox(height: 16),
                  Text("Loading countries and flags..."),
                ],
              ),
            );
          } else if (snapshot.hasError) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.error, size: 64, color: Colors.red),
                  SizedBox(height: 16),
                  Text(
                    "Error: ${snapshot.error}",
                    style: TextStyle(color: Colors.red),
                    textAlign: TextAlign.center,
                  ),
                  SizedBox(height: 16),
                  ElevatedButton(
                    onPressed: () {
                      setState(() {
                        listFuture = getCombinedCountries();
                      });
                    },
                    child: Text("Retry"),
                  ),
                ],
              ),
            );
          } else if (snapshot.hasData && snapshot.data!.isNotEmpty) {
            final list = snapshot.data!;
            return buildList(list);
          } else {
            return Center(child: Text("No data available"));
          }
        },
      ),
    );
  }

  Widget buildList(List<CombinedCountry> list) {
    return ListView.builder(
      itemCount: list.length,
      itemBuilder: (context, index) {
        final country = list[index];
        return Card(
          margin: EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          child: Padding(
            padding: EdgeInsets.all(16),
            child: Row(
              children: [
                Container(
                  width: 60,
                  height: 40,
                  decoration: BoxDecoration(
                    border: Border.all(color: Colors.grey.shade300),
                    borderRadius: BorderRadius.circular(4),
                  ),
                  child:
                      country.flag != null
                          ? ClipRRect(
                            borderRadius: BorderRadius.circular(4),
                            child: Image.network(
                              country.flag!,
                              fit: BoxFit.cover,
                              errorBuilder: (context, error, stackTrace) {
                                return Icon(
                                  Icons.flag,
                                  color: Colors.grey,
                                  size: 24,
                                );
                              },
                            ),
                          )
                          : Icon(Icons.flag, color: Colors.grey, size: 24),
                ),
                SizedBox(width: 16),

                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        country.countryName ?? "Unknown Country",
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      SizedBox(height: 4),
                      Text(
                        "Capital: ${country.capitalCountry ?? 'Unknown'}",
                        style: TextStyle(fontSize: 14, color: Colors.grey[600]),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
