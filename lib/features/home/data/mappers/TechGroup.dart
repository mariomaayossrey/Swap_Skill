class TechGroup {
  final Map<String, String> header;
  final Map<String, String> description;

  TechGroup({
    required this.header,
    required this.description,
  });

  factory TechGroup.fromJson(Map<String, dynamic> json) {
    return TechGroup(
      header: Map<String, String>.from(json['header']),
      description: Map<String, String>.from(json['description']),
    );
  }

  String getHeader(String langCode) {
    return header[langCode] ?? header['en'] ?? '';
  }

  String getDescription(String langCode) {
    return description[langCode] ?? description['en'] ?? '';
  }
}
