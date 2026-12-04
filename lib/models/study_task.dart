class StudyTask {
  StudyTask({
    required this.id,
    required this.title,
    required this.subject,
    required this.minutes,
    required this.priority,
    this.isDone = false,
  });

  final String id;
  final String title;
  final String subject;
  final int minutes;
  final String priority;
  bool isDone;

  Map<String, dynamic> toMap() => {
        'id': id,
        'title': title,
        'subject': subject,
        'minutes': minutes,
        'priority': priority,
        'isDone': isDone,
      };

  factory StudyTask.fromMap(Map<String, dynamic> map) => StudyTask(
        id: map['id'] as String,
        title: map['title'] as String,
        subject: map['subject'] as String,
        minutes: (map['minutes'] as num).toInt(),
        priority: map['priority'] as String? ?? 'متوسطة',
        isDone: map['isDone'] as bool? ?? false,
      );
}
