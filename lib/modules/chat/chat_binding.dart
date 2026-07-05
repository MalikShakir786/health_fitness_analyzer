import 'package:get/get.dart';
import 'package:health_fitness_analyzer/repositories/chat_repository.dart';
import 'package:health_fitness_analyzer/repositories/api_repository.dart';

class ChatBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut(() => ApiRepository());
    Get.lazyPut(() => ChatRepository(Get.find<ApiRepository>()));
    Get.put(ChatController());
  }
}

class ChatMessage {
  final String text;
  final bool isUser;
  ChatMessage({required this.text, required this.isUser});
}

class ChatController extends GetxController {
  final ChatRepository _repo = Get.find<ChatRepository>();
  
  final messages = <ChatMessage>[].obs;
  final isLoading = false.obs;

  @override
  void onInit() {
    super.onInit();
    // Add welcome message
    messages.add(ChatMessage(
      text: "Hi there! I'm your AI Fitness Assistant. Ask me anything about your health data, diet, or workouts!",
      isUser: false,
    ));
  }

  Future<void> sendMessage(String text) async {
    if (text.trim().isEmpty) return;
    
    messages.add(ChatMessage(text: text, isUser: true));
    isLoading.value = true;

    try {
      final answer = await _repo.sendMessage(text);
      messages.add(ChatMessage(text: answer, isUser: false));
    } catch (e) {
      messages.add(ChatMessage(text: 'Error: Could not get response.', isUser: false));
    } finally {
      isLoading.value = false;
    }
  }
}
