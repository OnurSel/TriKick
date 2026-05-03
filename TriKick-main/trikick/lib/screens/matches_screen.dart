import 'package:flutter/material.dart';
import 'package:TriKick/api_service.dart';
import 'package:intl/intl.dart';

class MatchesScreen extends StatefulWidget {
  final String leagueCode;
  final String leagueName;
  final Set<Map<String, String>> favoriteTeams;

  const MatchesScreen({
    Key? key,
    required this.leagueCode,
    required this.leagueName,
    required this.favoriteTeams,
  }) : super(key: key);

  @override
  _MatchesScreenState createState() => _MatchesScreenState();
}

class _MatchesScreenState extends State<MatchesScreen> {
  Map<String, List<dynamic>> groupedMatches = {};
  bool isLoading = true;
  DateTime currentDate = DateTime(2025, 1, 4);
  ScrollController _scrollController = ScrollController();

  @override
  void initState() {
    super.initState();
    fetchMatches();
  }

  Future<void> fetchMatches() async {
    try {
      final matchData = await ApiService.fetchMatches(widget.leagueCode);
      final sortedMatches = _sortMatchesByDate(matchData);
      setState(() {
        groupedMatches = _groupMatchesByDate(sortedMatches);
        isLoading = false;
      });

      WidgetsBinding.instance.addPostFrameCallback((_) {
        _scrollToPreviousMatch();
      });
    } catch (e) {
      setState(() {
        isLoading = false;
      });
      print('Error: $e');
    }
  }

  List<dynamic> _sortMatchesByDate(List<dynamic> matches) {
    matches.sort((a, b) {
      final dateA = DateTime.parse(a['utcDate']);
      final dateB = DateTime.parse(b['utcDate']);
      return dateA.compareTo(dateB);
    });
    return matches;
  }

  Map<String, List<dynamic>> _groupMatchesByDate(List<dynamic> matches) {
    final Map<String, List<dynamic>> grouped = {};

    for (var match in matches) {
      final matchDate = DateTime.parse(match['utcDate']).toLocal();
      final formattedDate = DateFormat('EEEE, dd MMMM yyyy').format(matchDate);

      if (grouped[formattedDate] == null) {
        grouped[formattedDate] = [];
      }
      grouped[formattedDate]!.add(match);
    }

    return grouped;
  }

  void _scrollToPreviousMatch() {
    if (groupedMatches.isEmpty) return;

    final targetDate = DateTime(2025, 1, 5);
    double position = 0.0;
    bool foundTargetDay = false;

    for (var entry in groupedMatches.entries) {
      final matches = entry.value;
      final date = DateFormat('EEEE, dd MMMM yyyy').parse(entry.key);

      if (date == targetDate) {
        foundTargetDay = true;
        break;
      }
      position += matches.length * 62.0;
      position += 40.0;
    }
    if (foundTargetDay) {
      _scrollController.animateTo(
        position,
        duration: const Duration(seconds: 1),
        curve: Curves.easeInOut,
      );
    }
  }

  bool _isFavoriteTeam(String teamName) {
    return widget.favoriteTeams.any((team) => team['name'] == teamName);
  }

