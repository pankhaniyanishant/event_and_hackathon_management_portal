class Event {
  final String id;
  final String title;
  final String description;
  final DateTime date;
  final String status; // Live, Upcoming, Completed
  final String location;
  final DateTime? evaluationDate;
  final List<String> requirements;
  final String? prizePool;

  Event({
    required this.id,
    required this.title,
    required this.description,
    required this.date,
    required this.status,
    required this.location,
    this.evaluationDate,
    this.requirements = const [],
    this.prizePool,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'title': title,
      'description': description,
      'date': date.toIso8601String(),
      'status': status,
      'location': location,
      'evaluationDate': evaluationDate?.toIso8601String(),
      'requirements': requirements,
      'prizePool': prizePool,
    };
  }

  factory Event.fromMap(Map<String, dynamic> map, String id) {
    return Event(
      id: id,
      title: map['title'] ?? '',
      description: map['description'] ?? '',
      date: DateTime.parse(map['date']),
      status: map['status'] ?? 'Upcoming',
      location: map['location'] ?? '',
      evaluationDate: map['evaluationDate'] != null ? DateTime.parse(map['evaluationDate']) : null,
      requirements: List<String>.from(map['requirements'] ?? []),
      prizePool: map['prizePool'],
    );
  }
}
