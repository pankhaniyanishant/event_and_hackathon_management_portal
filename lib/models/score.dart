class Score {
  final String id;
  final String teamId;
  final String judgeId;
  final double clarity;
  final double technicality;
  final double innovation;
  final double presentation;
  final String feedback;

  Score({
    required this.id,
    required this.teamId,
    required this.judgeId,
    required this.clarity,
    required this.technicality,
    required this.innovation,
    required this.presentation,
    required this.feedback,
  });

  double get average => (clarity + technicality + innovation + presentation) / 4;

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'teamId': teamId,
      'judgeId': judgeId,
      'clarity': clarity,
      'technicality': technicality,
      'innovation': innovation,
      'presentation': presentation,
      'feedback': feedback,
    };
  }

  factory Score.fromMap(Map<String, dynamic> map, String id) {
    return Score(
      id: id,
      teamId: map['teamId'] ?? '',
      judgeId: map['judgeId'] ?? '',
      clarity: (map['clarity'] ?? 0).toDouble(),
      technicality: (map['technicality'] ?? 0).toDouble(),
      innovation: (map['innovation'] ?? 0).toDouble(),
      presentation: (map['presentation'] ?? 0).toDouble(),
      feedback: map['feedback'] ?? '',
    );
  }
}
