import 'dart:convert';
import 'package:http/http.dart' as http;

class ApiService {
  static const String _baseUrl = 'https://api.football-data.org/v4';
  static const String _apiKey = 'eb61943a3b7e4963b72d16bf3fa18311';

  // Gol krallarını çekmek için fonksiyon
  static Future<List<dynamic>> fetchTopScorers(String leagueCode) async {
    final response = await http.get(
      Uri.parse('$_baseUrl/competitions/$leagueCode/scorers'),
      headers: {'X-Auth-Token': _apiKey},
    );

    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);
      return data['scorers'] ?? [];
    } else {
      throw Exception('Failed to load scorers');
    }
  }

  static Future<List<dynamic>> fetchMatches(String leagueCode) async {
    final response = await http.get(
      Uri.parse('$_baseUrl/competitions/$leagueCode/matches'),
      headers: {'X-Auth-Token': _apiKey},
    );

    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);
      return data['matches'] ?? []; // Maçlar listesi
    } else {
      throw Exception('Failed to load matches');
    }
  }

  static Future<List<dynamic>> fetchLeagueStandings(String leagueCode) async {
    final response = await http.get(
      Uri.parse('$_baseUrl/competitions/$leagueCode/standings'),
      headers: {'X-Auth-Token': _apiKey},
    );

    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);
      return data['standings'][0]['table']; // Puan durumu tablosu
    } else {
      throw Exception('Failed to fetch league standings');
    }
  }
  // Takım bilgilerini çekmek için fonksiyon
  static Future<Map<String, dynamic>> fetchTeamDetails(int teamId) async {
    final response = await http.get(
      Uri.parse('$_baseUrl/teams/$teamId'),
      headers: {'X-Auth-Token': _apiKey},
    );

    if (response.statusCode == 200) {
      return jsonDecode(response.body);
    } else {
      throw Exception('Failed to fetch team details');
    }
  }
}
