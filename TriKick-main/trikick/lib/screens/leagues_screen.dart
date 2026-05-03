import 'dart:convert'; // JSON işlemleri için
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'league_standings_screen.dart';
import 'top_scorers_screen.dart';
import 'matches_screen.dart';
import 'package:hexcolor/hexcolor.dart';
import 'package:firebase_auth/firebase_auth.dart';

class LeaguesScreen extends StatefulWidget {
  @override
  _LeaguesScreenState createState() => _LeaguesScreenState();
}

class _LeaguesScreenState extends State<LeaguesScreen> {
  String leagueCode = 'PL';
  String leagueName = 'Premier League';
  Set<Map<String, String>> favoriteTeams = {};
  int _selectedIndex = 0;
  String currentLanguage = 'tr';
  Color themeColor = HexColor("#232832");

  final Map<String, Map<String, String>> translations = {
    'en': {
      'settings': 'Settings',
      'language': 'Language',
      'theme_color': 'Theme Color',
      'favorite_teams': 'Favorite Teams',
      'close': 'Close',
      'select_league': 'Select League',
      'standings': 'Standings',
      'matches': 'Matches',
      'top_scorers': 'Top Scorers',
    },
    'tr': {
      'settings': 'Ayarlar',
      'language': 'Dil',
      'theme_color': 'Tema Rengi',
      'favorite_teams': 'Favori Takımlar',
      'close': 'Kapat',
      'select_league': 'Lig Seç',
      'standings': 'Puan Durumu',
      'matches': 'Maçlar',
      'top_scorers': 'Gol Kralları',
    },
    'az': {
      'settings': 'Parametrlər',
      'language': 'Dil',
      'theme_color': 'Tema Rəngi',
      'favorite_teams': 'Sevimli Komandalar',
      'close': 'Bağla',
      'select_league': 'Liqa Seç',
      'standings': 'Cədvəl',
      'matches': 'Oyunlar',
      'top_scorers': 'Bombardirlər',
    },
  };

  final List<Map<String, String>> leagues = [
    {'code': 'PL', 'name': 'Premier League', 'icon': 'lib/assets/pl.png'},
    {'code': 'PD', 'name': 'La Liga', 'icon': 'lib/assets/la.png'},
    {'code': 'SA', 'name': 'Serie A', 'icon': 'lib/assets/sa.png'},
    {'code': 'BL1', 'name': 'Bundesliga', 'icon': 'lib/assets/bu.png'},
    {'code': 'FL1', 'name': 'Ligue 1', 'icon': 'lib/assets/l1.png'},
    {'code': 'CL', 'name': 'UEFA Champions League', 'icon': 'lib/assets/cl.png'},
    {'code': 'DED', 'name': 'Eredivisie', 'icon': 'lib/assets/ev.jpg'},
    {'code': 'ELC', 'name': 'Championship', 'icon': 'lib/assets/ch.png'},
  ];

  @override
  void initState() {
    super.initState();
    _loadFavorites();
    _loadLanguage();
    _loadThemeColor();
  }

// Dil tercihini yüklemek için
  Future<void> _loadLanguage() async {
    final prefs = await SharedPreferences.getInstance();
    final savedLanguage = prefs.getString('selected_language');
    if (savedLanguage != null) {
      setState(() {
        currentLanguage = savedLanguage;
      });
    }
  }

// Tema rengini yüklemek için
  Future<void> _loadThemeColor() async {
    final prefs = await SharedPreferences.getInstance();
    final savedColor = prefs.getString('theme_color');
    if (savedColor != null) {
      setState(() {
        themeColor = HexColor(savedColor);
      });
    }
  }

// Dil tercihini kaydetmek için
  Future<void> _saveLanguage(String language) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('selected_language', language);
  }

// Tema rengini kaydetmek için
  Future<void> _saveThemeColor(Color color) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('theme_color', color.value.toRadixString(16));
  }

