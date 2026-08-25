class TimeEntry {
  final DateTime punchIn;
  final DateTime? punchOut;

  TimeEntry({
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
        'punchIn': punchIn.toIso8601String(),
        'punchOut': punchOut?.toIso8601String(),
      };

  factory TimeEntry.fromJson(Map<String, dynamic> json) {
    return TimeEntry(
      punchIn: DateTime.parse(json['punchIn']),
      punchOut: json['punchOut'] != null
          ? DateTime.parse(json['punchOut'])
          : null,
    );
  }
}