  Widget _getMatchStatus(dynamic match) {
    final homeScore = match['score']['fullTime']['home'];
    final awayScore = match['score']['fullTime']['away'];
    final utcDate = DateTime.parse(match['utcDate']).toLocal();
    final turkeyTime = utcDate.add(Duration(hours: 3)); // Türkiye saati
    final formattedTime = DateFormat('HH:mm').format(turkeyTime);
    final status = match['status']?.toUpperCase() ?? '';
    final minute = match.containsKey('minute') ? match['minute'] : null;

    if (status == 'LIVE' || status == 'IN_PLAY' || status == 'PAUSED') {
      // Oynanan Maç
      return Column(
        children: [
          Text(
            'Oynanıyor:',
            style: TextStyle(
              fontWeight: FontWeight.bold,
              fontSize: 14,
              color: Colors.red,
            ),
            textAlign: TextAlign.center,
          ),
          Text(
            '$homeScore - $awayScore',
            style: TextStyle(
              fontWeight: FontWeight.bold,
              fontSize: 18,
              color: Colors.blue.shade900,
            ),
            textAlign: TextAlign.center,
          ),
        ],
      );
    } else if (status == 'FINISHED') {
      // Oynanmış Maç
      return Column(
        children: [
          Text(
            '$homeScore - $awayScore',
            style: TextStyle(
              fontWeight: FontWeight.bold,
              fontSize: 18,
              color: Colors.blue.shade900,
            ),
            textAlign: TextAlign.center,
          ),
          Text(
            'MS',
            style: TextStyle(
              fontWeight: FontWeight.bold,
              fontSize: 14,
              color: Colors.blue.shade900,
            ),
            textAlign: TextAlign.center,
          ),
        ],
      );
    } else {
      // Oynanacak Maç
      return Text(
        formattedTime,
        style: TextStyle(
          fontWeight: FontWeight.bold,
          fontSize: 18,
          color: Colors.blue.shade900,
        ),
        textAlign: TextAlign.center,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: isLoading
          ? Center(child: CircularProgressIndicator())
          : groupedMatches.isEmpty
          ? Center(child: Text('No matches available'))
          : ListView.builder(
        controller: _scrollController,
        itemCount: groupedMatches.length,
        itemBuilder: (context, index) {
          final entry = groupedMatches.entries.elementAt(index);
          final date = entry.key;
          final matches = entry.value;

          return Card(
            margin: EdgeInsets.zero,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.zero,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Date Header
                Container(
                  width: MediaQuery.of(context).size.width,
                  color: Colors.grey.shade800,
                  padding: EdgeInsets.all(8),
                  child: Text(
                    date,
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 14,
                      color: Colors.white,
                    ),
                  ),
                ),
                ...matches.asMap().map((index, match) {
                  final backgroundColor = index % 2 == 0
                      ? Colors.white
                      : Colors.grey.shade100;

                  final homeTeam = match['homeTeam']['name'];
                  final awayTeam = match['awayTeam']['name'];
                  final homeTeamLogo = match['homeTeam']['crest'];
                  final awayTeamLogo = match['awayTeam']['crest'];

                  return MapEntry(
                    index,
                    Column(
                      children: [
                        Divider(height: 1, color: Colors.grey),
                        Container(
                          color: backgroundColor,
                          padding: EdgeInsets.symmetric(
                              horizontal: 8, vertical: 8),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              // Left logo (home team)
                              Expanded(
                                flex: 0,
                                child: Padding(
                                  padding: const EdgeInsets.only(
                                      right: 8),
                                  child: Image.network(
                                    homeTeamLogo,
                                    width: 20,
                                    height: 20,
                                  ),
                                ),
                              ),

                              // Home team name
                              Expanded(
                                flex: 2,
                                child: Text(
                                  homeTeam.length > 15
                                      ? homeTeam.substring(0, 15) +
                                      '...'
                                      : homeTeam,
                                  style: TextStyle(
                                    fontWeight: FontWeight.bold,
                                    fontSize: 14,
                                    color: _isFavoriteTeam(homeTeam)
                                        ? Colors.blue
                                        : Colors.black,
                                  ),
                                  overflow: TextOverflow.ellipsis,
                                  textAlign: TextAlign.center,
                                ),
                              ),

                              // Match Status
                              Expanded(
                                flex: 2,
                                child: _getMatchStatus(match),
                              ),

                              // Away team name
                              Expanded(
                                flex: 2,
                                child: Text(
                                  awayTeam.length > 15
                                      ? awayTeam.substring(0, 15) +
                                      '...'
                                      : awayTeam,
                                  style: TextStyle(
                                    fontWeight: FontWeight.bold,
                                    fontSize: 14,
                                    color: _isFavoriteTeam(awayTeam)
                                        ? Colors.blue
                                        : Colors.black,
                                  ),
                                  overflow: TextOverflow.ellipsis,
                                  textAlign: TextAlign.center,
                                ),
                              ),

                              // Right logo (away team)
                              Expanded(
                                flex: 0,
                                child: Padding(
                                  padding: const EdgeInsets.only(
                                      left: 8),
                                  child: Image.network(
                                    awayTeamLogo,
                                    width: 20,
                                    height: 20,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  );
                }).values.toList(),
              ],
            ),
          );
        },
      ),
    );
  }
}