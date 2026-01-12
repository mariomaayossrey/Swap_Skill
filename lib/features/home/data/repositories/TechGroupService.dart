import 'dart:convert';
import 'package:flutter/services.dart';
import '../mappers/TechGroup.dart';

class TechGroupService {
  static Future<List<TechGroup>> loadTechGroups() async {
    final jsonString =
    await rootBundle.loadString('assets/data/tech_groups.json');

    final List decoded = json.decode(jsonString);

    return decoded.map((e) => TechGroup.fromJson(e)).toList();
  }
}
