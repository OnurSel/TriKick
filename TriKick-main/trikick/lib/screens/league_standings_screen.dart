import 'package:flutter/material.dart';
import 'package:TriKick/api_service.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';

class LeagueStandingsScreen extends StatefulWidget {
  final String leagueCode;
  final String leagueName;
  final Set<Map<String, String>> favoriteTeams;
  final Function(Set<Map<String, String>>) onFavoritesChanged;
  final String currentLanguage;

  const LeagueStandingsScreen({
    super.key,
    required this.leagueCode,
    required this.leagueName,
    required this.favoriteTeams,
    required this.onFavoritesChanged,
    required this.currentLanguage,
  });

  @override
  _LeagueStandingsScreenState createState() => _LeagueStandingsScreenState();
}

class _LeagueStandingsScreenState extends State<LeagueStandingsScreen> {
  List<dynamic> standings = [];
  bool isLoading = true;

  final FlutterLocalNotificationsPlugin flutterLocalNotificationsPlugin =
  FlutterLocalNotificationsPlugin();

  @override
  void initState() {
    super.initState();
    fetchStandings();
    initializeNotifications();
  }

  void initializeNotifications() {
    const AndroidInitializationSettings initializationSettingsAndroid =
    AndroidInitializationSettings('@mipmap/ic_launcher');
    const InitializationSettings initializationSettings =
    InitializationSettings(android: initializationSettingsAndroid);

    flutterLocalNotificationsPlugin.initialize(initializationSettings);
  }

  Future<void> sendNotification(String teamName, String message) async {
    const AndroidNotificationDetails androidPlatformChannelSpecifics =
    AndroidNotificationDetails(
      'favorite_team_channel',
      'Favorite Team Notifications',
      channelDescription: 'Notifications for favorite teams',
      importance: Importance.high,
      priority: Priority.high,
    );
    const NotificationDetails platformChannelSpecifics =
    NotificationDetails(android: androidPlatformChannelSpecifics);

    await flutterLocalNotificationsPlugin.show(
      0,
      widget.currentLanguage == 'tr'
          ? 'Favori Takım Bildirimi'
          : widget.currentLanguage == 'az'
          ? 'Sevimli Komanda Bildirişi'
          : 'Favorite Team Notification',
      message,
      platformChannelSpecifics,
    );
  }

  Future<void> fetchStandings() async {
    try {
      final data = await ApiService.fetchLeagueStandings(widget.leagueCode);
      setState(() {
        standings = data;
        isLoading = false;
      });
    } catch (e) {
      setState(() {
        isLoading = false;
      });
      print('Error: $e');
    }
  }

