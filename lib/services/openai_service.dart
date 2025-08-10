import 'dart:convert';
import 'package:dio/dio.dart';
import 'ai_prompts.dart';
import 'keys.dart'; // create from keys.dart.example

class OpenAIService {
  final Dio _dio;
  OpenAIService([Dio? dio]) : _dio = dio ?? Dio();

  Future<String> analyzeSeries({
    required Map<String, dynamic> seriesSummary,
    required String userQuestion,
  }) async {
    final url = 'https://api.openai.com/v1/responses';
    final body = {
      "model": "gpt-4o-mini",
      "input": [
        {"role": "system", "content": systemPrompt},
        {
          "role": "user",
          "content": [
            {"type":"text","text":"Here is a time series summary and a question."},
            {"type":"input_text","text": jsonEncode(seriesSummary)},
            {"type":"input_text","text": "Question: " + userQuestion}
          ]
        }
      ]
    };
    final res = await _dio.post(
      url,
      data: jsonEncode(body),
      options: Options(
        headers: {
          "Authorization": "Bearer $openAiApiKey",
          "Content-Type": "application/json",
        },
        responseType: ResponseType.json,
        sendTimeout: const Duration(seconds: 30),
        receiveTimeout: const Duration(seconds: 30),
      ),
    );
    final data = res.data;
    try {
      if (data is Map && data["output"] != null) {
        final o = data["output"];
        if (o is String) return o;
        if (o is List && o.isNotEmpty) {
          final first = o.first;
          if (first is Map && first["content"] is List && first["content"].isNotEmpty) {
            final c0 = first["content"][0];
            if (c0 is Map && c0["text"] is String) return c0["text"];
          }
        }
      }
    } catch (_) {}
    return data.toString();
  }
}
