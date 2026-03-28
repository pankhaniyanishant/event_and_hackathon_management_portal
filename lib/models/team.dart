class Team {
  final String id;
  final String name;
  final String leaderName;
  final String email;
  final String phone;
  final String domain;
  final String projectTitle;
  final List<String> members;
  final String status; // Pending, Approved, Rejected
  final Map<String, String> requirementResponses;
  Team({
    required this.id,
    required this.name,
    required this.leaderName,
    required this.email,
    required this.phone,
    required this.domain,
    required this.projectTitle,
    required this.members,
    this.status = 'Pending',
    this.requirementResponses = const {},
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'leaderName': leaderName,
      'email': email,
      'phone': phone,
      'domain': domain,
      'projectTitle': projectTitle,
      'members': members,
      'status': status,
      'requirementResponses': requirementResponses,
    };
  }

  factory Team.fromMap(Map<String, dynamic> map, String id) {
    return Team(
      id: id,
      name: map['name'] ?? '',
      leaderName: map['leaderName'] ?? '',
      email: map['email'] ?? '',
      phone: map['phone'] ?? '',
      domain: map['domain'] ?? 'AI',
      projectTitle: map['projectTitle'] ?? '',
      members: List<String>.from(map['members'] ?? []),
      status: map['status'] ?? 'Pending',
      requirementResponses: Map<String, String>.from(map['requirementResponses'] ?? {}),
    );
  }
}
