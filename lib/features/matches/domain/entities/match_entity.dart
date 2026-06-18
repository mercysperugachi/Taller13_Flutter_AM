class MatchEntity {
  final String id;
  final String homeTeamId;
  final String awayTeamId;
  final String homeTeamName;
  final String awayTeamName;
  final String homeScore;
  final String awayScore;
  final String group;
  final String localDate;
  final DateTime dateUtc; 
  final String stadiumId;
  final String finished; // Nuevo
  final String type;     // Nuevo

  MatchEntity({
    required this.id,
    required this.homeTeamId,
    required this.awayTeamId,
    required this.homeTeamName,
    required this.awayTeamName,
    required this.homeScore,
    required this.awayScore,
    required this.group,
    required this.localDate,
    required this.dateUtc,
    required this.stadiumId,
    required this.finished,
    required this.type,
  });
}