import 'dart:convert';
import 'package:http/http.dart' as http;
import '../entities/Question.dart';

class AIService {
  static const String apiKey = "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";

  static Future<List<Question>> generateQuestions(String skill) async {
    try {
      final response = await http.post(
        Uri.parse("https://openrouter.ai/api/v1/chat/completions"),
        headers: {
          "Authorization": "Bearer $apiKey",
          "Content-Type": "application/json",
          "HTTP-Referer": "http://localhost",
          "X-Title": "Flutter AI App",
        },
        body: jsonEncode({
          "model": "meta-llama/llama-3-8b-instruct",
          "messages": [
            {
              "role": "system",
              "content": "You are a technical examiner. Return ONLY a valid JSON object. Do not include any text before or after the JSON."
            },
            {
              "role": "user",
              "content": "Generate 5 MCQ questions about $skill. "
                  "JSON format: {\"questions\":[{\"question\":\"...\",\"choices\":[\"a\",\"b\",\"c\",\"d\"],\"answer\":\"exact_choice_text\"}]}"
            }
          ],
          "max_tokens": 3000, // مساحة ضخمة لضمان عدم القطع
          "temperature": 0.3, // درجة حرارة منخفضة لضمان استقرار التنسيق
        }),
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        String content = data["choices"][0]["message"]["content"].toString().trim();

        // 1. تحديد بداية الجيسون
        final int firstBracket = content.indexOf('{');
        if (firstBracket == -1) throw Exception("No JSON found in response");

        // 2. محاولة تحديد آخر قفلة كاملة (لحل مشكلة Unexpected end of input)
        int lastBracket = content.lastIndexOf(']}');
        if (lastBracket == -1) {
          lastBracket = content.lastIndexOf('}');
        } else {
          lastBracket += 1;
        }

        if (lastBracket <= firstBracket) throw Exception("Incomplete JSON format");

        String jsonString = content.substring(firstBracket, lastBracket + 1);

        if (!jsonString.endsWith('}')) {
          jsonString += '}';
        }

        final Map<String, dynamic> parsed = jsonDecode(jsonString);
        final List<dynamic> questionsJson = parsed["questions"];

        return questionsJson.asMap().entries.map((entry) {
          int index = entry.key;
          var q = entry.value;

          List<String> options = List<String>.from(q["choices"] ?? []);
          String correctAnswerText = q["answer"]?.toString() ?? "";

          // إيجاد الـ Index الصحيح
          int correctIdx = options.indexWhere(
                  (opt) => opt.trim().toLowerCase() == correctAnswerText.trim().toLowerCase()
          );

          if (correctIdx == -1) correctIdx = 0;

          return Question(
            id: "${DateTime.now().millisecondsSinceEpoch}_$index",
            question: q["question"] ?? "No Question Title",
            options: options.isNotEmpty ? options : ["Option A", "Option B", "Option C", "Option D"],
            correctIndex: correctIdx,
            level: "Medium",
          );
        }).toList();

      } else {
        print("API Error: ${response.statusCode} - ${response.body}");
        throw Exception("Server error: ${response.statusCode}");
      }
    } catch (e) {
      print("AIService Error Detail: $e");
      rethrow;
    }
  }
}