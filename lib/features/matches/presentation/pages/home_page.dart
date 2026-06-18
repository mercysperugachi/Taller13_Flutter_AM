import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../../../../../core/api/api_client.dart';
import '../../data/datasources/match_remote_datasource.dart';
import '../../domain/entities/match_entity.dart';
import 'detail_page.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  late MatchRemoteDataSource dataSource;
  late Future<List<MatchEntity>> futureMatches;
  DateTime selectedDate = DateTime.now();

  @override
  void initState() {
    super.initState();
    dataSource = MatchRemoteDataSource(ApiClient());
    _loadMatches();
  }

  void _loadMatches() {
    String formattedDate = DateFormat('MM/dd/yyyy').format(selectedDate);
    futureMatches = dataSource.getMatchesByDate(formattedDate);
  }

  Future<void> _selectDate(BuildContext context) async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: selectedDate.isBefore(DateTime(2026, 6, 11)) || selectedDate.isAfter(DateTime(2026, 7, 19)) 
          ? DateTime(2026, 6, 11) 
          : selectedDate,
      firstDate: DateTime(2026, 6, 11),
      lastDate: DateTime(2026, 7, 19),
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: const ColorScheme.light(
              primary: Color(0xFF38003C), // Color principal en el calendario
              onPrimary: Colors.white,
            ),
          ),
          child: child!,
        );
      },
    );
    if (picked != null && picked != selectedDate) {
      setState(() {
        selectedDate = picked;
        _loadMatches();
      });
    }
  }

  // Diccionario para convertir código FIFA a código de bandera ISO
  String _getFlagUrl(String teamId) {
    const Map<String, String> fifaToIso = {
      'QAT': 'qa', 'ECU': 'ec', 'SEN': 'sn', 'NED': 'nl', 'ENG': 'gb-eng',
      'IRN': 'ir', 'USA': 'us', 'WAL': 'gb-wls', 'ARG': 'ar', 'KSA': 'sa',
      'MEX': 'mx', 'POL': 'pl', 'FRA': 'fr', 'AUS': 'au', 'DEN': 'dk',
      'TUN': 'tn', 'ESP': 'es', 'CRC': 'cr', 'GER': 'de', 'JPN': 'jp',
      'BEL': 'be', 'CAN': 'ca', 'MAR': 'ma', 'CRO': 'hr', 'BRA': 'br',
      'SRB': 'rs', 'SUI': 'ch', 'CMR': 'cm', 'POR': 'pt', 'GHA': 'gh',
      'URU': 'uy', 'KOR': 'kr',
    };
    final iso = fifaToIso[teamId.toUpperCase()];
    return iso != null ? 'https://flagcdn.com/w160/$iso.png' : '';
  }

  // NUEVA FUNCIÓN: Diccionario de banderas en Emoji
  String _getFlagEmoji(String teamId) {
    const Map<String, String> fifaEmojis = {
      'QAT': '🇶🇦', 'ECU': '🇪🇨', 'SEN': '🇸🇳', 'NED': '🇳🇱', 'ENG': '🏴󠁧󠁢󠁥󠁮󠁧󠁿',
      'IRN': '🇮🇷', 'USA': '🇺🇸', 'WAL': '🏴󠁧󠁢󠁷󠁬󠁳󠁿', 'ARG': '🇦🇷', 'KSA': '🇸🇦',
      'MEX': '🇲🇽', 'POL': '🇵🇱', 'FRA': '🇫🇷', 'AUS': '🇦🇺', 'DEN': '🇩🇰',
      'TUN': '🇹🇳', 'ESP': '🇪🇸', 'CRC': '🇨🇷', 'GER': '🇩🇪', 'JPN': '🇯🇵',
      'BEL': '🇧🇪', 'CAN': '🇨🇦', 'MAR': '🇲🇦', 'CRO': '🇭🇷', 'BRA': '🇧🇷',
      'SRB': '🇷🇸', 'SUI': '🇨🇭', 'CMR': '🇨🇲', 'POR': '🇵🇹', 'GHA': '🇬🇭',
      'URU': '🇺🇾', 'KOR': '🇰🇷',
    };
    // Si no encuentra el país (ej. "27"), devuelve un balón
    return fifaEmojis[teamId.toUpperCase()] ?? '⚽'; 
  }

  Widget _buildTeamColumn(String teamName, String teamId) {
    final flagUrl = _getFlagUrl(teamId);
    return Expanded(
      child: Column(
        children: [
          Container(
            decoration: const BoxDecoration(
              shape: BoxShape.circle,
              boxShadow: [
                BoxShadow(color: Color(0x1A000000), blurRadius: 8, offset: Offset(0, 4))
              ],
            ),
            child: CircleAvatar(
              radius: 28,
              backgroundColor: Colors.white,
              backgroundImage: flagUrl.isNotEmpty ? NetworkImage(flagUrl) : null,
              onBackgroundImageError: flagUrl.isNotEmpty ? (_, __) {} : null,
              // CAMBIO AQUÍ: Usamos Text con el emoji en lugar del Icono
              child: flagUrl.isEmpty ? Text(_getFlagEmoji(teamId), style: const TextStyle(fontSize: 24)) : null,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            teamName,
            textAlign: TextAlign.center,
            style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 13),
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ),
    );
  }
  
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Mundial 2026', style: TextStyle(fontWeight: FontWeight.bold)),
        actions: [
          IconButton(
            icon: const Icon(Icons.calendar_month_rounded),
            onPressed: () => _selectDate(context),
          ),
        ],
      ),
      body: FutureBuilder<List<MatchEntity>>(
        future: futureMatches,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator(color: Color(0xFF00FF87)));
          } else if (snapshot.hasError) {
            return Center(child: Text('Error: ${snapshot.error}', style: const TextStyle(color: Colors.red)));
          } else if (!snapshot.hasData || snapshot.data!.isEmpty) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.sports_soccer, size: 80, color: Colors.grey.shade400),
                  const SizedBox(height: 16),
                  const Text('No hay partidos en esta fecha', style: TextStyle(fontSize: 18, color: Colors.grey)),
                ],
              ),
            );
          }

          final matches = snapshot.data!;
          return ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: matches.length,
            itemBuilder: (context, index) {
              final match = matches[index];
              final localTime = DateFormat('HH:mm').format(match.dateUtc.toLocal());
              final showVs = match.finished == "FALSE" && match.homeScore == "0" && match.awayScore == "0";
              final marker = showVs ? "VS" : "${match.homeScore} - ${match.awayScore}";
              final phaseText = match.type.toLowerCase() == 'group' ? 'Grupo ${match.group}' : match.type.toUpperCase();

              return Padding(
                padding: const EdgeInsets.only(bottom: 16),
                child: InkWell(
                  borderRadius: BorderRadius.circular(16),
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(builder: (context) => DetailPage(matchId: match.id)),
                    );
                  },
                  child: Card(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(vertical: 20, horizontal: 12),
                      child: Column(
                        children: [
                          Text(phaseText, style: TextStyle(color: Colors.grey.shade600, fontWeight: FontWeight.bold, fontSize: 12)),
                          const SizedBox(height: 16),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              _buildTeamColumn(match.homeTeamName, match.homeTeamId),
                              Column(
                                children: [
                                  Text(
                                    marker,
                                    style: TextStyle(
                                      fontSize: 28,
                                      fontWeight: FontWeight.w900,
                                      color: showVs ? Colors.grey.shade400 : const Color(0xFF38003C),
                                    ),
                                  ),
                                  const SizedBox(height: 4),
                                  Container(
                                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                                    decoration: BoxDecoration(
                                      color: const Color(0x3300FF87),
                                      borderRadius: BorderRadius.circular(12),
                                    ),
                                    child: Text(
                                      localTime,
                                      style: const TextStyle(fontWeight: FontWeight.bold, color: Color(0xFF006633)),
                                    ),
                                  ),
                                ],
                              ),
                              _buildTeamColumn(match.awayTeamName, match.awayTeamId),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }
}