class TechGroup {
  final Map<String, String> header;
  final Map<String, String> description;
  final Map<String, String> skills;

  TechGroup( {
    required this.header,
    required this.description,
    required this.skills,
  });

  factory TechGroup.fromJson(Map<String, dynamic> json) {
    return TechGroup(
      header: Map<String, String>.from(json['header']),
      description: Map<String, String>.from(json['description']),
      skills: Map<String, String>.from(json['skills']),
    );
  }

  String getHeader(String langCode) {
    return header[langCode] ?? header['en'] ?? '';
  }

  String getDescription(String langCode) {
    return description[langCode] ?? description['en'] ?? '';
  }
  String getSkills(String langCode) {
    return skills[langCode] ?? skills['en'] ?? '';
  }
}
