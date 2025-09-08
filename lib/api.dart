import 'dart:convert';
import 'package:http/http.dart' as http;

class ApiCountries {
  final String countryName;
  final String flag;

  ApiCountries({required this.countryName, required this.flag});

  factory ApiCountries.fromJson(Map<String, dynamic> json) {
    return ApiCountries(
      countryName:
          json['name']['official'] ?? json['name']['common'] ?? 'Unknown',
      flag: json['flags']['png'] ?? json['flags']['svg'] ?? '',
    );
  }

  static Future<List<ApiCountries>> getCountries(String name) async {
    try {
      String apiUrl = "https://restcountries.com/v3.1/name/$name";

      var response = await http.get(
        Uri.parse(apiUrl),
      ); // Perbaikan: Uri.parse()

      if (response.statusCode == 200) {
        // RestCountries API mengembalikan array langsung
        List<dynamic> jsonArray = json.decode(response.body);

        List<ApiCountries> countries = [];
        for (var item in jsonArray) {
          if (item is Map<String, dynamic>) {
            countries.add(ApiCountries.fromJson(item));
          }
        }
        return countries;
      } else {
        throw Exception('Failed to load flag data: ${response.statusCode}');
      }
    } catch (e) {
      print("Error fetching flag: $e");
      return [];
    }
  }
}