// Tema rengini değiştirme
  void _changeThemeColor(Color color) {
    setState(() {
      themeColor = color;
    });
    _saveThemeColor(color);
  }

  void _showSettingsDialog() {
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: Text(t('settings')),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                ListTile(
                  title: Text(t('language')),
                  trailing: DropdownButton<String>(
                    value: currentLanguage,
                    items: [
                      DropdownMenuItem(value: 'tr', child: Text('Türkçe')),
                      DropdownMenuItem(value: 'en', child: Text('English')),
                      DropdownMenuItem(value: 'az', child: Text('Azərbaycan')),
                    ],
                    onChanged: (value) {
                      if (value != null) {
                        setState(() {
                          currentLanguage = value;
                        });
                        _saveLanguage(value);
                      }
                    },
                  ),
                ),
                ListTile(
                  title: Text(t('theme_color')),
                  trailing: Column(
                    children: [
                      Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          _colorPicker(HexColor("#0")),
                          _colorPicker(HexColor("#5c3438")),
                          _colorPicker(HexColor("#1a222d")),
                          _colorPicker(HexColor("#695d5c")),
                        ],
                      ),
                      SizedBox(height: 8),
                      Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          _colorPicker(HexColor("#660d03")),
                          _colorPicker(HexColor("#407d8f")),
                          _colorPicker(HexColor("#662b6e")),
                          _colorPicker(HexColor("#2c3e50")),
                        ],
                      ),
                    ],
                  ),
                ),
                Divider(),
                Text(
                  t('favorite_teams'),
                  style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
                ),
                ...favoriteTeams.map((team) {
                  return ListTile(
                    leading: Icon(Icons.favorite, color: Colors.red),
                    title: Text(team['name']!),
                  );
                }).toList(),
                Divider(),
                ListTile(
                  title: Text(
                    "Log Out",
                    style: TextStyle(color: Colors.red),
                  ),
                  leading: Icon(Icons.logout, color: Colors.red),
                  onTap: () async {
                    await _logOutUser();
                  },
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: Text(t('close')),
            ),
          ],
        );
      },
    );
  }

  Widget _colorPicker(Color color) {
    return GestureDetector(
      onTap: () => _changeThemeColor(color),
      child: Container(
        color: color,
        height: 20,
        width: 20,
        margin: EdgeInsets.symmetric(horizontal: 4),
      ),
    );
  }

  String t(String key) {
    return translations[currentLanguage]?[key] ?? key;
  }

  Future<void> _loadFavorites() async {
    final prefs = await SharedPreferences.getInstance();
    final favoriteTeamsString = prefs.getString('favorite_teams');
    if (favoriteTeamsString != null) {
      final favoriteTeamsList = jsonDecode(favoriteTeamsString) as List<dynamic>;
      setState(() {
        favoriteTeams = favoriteTeamsList.map((team) {
          return {
            'id': team['id'].toString(),
            'name': team['name'].toString(),
          };
        }).toSet();
      });
    }
  }

  Future<void> _saveFavorites() async {
    final prefs = await SharedPreferences.getInstance();
    final favoriteTeamsList = favoriteTeams.map((team) => team).toList();
    await prefs.setString('favorite_teams', jsonEncode(favoriteTeamsList));
  }

  void _showLeagueSelector(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: Text(t('select_league')),
          content: SingleChildScrollView(
            child: Column(
              children: leagues.map((league) {
                return ListTile(
                  leading: Image.asset(
                    league['icon']!,
                    height: 32,
                    width: 32,
                  ),
                  title: Text(league['name']!),
                  onTap: () {
                    setState(() {
                      leagueCode = league['code']!;
                      leagueName = league['name']!;
                    });
                    Navigator.pop(context);
                  },
                );
              }).toList(),
            ),
          ),
        );
      },
    );
  }
  Future<void> _logOutUser() async {
    Navigator.pop(context);
    await FirebaseAuth.instance.signOut();
    Navigator.of(context).pushReplacementNamed('/auth');
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Row(
          children: [
            Text(
              'TriKick',
              style: TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
                color: Colors.white,
              ),
            ),
            Spacer(),
            IconButton(
              icon: Icon(Icons.settings, size: 30, color: Colors.white),
              onPressed: _showSettingsDialog,
            ),
            IconButton(
              icon: Icon(Icons.menu, size: 30, color: Colors.white),
              onPressed: () => _showLeagueSelector(context),
            ),
          ],
        ),
        backgroundColor: themeColor,
      ),
      body: IndexedStack(
        index: _selectedIndex,
        children: [
          LeagueStandingsScreen(
            key: ValueKey(leagueCode),
            leagueCode: leagueCode,
            leagueName: leagueName,
            favoriteTeams: favoriteTeams,
            onFavoritesChanged: (updatedFavorites) {
              setState(() {
                favoriteTeams = updatedFavorites;
                _saveFavorites();
              });
            },
            currentLanguage: currentLanguage,
          ),
          MatchesScreen(
            key: ValueKey(leagueCode),
            leagueCode: leagueCode,
            leagueName: leagueName,
            favoriteTeams: favoriteTeams,
          ),
          TopScorersScreen(
            key: ValueKey(leagueCode),
            leagueCode: leagueCode,
            leagueName: leagueName,
            favoriteTeams: favoriteTeams,
            currentLanguage: currentLanguage,
          ),
        ],
      ),
      bottomNavigationBar: BottomNavigationBar(
        backgroundColor: themeColor,
        currentIndex: _selectedIndex,
        onTap: (index) {
          setState(() {
            _selectedIndex = index;
          });
        },
        selectedItemColor: Colors.white,
        unselectedItemColor: Colors.white70,
        items: [
          BottomNavigationBarItem(
            icon: Icon(Icons.sports_score, color: Colors.white),
            label: t('standings'),
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.sports_soccer, color: Colors.white),
            label: t('matches'),
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.star, color: Colors.white),
            label: t('top_scorers'),
          ),
        ],
      ),
    );
  }
}
