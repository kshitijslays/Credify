import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/ai_result_model.dart';

class AiService {
  // TODO: Replace with your actual AI API endpoint
  static const String _apiUrl = 'https://api.example.com/analyze';
  static const String _apiKey = 'YOUR_API_KEY';

  /// Analyzes content for credibility and returns an AI result
  Future<AiResultModel> analyzeContent({
    required String postId,
    required String content,
    String? sourceUrl,
  }) async {
    try {
      final response = await http.post(
        Uri.parse(_apiUrl),
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $_apiKey',
        },
        body: jsonEncode({
          'content': content,
          'sourceUrl': sourceUrl,
        }),
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        return AiResultModel(
          id: postId,
          postId: postId,
          credibilityScore: (data['credibilityScore'] ?? 0.5).toDouble(),
          summary: data['summary'] ?? 'Analysis complete.',
          verdict: data['verdict'] ?? 'uncertain',
          sources: List<String>.from(data['sources'] ?? []),
          flags: List<String>.from(data['flags'] ?? []),
          explanation: data['explanation'],
          analyzedAt: DateTime.now(),
        );
      } else {
        throw Exception('AI analysis failed: ${response.statusCode}');
      }
    } catch (e) {
      // Return a default uncertain result on failure
      return AiResultModel(
        id: postId,
        postId: postId,
        credibilityScore: 0.5,
        summary: 'Unable to analyze at this time.',
        verdict: 'uncertain',
        analyzedAt: DateTime.now(),
      );
    }
  }
}
