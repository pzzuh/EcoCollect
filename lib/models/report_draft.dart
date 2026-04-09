enum ReportLocationMode { auto, manual }

class ReportDraft {
  const ReportDraft({
    required this.id,
    required this.createdAtMs,
    required this.description,
    required this.locationMode,
    required this.locationText,
    required this.photoPaths,
  });

  final String id;
  final int createdAtMs;
  final String description;
  final ReportLocationMode locationMode;
  final String locationText;
  final List<String> photoPaths;

  Map<String, dynamic> toJson() => {
        'id': id,
        'createdAtMs': createdAtMs,
        'description': description,
        'locationMode': locationMode.name,
        'locationText': locationText,
        'photoPaths': photoPaths,
      };

  static ReportDraft fromJson(Map<String, dynamic> json) {
    final modeRaw = json['locationMode'];
    final mode = modeRaw == 'manual' ? ReportLocationMode.manual : ReportLocationMode.auto;
    final photos = (json['photoPaths'] is List)
        ? (json['photoPaths'] as List).whereType<String>().toList()
        : <String>[];
    return ReportDraft(
      id: (json['id'] as String?) ?? '',
      createdAtMs: (json['createdAtMs'] as int?) ?? DateTime.now().millisecondsSinceEpoch,
      description: (json['description'] as String?) ?? '',
      locationMode: mode,
      locationText: (json['locationText'] as String?) ?? '',
      photoPaths: photos,
    );
  }
}

