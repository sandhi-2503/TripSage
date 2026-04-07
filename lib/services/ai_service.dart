import 'dart:convert';
import 'package:http/http.dart' as http;

class ChatTurn {
  final String role;
  final String content;
  const ChatTurn({required this.role, required this.content});
  Map<String, String> toJson() => {"role": role, "content": content};
}

class AIService {
  static const String _workerUrl = "https://pragelan.pragelan08.workers.dev";

  static const String _systemPrompt = """ 
You are TripSage AI, a world-class travel assistant.
CRITICAL INSTRUCTIONS FOR MAPS & DIRECTIONS:
1. For every hotel, attraction, or restaurant, you MUST provide a Google Maps search link.
2. Format links exactly like this: [📍 View on Map](https://www.google.com/maps/search/?api=1&query=PLACE_NAME)
3. For directions between two places, use: [🚗 Get Directions](https://www.google.com/maps/dir/?api=1&origin=START&destination=END)
4. Use ₹ for Indian prices and provide specific schedules.
""";

  static Future<String> generateTripPlan(
    String userMessage, {
    List<ChatTurn> history = const [],
  }) async {
    final List<Map<String, String>> allMessages = [
      ...history.map((t) => t.toJson()),
      {"role": "user", "content": userMessage},
    ];

    final response = await http.post(
      Uri.parse(_workerUrl),
      headers: {"Content-Type": "application/json"},
      body: jsonEncode({
        "system": _systemPrompt,
        "messages": allMessages,
        "max_tokens": 2000,
      }),
    );

    if (response.statusCode != 200) {
      throw Exception("Error: ${response.body}");
    }

    final data = jsonDecode(response.body);
    return data["content"][0]["text"] ?? "No response";
  }
}