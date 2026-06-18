import '../../domain/entities/match_entity.dart';

class MatchModel extends MatchEntity {
  MatchModel({
    required super.id,
    required super.homeTeamId,
    required super.awayTeamId,
    required super.homeTeamName,
    required super.awayTeamName,
    required super.homeScore,
    required super.awayScore,
    required super.group,
    required super.localDate,
    required super.dateUtc,
    required super.stadiumId,
    required super.finished,
    required super.type,
  });

  factory MatchModel.fromJson(Map<String, dynamic> json) {
    return MatchModel(
      id: json['id'] ?? '',
      homeTeamId: json['home_team_id'] ?? '',
      awayTeamId: json['away_team_id'] ?? '',
      homeTeamName: json['home_team_name_en'] ?? 'Por definir',
      awayTeamName: json['away_team_name_en'] ?? 'Por definir',
      homeScore: json['home_score'] ?? '0',
      awayScore: json['away_score'] ?? '0',
      group: json['group'] ?? '',
      localDate: json['local_date'] ?? '',
      dateUtc: json['date'] != null ? DateTime.parse(json['date']) : DateTime.now(),
      stadiumId: json['stadium_id'] ?? '',
      finished: json['finished'] ?? 'FALSE',
      type: json['type'] ?? 'group',
    );
  }
}