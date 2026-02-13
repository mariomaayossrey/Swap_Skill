import 'dart:convert';
import 'package:http/http.dart' as http;

import '../entities/Question.dart';
import '../entities/Skill.dart';

class SkillsApiService {
  final String baseUrl;

  SkillsApiService({required this.baseUrl});

  Future<List<Skill>> fetchSkills() async {
    final response = await http.get(Uri.parse('$baseUrl/api/skills'));
    if (response.statusCode == 200) {
      final List<dynamic> data = json.decode(response.body);
      print(data);
      return data.map((e) => Skill.fromJson(e)).toList();
    } else {
      throw Exception('Failed to load skills');
    }
  }

  Future<List<Question>> fetchQuestions(String skillId) async {
    final response = await http.get(Uri.parse('$baseUrl/api/questions/$skillId'));
    if (response.statusCode == 200) {
      final List<dynamic> data = json.decode(response.body);
      return data.map((e) => Question.fromJson(e)).toList();
      print(skillId);
    } else {
      throw Exception('Failed to load questions');
    }
  }

  Future<List<Question>> fetchQuestionsByName(String skillName) async {
    final response = await http.get(Uri.parse('$baseUrl/api/questions/by-name/$skillName'));
    if (response.statusCode == 200) {
      final List<dynamic> data = json.decode(response.body);
      return data.map((e) => Question.fromJson(e)).toList();
    } else {
      throw Exception('Failed to load questions');
    }
  }


}
