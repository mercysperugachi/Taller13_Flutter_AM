import 'package:dio/dio.dart';
import '../../../../../core/api/api_client.dart';
import '../models/match_model.dart';
import '../../domain/entities/match_entity.dart';

class MatchRemoteDataSource {
  final ApiClient apiClient;

  MatchRemoteDataSource(this.apiClient);

  Future<List<MatchEntity>> getMatchesByDate(String dateQuery) async {
    try {
      final response = await apiClient.dio.get('/get/games'); 
      if (response.statusCode == 200) {
        final List<dynamic> data = response.data['games']; 
        List<MatchEntity> allMatches = data.map((json) => MatchModel.fromJson(json)).toList();
        return allMatches.where((match) => match.localDate.startsWith(dateQuery)).toList();
      } else {
        throw Exception('Código de estado HTTP: ${response.statusCode}');
      }
    } on DioException catch (e) {
      throw Exception('Excepción Dio: ${e.type} - ${e.message}');
    }
  }

  // NUEVO: Método para buscar un solo partido por ID (HU-03 Escenario 1)
  Future<MatchEntity> getMatchById(String matchId) async {
    try {
      final response = await apiClient.dio.get('/get/games');
      if (response.statusCode == 200) {
        final List<dynamic> data = response.data['games'];
        List<MatchEntity> allMatches = data.map((json) => MatchModel.fromJson(json)).toList();
        return allMatches.firstWhere((match) => match.id == matchId);
      } else {
        throw Exception('Código de estado HTTP: ${response.statusCode}');
      }
    } on DioException catch (e) {
      throw Exception('Excepción Dio: ${e.type} - ${e.message}');
    }
  }
}