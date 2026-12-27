
import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/game.dart';

class GameService {
  static const String baseUrl = 'http://localhost:8080';

  static Future<List<Game>> getGames() async {
    final response = await http
        .get(Uri.parse('$baseUrl/games'))
        .timeout(const Duration(seconds: 15));

    if (response.statusCode != 200) {
      throw Exception('Ошибка загрузки игр: ${response.statusCode}');
    }

    final data = jsonDecode(response.body) as Map<String, dynamic>;
    final gamesJson = data['games'] as List<dynamic>;

    return gamesJson
        .map((json) => Game.fromJson(json))
        .toList();
  }
}