  void _toggleFavoriteStatus(int teamId, String teamName) async {
    try {
      // standings listesinden takım ve maç detaylarını al
      final teamDetails = standings.firstWhere(
            (team) => team['team']['id'] == teamId,
        orElse: () => null,
      );

      if (teamDetails == null) {
        throw Exception('Team details not found in standings');
      }

      // Takım bilgilerini API'den al
      final teamExtraDetails = await ApiService.fetchTeamDetails(teamId);

      // Varsayılan değerlerle takım bilgilerini doldur
      final completeTeamDetails = {
        'shortName': teamExtraDetails['shortName'] ?? 'Bilinmiyor',
        'address': teamExtraDetails['address'] ?? 'Adres Yok',
        'clubColors': teamExtraDetails['clubColors'] ?? 'Bilinmiyor',
        'venue': teamExtraDetails['venue'] ?? 'Stadyum Yok',
        'founded': teamExtraDetails['founded']?.toString() ?? 'Bilinmiyor',
        'crest': teamExtraDetails['crest'] ??
            'https://example.com/default_crest.png', // Varsayılan logo
      };

      // İstatistik bilgilerini standings verisinden al
      final goalsFor = teamDetails['goalsFor']?.toString() ?? '0';
      final goalsAgainst = teamDetails['goalsAgainst']?.toString() ?? '0';
      final goalDifference =
          (teamDetails['goalsFor'] ?? 0) - (teamDetails['goalsAgainst'] ?? 0);
      final playedGames = teamDetails['playedGames']?.toString() ?? '0';
      final points = teamDetails['points']?.toString() ?? '0';

      final isCurrentlyFavorite = widget.favoriteTeams
          .any((team) => team['id'] == teamId.toString());

      final confirmation = await showDialog<bool>(
        context: context,
        builder: (context) {
          return AlertDialog(
            content: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Center(
                    child: Column(
                      children: [
                        const SizedBox(height: 10),
                        Text(
                          teamName,
                          style: const TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 18,
                          ),
                          textAlign: TextAlign.center,
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 20),

                  // Temel Takım Bilgileri
                  ListTile(
                    contentPadding: EdgeInsets.zero,
                    leading: const Icon(Icons.location_on, color: Colors.red),
                    title: Text(
                      widget.currentLanguage == 'tr'
                          ? 'Adres:'
                          : widget.currentLanguage == 'az'
                          ? 'Ünvan:'
                          : 'Address:',
                    ),
                    subtitle: Text(completeTeamDetails['address']),
                  ),
                  ListTile(
                    contentPadding: EdgeInsets.zero,
                    leading: const Icon(Icons.palette, color: Colors.orange),
                    title: Text(
                      widget.currentLanguage == 'tr'
                          ? 'Renkler:'
                          : widget.currentLanguage == 'az'
                          ? 'Rənglər:'
                          : 'Colors:',
                    ),
                    subtitle: Text(completeTeamDetails['clubColors']),
                  ),
                  ListTile(
                    contentPadding: EdgeInsets.zero,
                    leading: const Icon(Icons.stadium, color: Colors.purple),
                    title: Text(
                      widget.currentLanguage == 'tr'
                          ? 'Stadyum:'
                          : widget.currentLanguage == 'az'
                          ? 'Stadion:'
                          : 'Venue:',
                    ),
                    subtitle: Text(completeTeamDetails['venue']),
                  ),
                  ListTile(
                    contentPadding: EdgeInsets.zero,
                    leading: const Icon(Icons.calendar_today, color: Colors.green),
                    title: Text(
                      widget.currentLanguage == 'tr'
                          ? 'Kuruluş Yılı:'
                          : widget.currentLanguage == 'az'
                          ? 'Yaranma İli:'
                          : 'Founded:',
                    ),
                    subtitle: Text(completeTeamDetails['founded']),
                  ),

                  // İstatistik Bilgileri
                  const Divider(),
                  Text(
                    widget.currentLanguage == 'tr'
                        ? 'İstatistikler'
                        : widget.currentLanguage == 'az'
                        ? 'Statistikalar'
                        : 'Statistics',
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 16,
                    ),
                  ),
                  const SizedBox(height: 10),
                  ListTile(
                    contentPadding: EdgeInsets.zero,
                    leading:
                    const Icon(Icons.sports_soccer, color: Colors.green),
                    title: Text(
                      widget.currentLanguage == 'tr'
                          ? 'Atılan Goller:'
                          : widget.currentLanguage == 'az'
                          ? 'Vurulan Qollar:'
                          : 'Goals For:',
                    ),
                    subtitle: Text(goalsFor),
                  ),
                  ListTile(
                    contentPadding: EdgeInsets.zero,
                    leading: const Icon(Icons.shield, color: Colors.red),
                    title: Text(
                      widget.currentLanguage == 'tr'
                          ? 'Yenilen Goller:'
                          : widget.currentLanguage == 'az'
                          ? 'Buraxılan Qollar:'
                          : 'Goals Against:',
                    ),
                    subtitle: Text(goalsAgainst),
                  ),
                  ListTile(
                    contentPadding: EdgeInsets.zero,
                    leading: const Icon(Icons.add, color: Colors.blue),
                    title: Text(
                      widget.currentLanguage == 'tr'
                          ? 'Averaj:'
                          : widget.currentLanguage == 'az'
                          ? 'Avaraj:'
                          : 'Goal Difference:',
                    ),
                    subtitle: Text(goalDifference.toString()),
                  ),
                  const SizedBox(height: 15),
                  Center(
                    child: Text(
                      isCurrentlyFavorite
                          ? (widget.currentLanguage == 'tr'
                          ? '$teamName takımını favorilerden çıkarmak istiyor musunuz?'
                          : widget.currentLanguage == 'az'
                          ? '$teamName komandasını sevimlilərdən çıxarmaq istəyirsinizmi?'
                          : 'Do you want to remove $teamName from favorites?')
                          : (widget.currentLanguage == 'tr'
                          ? '$teamName takımını favori olarak seçmek istiyor musunuz?'
                          : widget.currentLanguage == 'az'
                          ? '$teamName komandasını sevimli olaraq seçmək istəyirsinizmi?'
                          : 'Do you want to select $teamName as a favorite?'),
                      textAlign: TextAlign.center,
                      style: const TextStyle(fontSize: 16),
                    ),
                  ),
                ],
              ),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.of(context).pop(false),
                child: Text(
                  widget.currentLanguage == 'tr'
                      ? 'Hayır'
                      : widget.currentLanguage == 'az'
                      ? 'Xeyr'
                      : 'No',
                  style: const TextStyle(fontSize: 16),
                ),
              ),
              TextButton(
                onPressed: () => Navigator.of(context).pop(true),
                child: Text(
                  widget.currentLanguage == 'tr'
                      ? 'Evet'
                      : widget.currentLanguage == 'az'
                      ? 'Bəli'
                      : 'Yes',
                  style: const TextStyle(fontSize: 16),
                ),
              ),
            ],
          );
        },
      );

      if (confirmation == true) {
        setState(() {
          if (isCurrentlyFavorite) {
            widget.favoriteTeams
                .removeWhere((team) => team['id'] == teamId.toString());
            sendNotification(
              teamName,
              widget.currentLanguage == 'tr'
                  ? '$teamName favorilerden çıkarıldı.'
                  : widget.currentLanguage == 'az'
                  ? '$teamName sevimlilərdən çıxarıldı.'
                  : '$teamName removed from favorites.',
            );
          } else {
            widget.favoriteTeams.add({'id': teamId.toString(), 'name': teamName});
            sendNotification(
              teamName,
              widget.currentLanguage == 'tr'
                  ? '$teamName favorilere eklendi.'
                  : widget.currentLanguage == 'az'
                  ? '$teamName sevimlilərə əlavə edildi.'
                  : '$teamName added to favorites.',
            );
          }
        });
        widget.onFavoritesChanged(widget.favoriteTeams);
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(widget.currentLanguage == 'tr'
              ? 'Takım bilgileri yüklenemedi.'
              : widget.currentLanguage == 'az'
              ? 'Komanda məlumatları yüklənmədi.'
              : 'Failed to load team details.'),
        ),
      );
    }
  }
  String _shortenTeamName(String name) {
    return name.length > 30 ? name.substring(0, 27) + '...' : name;
  }

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;

    return Scaffold(
      body: isLoading
          ? const Center(child: CircularProgressIndicator())
          : SingleChildScrollView(
        child: ConstrainedBox(
          constraints: BoxConstraints(minWidth: screenWidth),
          child: LayoutBuilder(
            builder: (context, constraints) {
              return DataTable(
                columnSpacing: 10.0, // Daha az boşluk bırak
                headingRowHeight: 40.0,
                dataRowHeight: 50.0,
                headingRowColor: MaterialStateProperty.all(Colors.grey.shade800),
                columns: [
                  DataColumn(
                    label: Text(
                      'No',
                      style: const TextStyle(color: Colors.white),
                    ),
                  ),
                  DataColumn(
                    label: Text(
                      'Logo',
                      style: const TextStyle(color: Colors.white),
                    ),
                  ),
                  DataColumn(
                    label: Text(
                      'Takım',
                      style: const TextStyle(color: Colors.white),
                    ),
                  ),
                  DataColumn(
                    label: Text(
                      'P',
                      style: const TextStyle(color: Colors.white),
                    ),
                  ),
                  DataColumn(
                    label: Text(
                      'O',
                      style: const TextStyle(color: Colors.white),
                    ),
                  ),
                  DataColumn(
                    label: Text(
                      'W',
                      style: const TextStyle(color: Colors.white),
                    ),
                  ),
                  DataColumn(
                    label: Text(
                      'D',
                      style: const TextStyle(color: Colors.white),
                    ),
                  ),
                  DataColumn(
                    label: Text(
                      'L',
                      style: const TextStyle(color: Colors.white),
                    ),
                  ),
                ],
                rows: List<DataRow>.generate(
                    standings.length,
                        (index) {
                      final team = standings[index];
                      final teamId = team['team']['id'];
                      final teamName = team['team']['name'];
                      final isEvenRow = index % 2 == 0;

                      return DataRow(
                        color: MaterialStateProperty.resolveWith<Color>(
                              (Set<MaterialState> states) {
                            return isEvenRow ? Colors.white : Colors.grey.shade100;
                          },
                        ),
                    cells: [
                      DataCell(Text(team['position'].toString())),
                      DataCell(
                        Image.network(
                          team['team']['crest'],
                          width: 30,
                          height: 30,
                        ),
                      ),
                      DataCell(
                        GestureDetector(
                          onTap: () => _toggleFavoriteStatus(teamId, teamName),
                          child: Text(
                            teamName.length > 15 ? '${teamName.substring(0, 15)}...' : teamName,
                            style: TextStyle(
                              fontWeight: FontWeight.bold,
                              color: widget.favoriteTeams
                                  .any((team) => team['id'] == teamId.toString())
                                  ? Colors.blue
                                  : Colors.black,
                            ),
                          ),
                        ),
                      ),
                      DataCell(Text(team['points'].toString())),
                      DataCell(Text(team['playedGames'].toString())),
                      DataCell(Text(team['won'].toString())),
                      DataCell(Text(team['draw'].toString())),
                      DataCell(Text(team['lost'].toString())),
                    ],
                  );
                }).toList(),
              );
            },
          ),
        ),
      ),
    );
  }


}