/// Modeli za API response
class VoiceProcessResponse {
  final String transcript;
  final List<Entity> entities;
  final Keywords keywords;

  VoiceProcessResponse({
    required this.transcript,
    required this.entities,
    required this.keywords,
  });

  factory VoiceProcessResponse.fromJson(Map<String, dynamic> json) {
    return VoiceProcessResponse(
      transcript: json['transcript'] ?? '',
      entities: (json['entities'] as List<dynamic>?)
              ?.map((e) => Entity.fromJson(e as Map<String, dynamic>))
              .toList() ??
          [],
      keywords: Keywords.fromJson(json['keywords'] as Map<String, dynamic>),
    );
  }
}

class Entity {
  final String text;
  final String label;
  final int start;
  final int end;

  Entity({
    required this.text,
    required this.label,
    required this.start,
    required this.end,
  });

  factory Entity.fromJson(Map<String, dynamic> json) {
    return Entity(
      text: json['text'] ?? '',
      label: json['label'] ?? '',
      start: json['start'] ?? 0,
      end: json['end'] ?? 0,
    );
  }
}

class Keywords {
  final List<String> nouns;
  final List<String> verbs;
  final List<String> properNouns;

  Keywords({
    required this.nouns,
    required this.verbs,
    required this.properNouns,
  });

  factory Keywords.fromJson(Map<String, dynamic> json) {
    return Keywords(
      nouns: (json['nouns'] as List<dynamic>?)
              ?.map((e) => e.toString())
              .toList() ??
          [],
      verbs: (json['verbs'] as List<dynamic>?)
              ?.map((e) => e.toString())
              .toList() ??
          [],
      properNouns: (json['proper_nouns'] as List<dynamic>?)
              ?.map((e) => e.toString())
              .toList() ??
          [],
    );
  }
}
