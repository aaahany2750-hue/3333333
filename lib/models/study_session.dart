class StudySession {
  const StudySession({
    required this.id,
    required this.startedAt,
    required this.durationMinutes,
    required this.subject,
    required this.xpAwarded,
    required this.coinsAwarded,
  });

  final String id;
  final DateTime startedAt;
  final int durationMinutes;
  final String subject;
  final int xpAwarded;
  final int coinsAwarded;

  Map<String, dynamic> toMap() => {
        'id': id,
        'startedAt': startedAt.toIso8601String(),
        'durationMinutes': durationMinutes,
        'subject': subject,
        'xpAwarded': xpAwarded,
        'coinsAwarded': coinsAwarded,
      };

  factory StudySession.fromMap(Map<String, dynamic> map) => StudySession(
        id: map['id'] as String,
        startedAt: DateTime.parse(map['startedAt'] as String),
        durationMinutes: (map['durationMinutes'] as num).toInt(),
        subject: map['subject'] as String? ?? 'عام',
        xpAwarded: (map['xpAwarded'] as num).toInt(),
        coinsAwarded: (map['coinsAwarded'] as num).toInt(),
      );
}
