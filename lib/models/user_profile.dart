class UserProfile {
  final String name;
  final String email;
  final String password; // In a real app, use Firebase Auth. For this portal, we store it for the custom login demo.
  final String phone;
  final String location;
  final bool isAdmin;
  final bool isJudge;

  UserProfile({
    required this.name,
    required this.email,
    required this.password,
    this.phone = "",
    this.location = "",
    this.isAdmin = false,
    this.isJudge = false,
  });

  Map<String, dynamic> toMap() {
    return {
      'name': name,
      'email': email,
      'password': password,
      'phone': phone,
      'location': location,
      'isAdmin': isAdmin,
      'isJudge': isJudge,
    };
  }

  factory UserProfile.fromMap(Map<String, dynamic> map) {
    return UserProfile(
      name: map['name'] ?? '',
      email: map['email'] ?? '',
      password: map['password'] ?? '',
      phone: map['phone'] ?? '',
      location: map['location'] ?? '',
      isAdmin: map['isAdmin'] ?? false,
      isJudge: map['isJudge'] ?? false,
    );
  }
}
