import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../../../../../core/api/api_client.dart';
import '../../data/datasources/match_remote_datasource.dart';
import '../../domain/entities/match_entity.dart';

class DetailPage extends StatefulWidget {
  final String matchId;

  const DetailPage({super.key, required this.matchId});

  @override
  State<DetailPage> createState() => _DetailPageState();
}

class _DetailPageState extends State<DetailPage> {
  late MatchRemoteDataSource dataSource;
  late Future<MatchEntity> futureMatch;

  @override
  void initState() {
    super.initState();
    dataSource = MatchRemoteDataSource(ApiClient());
    futureMatch = dataSource.getMatchById(widget.matchId);
  }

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
    return iso != null ? 'https://flagcdn.com/w320/$iso.png' : ''; // Banderas de mayor resolución aquí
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
    return fifaEmojis[teamId.toUpperCase()] ?? '⚽'; 
  }

  Widget _buildTeamFlag(String teamName, String teamId) {
    final flagUrl = _getFlagUrl(teamId);
    return Column(
      children: [
        Container(
          padding: const EdgeInsets.all(4),
          decoration: const BoxDecoration(
            color: Colors.white,
            shape: BoxShape.circle,
            boxShadow: [
              BoxShadow(color: Color(0x33000000), blurRadius: 10)
            ],
          ),
          child: CircleAvatar(
            radius: 40,
            backgroundColor: Colors.white,
            backgroundImage: flagUrl.isNotEmpty ? NetworkImage(flagUrl) : null,
            onBackgroundImageError: flagUrl.isNotEmpty ? (_, __) {} : null,
            // CAMBIO AQUÍ: Emoji más grande para la pantalla de detalle
            child: flagUrl.isEmpty ? Text(_getFlagEmoji(teamId), style: const TextStyle(fontSize: 40)) : null,
          ),
        ),
        const SizedBox(height: 12),
        Text(
          teamName,
          style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.white),
          textAlign: TextAlign.center,
        ),
      ],
    );
  }

  Widget _buildInfoRow(IconData icon, String title, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 12.0),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: const Color(0x1A38003C),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(icon, color: const Color(0xFF38003C)),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: TextStyle(color: Colors.grey.shade600, fontSize: 12)),
                Text(value, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600)),
              ],
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF4F6F9),
      appBar: AppBar(
        title: const Text('Detalle del Partido', style: TextStyle(fontWeight: FontWeight.bold)),
        elevation: 0,
        backgroundColor: const Color(0xFF38003C),
      ),
      body: FutureBuilder<MatchEntity>(
        future: futureMatch,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator(color: Color(0xFF00FF87)));
          } else if (snapshot.hasError) {
            return Center(child: Text('Error: ${snapshot.error}', style: const TextStyle(color: Colors.red)));
          }

          final match = snapshot.data!;
          final localTime = DateFormat('HH:mm').format(match.dateUtc.toLocal());
          final localDate = DateFormat('EEEE, d MMMM yyyy', 'es').format(match.dateUtc.toLocal());
          final isGroupStage = match.type.toLowerCase() == 'group';
          final showVs = match.finished == "FALSE" && match.homeScore == "0" && match.awayScore == "0";
          final scoreDisplay = showVs ? "VS" : "${match.homeScore} - ${match.awayScore}";

          return SingleChildScrollView(
            child: Column(
              children: [
                // Banner Superior con el marcador y banderas
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.only(top: 20, bottom: 40, left: 16, right: 16),
                  decoration: const BoxDecoration(
                    color: Color(0xFF38003C),
                    borderRadius: BorderRadius.vertical(bottom: Radius.circular(30)),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                    children: [
                      Expanded(child: _buildTeamFlag(match.homeTeamName, match.homeTeamId)),
                      Text(
                        scoreDisplay,
                        style: TextStyle(
                          fontSize: 40,
                          fontWeight: FontWeight.w900,
                          color: showVs ? Colors.white54 : const Color(0xFF00FF87),
                        ),
                      ),
                      Expanded(child: _buildTeamFlag(match.awayTeamName, match.awayTeamId)),
                    ],
                  ),
                ),
                
                // Tarjeta de Información
                Transform.translate(
                  offset: const Offset(0, -20),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16.0),
                    child: Card(
                      child: Padding(
                        padding: const EdgeInsets.all(20.0),
                        child: Column(
                          children: [
                            Text(
                              isGroupStage ? 'Fase de Grupos - Grupo ${match.group}' : 'Fase: ${match.type.toUpperCase()}',
                              style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Color(0xFF38003C)),
                            ),
                            const SizedBox(height: 10),
                            const Divider(),
                            _buildInfoRow(Icons.calendar_month, 'Fecha', localDate.toUpperCase()),
                            _buildInfoRow(Icons.access_time_filled, 'Hora Local', localTime),
                            _buildInfoRow(Icons.stadium, 'Estadio', 'ID: ${match.stadiumId}'), // Tu API solo trae el ID, podrías cruzarlo luego con los estadios
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}