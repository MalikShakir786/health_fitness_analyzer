import 'package:health_fitness_analyzer/constants/api_config.dart';
import 'package:health_fitness_analyzer/repositories/api_repository.dart';

class ChatRepository {
  final ApiRepository _api;
  ChatRepository(this._api);

  Future<String> sendMessage(String question) async {
    final data = await _api.post(ApiConfig.chat, data: {'question': question});
    return data['answer'] as String;
  }
}
