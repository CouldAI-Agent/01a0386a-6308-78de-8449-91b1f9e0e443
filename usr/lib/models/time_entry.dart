class TimeEntry {
  final String id;
  final DateTime punchIn;
  final DateTime? punchOut;

  TimeEntry({
    required this.id,
    required this.punchIn,
    this.punchOut,
  });

  Duration get duration {
    if (punchOut == null) {
      return DateTime.now().difference(punchIn);
    }
    return punchOut!.difference(punchIn);
  }

  bool get isOngoing => punchOut == null;

  Map<String, dynamic> toJson() => {
        'id': id,
        'punchIn': punchIn.toIso8601String(),
        'punchOut': punchOut?.toIso8601String(),
      };

  factory TimeEntry.fromJson(Map<String, dynamic> json) {
    return TimeEntry(
      id: json['id'] ?? DateTime.now().millisecondsSinceEpoch.toString(),
      punchIn: DateTime.parse(json['punchIn']),
      punchOut: json['punchOut'] != null
          ? DateTime.parse(json['punchOut'])
          : null,
    );
  }
}
