class TechGroup {

  final Map<String, String> header;
  final Map<String, String> description;
  final List<String> skills; // Keep as List

  TechGroup({
    required this.header,
    required this.description,
    required this.skills,
  });

  factory TechGroup.fromJson(Map<String, dynamic> json) {
    return TechGroup(
      header: Map<String, String>.from(json['header'] ?? {}),
      description: Map<String, String>.from(json['description'] ?? {}),
      skills: List<String>.from(json['skills'] ?? []), // Ensure it's a List
    );
  }

  String getHeader(String langCode) {
    return header[langCode] ?? header['en'] ?? '';
  }

  String getDescription(String langCode) {
    return description[langCode] ?? description['en'] ?? '';
  }

  String getSkillsAsString() {
    return skills.join(', ');
  }
}