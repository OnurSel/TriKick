import 'package:flutter/material.dart';
import 'package:TriKick/api_service.dart';

class TopScorersScreen extends StatefulWidget {
  final String leagueCode;
  final String leagueName;
  final Set<Map<String, String>> favoriteTeams;
  final String currentLanguage;

  const TopScorersScreen({
    Key? key,
    required this.leagueCode,
    required this.leagueName,
    required this.favoriteTeams,
    required this.currentLanguage,
  }) : super(key: key);

  @override
  _TopScorersScreenState createState() => _TopScorersScreenState();
}

class _TopScorersScreenState extends State<TopScorersScreen> {
  List<dynamic> topScorers = [];
  bool isLoading = true;

  @override
  void initState() {
    super.initState();
    fetchTopScorers();
  }

  Future<void> fetchTopScorers() async {
    try {
      final scorers = await ApiService.fetchTopScorers(widget.leagueCode);
      setState(() {
        topScorers = scorers;
        isLoading = false;
      });
    } catch (e) {
      setState(() {
        isLoading = false;
      });
      print('Error: $e');
    }
  }

  bool _isFavoriteTeam(String teamName) {
    return widget.favoriteTeams.any((team) => team['name'] == teamName);
  }

  Map<String, String> translations(String key) {
    final Map<String, Map<String, String>> localization = {
      'tr': {
        'no_scorers': 'Gol krallığı bilgisi yok',
        'player_details': 'Oyuncu Detayları',
        'team': 'Takım',
        'goals': 'Goller',
        'assists': 'Asistler',
        'penalties': 'Penaltılar',
        'played_matches': 'Oynanan Maçlar',
        'close': 'Kapat',
      },
      'en': {
        'no_scorers': 'No top scorers available',
        'player_details': 'Player Details',
        'team': 'Team',
        'goals': 'Goals',
        'assists': 'Assists',
        'penalties': 'Penalties',
        'played_matches': 'Played Matches',
        'close': 'Close',
      },
      'az': {
        'no_scorers': 'Ən çox qol haqqında məlumat yoxdur',
        'player_details': 'Oyunçu Məlumatları',
        'team': 'Komanda',
        'goals': 'Qollar',
        'assists': 'Assistlər',
        'penalties': 'Penaltılar',
        'played_matches': 'Oynanılan Oyunlar',
        'close': 'Bağla',
      },
    };
    return localization[widget.currentLanguage] ?? localization['en']!;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: isLoading
          ? Center(child: CircularProgressIndicator())
          : topScorers.isEmpty
          ? Center(child: Text(translations('no_scorers')['no_scorers']!))
          : ListView.separated(
        itemCount: topScorers.length,
        itemBuilder: (context, index) {
          final scorer = topScorers[index];
          final isFavorite = _isFavoriteTeam(scorer['team']['name']);
          return GestureDetector(
            onTap: () {
              _showPlayerDetails(context, scorer);
            },
            child: Container(
              padding: EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              color: index % 2 == 0 ? Colors.white : Colors.grey.shade100,
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  Image.network(
                    scorer['team']['crest'],
                    width: 40,
                    height: 40,
                  ),
                  SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          scorer['player']['name'],
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 16,
                          ),
                        ),
                        Text(
                          scorer['team']['name'],
                          style: TextStyle(
                            fontSize: 14,
                            color: isFavorite ? Colors.blue : Colors.grey.shade600,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Text(
                    '${scorer['goals']} ${translations('goals')['goals']}',
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 16,
                      color: Colors.blue.shade900,
                    ),
                  ),
                ],
              ),
            ),
          );
        },
        separatorBuilder: (context, index) {
          return Divider(
            height: 1,
            color: Colors.grey.shade300,
          );
        },
      ),
    );
  }

  void _showPlayerDetails(BuildContext context, dynamic scorer) {
    showDialog(
      context: context,
      barrierDismissible: true,
      builder: (context) {
        return Dialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          child: Padding(
            padding: const EdgeInsets.all(20.0),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Center(
                  child: Text(
                    translations('player_details')['player_details']!,
                    style: TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.bold,
                      color: Colors.blue.shade900,
                    ),
                  ),
                ),
                SizedBox(height: 15),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Image.network(
                      scorer['team']['crest'],
                      width: 50,
                      height: 50,
                    ),
                    SizedBox(width: 20),
                    Text(
                      scorer['player']['name'],
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: Colors.black,
                      ),
                    ),
                  ],
                ),
                SizedBox(height: 25),
                Text(
                  '${translations('team')['team']!}: ${scorer['team']['name']}',
                  style: TextStyle(fontSize: 16, color: Colors.black),
                ),
                Text(
                  '${translations('goals')['goals']!}: ${scorer['goals']}',
                  style: TextStyle(fontSize: 16, color: Colors.black),
                ),
                Text(
                  '${translations('assists')['assists']!}: ${scorer['assists'] ?? 0}',
                  style: TextStyle(fontSize: 16, color: Colors.black),
                ),
                Text(
                  '${translations('penalties')['penalties']!}: ${scorer['penalties'] ?? 0}',
                  style: TextStyle(fontSize: 16, color: Colors.black),
                ),
                Text(
                  '${translations('played_matches')['played_matches']!}: ${scorer['playedMatches']}',
                  style: TextStyle(fontSize: 16, color: Colors.black),
                ),
                SizedBox(height: 20),
                Center(
                  child: ElevatedButton(
                    onPressed: () {
                      Navigator.pop(context);
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.blue.shade900,
                      padding: EdgeInsets.symmetric(horizontal: 30, vertical: 12),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(20),
                      ),
                    ),
                    child: Text(
                      translations('close')['close']!,
                      style: TextStyle(fontSize: 16, color: Colors.white),
                    ),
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
