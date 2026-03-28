import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/event.dart';
import '../models/team.dart';
import '../models/score.dart';
import '../models/support_ticket.dart';
import '../models/user_profile.dart';

class HackathonProvider with ChangeNotifier {
  late final FirebaseFirestore _db;
  bool _isFirestoreActive = false;

  List<Event> _events = [
    Event(
      id: "1",
      title: "Hackathon 2025",
      description: "Annual university hackathon challenge.",
      date: DateTime(2025, 3, 27),
      status: "Live",
      location: "Main Hall",
      evaluationDate: DateTime(2025, 3, 28),
      prizePool: "50,000",
      requirements: ["Laptop", "Team of 2-4", "Innovation"],
    ),
    Event(
      id: "2",
      title: "AI Challenge",
      description: "Solve problems with AI and ML techniques.",
      date: DateTime(2025, 4, 15),
      status: "Upcoming",
      location: "Lab Room 302",
      evaluationDate: DateTime(2025, 4, 16),
      prizePool: "25,000",
    ),
  ];

  List<Team> _teams = [
    Team(
      id: "1",
      name: "Team Alpha",
      leaderName: "Nishant",
      email: "nishant@example.com",
      phone: "1234567890",
      domain: "AI",
      projectTitle: "AI Traffic Control",
      members: ["Aryan", "Bijal", "Chetan"],
      status: "Approved",
    ),
    Team(
      id: "2",
      name: "Team Beta",
      leaderName: "Rahul",
      email: "rahul@example.com",
      phone: "9876543210",
      domain: "Web",
      projectTitle: "Student Portal Hub",
      members: ["Xyz", "Yash"],
      status: "Pending",
    ),
  ];

  List<Score> _scores = [];
  List<SupportTicket> _supportTickets = [];
  List<UserProfile> _users = [];
  List<String> _announcements = ["Welcome to the Hackathon Portal!"]; 
  List<String> _authorizedJudges = ["judge@gmail.com"]; 
  
  bool _isAdmin = false;
  bool _isJudge = false;

  // --- User Profile Data ---
  String _userName = "Hacker Participant";
  String _userEmail = "hacker@example.com";
  String _userPhone = "+1 234 567 890";
  String _userLocation = "Mumbai, India";

  // --- App Settings ---
  bool _pushNotifications = true;
  bool _emailUpdates = false;
  ThemeMode _themeMode = ThemeMode.system;

  HackathonProvider() {
    _initFirestore();
  }

  Future<void> _initFirestore() async {
    try {
      _db = FirebaseFirestore.instance;
      // Test the connection or just try to listen
      _listenToEvents();
      _listenToTeams();
      _listenToScores();
      _listenToTickets();
      _listenToAnnouncements();
      _listenToAuthorizedJudges();
      _listenToUsers();
      _isFirestoreActive = true;
    } catch (e) {
      debugPrint("Firestore not available: $e");
      _isFirestoreActive = false;
    }
  }

  void _listenToUsers() {
    try {
      _db.collection('users').snapshots().listen((snapshot) {
        _users = snapshot.docs.map((doc) => UserProfile.fromMap(doc.data())).toList();
        notifyListeners();
      }, onError: (e) => debugPrint("Error listening to users: $e"));
    } catch (e) {
      debugPrint("Users collection error: $e");
    }
  }

  void _listenToAuthorizedJudges() {
    try {
      _db.collection('authorized_judges').snapshots().listen((snapshot) {
        _authorizedJudges = snapshot.docs.map((doc) => doc.data()['email'] as String).toList();
        if (!_authorizedJudges.contains("judge@gmail.com")) {
          _authorizedJudges.add("judge@gmail.com");
        }
        notifyListeners();
      }, onError: (e) => debugPrint("Error listening to judges: $e"));
    } catch (e) {
      debugPrint("Judges collection error: $e");
    }
  }

  void _listenToEvents() {
    try {
      _db.collection('events').snapshots().listen((snapshot) {
        _events = snapshot.docs.map((doc) => Event.fromMap(doc.data(), doc.id)).toList();
        notifyListeners();
      }, onError: (e) => debugPrint("Error listening to events: $e"));
    } catch (e) {
      debugPrint("Events collection error: $e");
    }
  }

  void _listenToTeams() {
    try {
      _db.collection('teams').snapshots().listen((snapshot) {
        _teams = snapshot.docs.map((doc) => Team.fromMap(doc.data(), doc.id)).toList();
        notifyListeners();
      }, onError: (e) => debugPrint("Error listening to teams: $e"));
    } catch (e) {
      debugPrint("Teams collection error: $e");
    }
  }

  void _listenToScores() {
    try {
      _db.collection('scores').snapshots().listen((snapshot) {
        _scores = snapshot.docs.map((doc) => Score.fromMap(doc.data(), doc.id)).toList();
        notifyListeners();
      }, onError: (e) => debugPrint("Error listening to scores: $e"));
    } catch (e) {
      debugPrint("Scores collection error: $e");
    }
  }

  void _listenToTickets() {
    try {
      _db.collection('support_tickets').snapshots().listen((snapshot) {
        _supportTickets = snapshot.docs.map((doc) => SupportTicket.fromMap(doc.data(), doc.id)).toList();
        notifyListeners();
      }, onError: (e) => debugPrint("Error listening to tickets: $e"));
    } catch (e) {
      debugPrint("Tickets collection error: $e");
    }
  }

  void _listenToAnnouncements() {
    try {
      _db.collection('announcements').orderBy('timestamp', descending: true).snapshots().listen((snapshot) {
        _announcements = snapshot.docs.map((doc) => doc.data()['message'] as String).toList();
        notifyListeners();
      }, onError: (e) => debugPrint("Error listening to announcements: $e"));
    } catch (e) {
      debugPrint("Announcements collection error: $e");
    }
  }

  List<Event> get events => _events;
  List<Team> get teams => _teams;
  List<Score> get scores => _scores;
  List<SupportTicket> get supportTickets => _supportTickets;
  List<String> get announcements => _announcements;
  
  bool get isAdmin => _isAdmin;
  bool get isJudge => _isJudge || _authorizedJudges.any((e) => e.toLowerCase() == _userEmail.toLowerCase());

  List<String> get authorizedJudges => _authorizedJudges;

  Future<void> addAuthorizedJudge(String email, String password) async {
    final lowerEmail = email.toLowerCase();
    final snapshot = await _db.collection('authorized_judges').where('email', isEqualTo: lowerEmail).get();
    if (snapshot.docs.isEmpty) {
      await _db.collection('authorized_judges').add({'email': lowerEmail});
      
      // Also create a user profile so they can login immediately
      await registerUser(UserProfile(
        name: "Judge",
        email: lowerEmail,
        password: password,
        isJudge: true,
      ));
    }
  }

  Future<void> removeAuthorizedJudge(String email) async {
    final snapshot = await _db.collection('authorized_judges').where('email', isEqualTo: email.toLowerCase()).get();
    for (var doc in snapshot.docs) {
      await _db.collection('authorized_judges').doc(doc.id).delete();
    }
  }

  String get userName => _userName;
  String get userEmail => _userEmail;
  String get userPhone => _userPhone;
  String get userLocation => _userLocation;

  bool get pushNotifications => _pushNotifications;
  bool get emailUpdates => _emailUpdates;
  ThemeMode get themeMode => _themeMode;

  void setThemeMode(ThemeMode mode) {
    _themeMode = mode;
    notifyListeners();
  }

  void setRole({bool admin = false, bool judge = false}) {
    _isAdmin = admin;
    _isJudge = judge;
    
    if (admin) {
      _userName = "Admin User";
      _userEmail = "admin@gmail.com";
    } else if (judge) {
      _userName = "Judge One";
      _userEmail = "judge@gmail.com";
    } else {
      _userName = "Hacker Participant";
      _userEmail = "hacker@example.com";
    }
    notifyListeners();
  }

  Future<void> updateProfile({String? name, String? email, String? phone, String? location}) async {
    final oldEmail = _userEmail;
    if (name != null) _userName = name;
    if (email != null) _userEmail = email;
    if (phone != null) _userPhone = phone;
    if (location != null) _userLocation = location;
    
    if (_isFirestoreActive) {
      final updateData = <String, dynamic>{};
      if (name != null) updateData['name'] = name;
      if (email != null) updateData['email'] = email;
      if (phone != null) updateData['phone'] = phone;
      if (location != null) updateData['location'] = location;

      if (updateData.isNotEmpty) {
        await _db.collection('users').doc(oldEmail).update(updateData);
      }
    }
    notifyListeners();
  }

  void updatePassword(String newPassword) {
    notifyListeners();
  }

  void togglePushNotifications(bool value) {
    _pushNotifications = value;
    notifyListeners();
  }

  void toggleEmailUpdates(bool value) {
    _emailUpdates = value;
    notifyListeners();
  }

  // --- User Auth & Profile ---
  Future<bool> registerUser(UserProfile profile) async {
    if (_isFirestoreActive) {
      try {
        await _db.collection('users').doc(profile.email).set(profile.toMap());
        return true;
      } catch (e) {
        debugPrint("Registration error: $e");
        return false;
      }
    } else {
      _users.add(profile);
      notifyListeners();
      return true;
    }
  }

  Future<bool> loginUser(String email, String password) async {
    UserProfile? user;
    
    if (_isFirestoreActive) {
      try {
        final doc = await _db.collection('users').doc(email).get();
        if (doc.exists) {
          user = UserProfile.fromMap(doc.data() as Map<String, dynamic>);
        }
      } catch (e) {
        debugPrint("Login query error: $e");
      }
    } else {
      user = _users.firstWhere((u) => u.email == email, orElse: () => throw Exception("User not found"));
    }

    if (user != null && user.password == password) {
      _userName = user.name;
      _userEmail = user.email;
      _userPhone = user.phone;
      _userLocation = user.location;
      _isAdmin = user.isAdmin || user.email == "admin@gmail.com";
      _isJudge = user.isJudge || _authorizedJudges.contains(user.email);
      notifyListeners();
      return true;
    }
    
    // Fallback for hardcoded admin/judge if no user found in DB
    if (email == "admin@gmail.com" && password == "admin123") {
      setRole(admin: true);
      return true;
    } else if (email == "judge@gmail.com" && password == "judge123") {
      setRole(judge: true);
      return true;
    }

    return false;
  }

  // --- Event Management ---
  Future<void> addEvent(Event event) async {
    if (_isFirestoreActive) {
      await _db.collection('events').add(event.toMap());
    } else {
      _events.add(event);
      notifyListeners();
    }
  }

  Future<void> updateEvent(String id, Event updatedEvent) async {
    if (_isFirestoreActive) {
      await _db.collection('events').doc(id).update(updatedEvent.toMap());
    } else {
      final index = _events.indexWhere((e) => e.id == id);
      if (index != -1) {
        _events[index] = updatedEvent;
        notifyListeners();
      }
    }
  }

  Future<void> deleteEvent(String id) async {
    if (_isFirestoreActive) {
      await _db.collection('events').doc(id).delete();
    } else {
      _events.removeWhere((e) => e.id == id);
      notifyListeners();
    }
  }

  Future<void> sendAnnouncement(String message) async {
    if (_isFirestoreActive) {
      await _db.collection('announcements').add({
        'message': message,
        'timestamp': FieldValue.serverTimestamp(),
      });
    } else {
      _announcements.insert(0, message);
      notifyListeners();
    }
  }

  // --- Team Management ---
  Future<void> addTeam(Team team) async {
    if (_isFirestoreActive) {
      try {
        await _db.collection('teams').add(team.toMap());
      } catch (e) {
        debugPrint("Add team error: $e");
        throw Exception("Failed to store team data: $e");
      }
    } else {
      _teams.add(team);
      notifyListeners();
    }
  }

  Future<void> updateTeam(String id, Team updatedTeam) async {
    if (_isFirestoreActive) {
      await _db.collection('teams').doc(id).update(updatedTeam.toMap());
    } else {
      final index = _teams.indexWhere((t) => t.id == id);
      if (index != -1) {
        _teams[index] = updatedTeam;
        notifyListeners();
      }
    }
  }

  Future<void> deleteTeam(String id) async {
    if (_isFirestoreActive) {
      await _db.collection('teams').doc(id).delete();
    } else {
      _teams.removeWhere((t) => t.id == id);
      notifyListeners();
    }
  }

  Future<void> updateTeamStatus(String teamId, String status) async {
    if (_isFirestoreActive) {
      await _db.collection('teams').doc(teamId).update({'status': status});
    } else {
      final index = _teams.indexWhere((t) => t.id == teamId);
      if (index != -1) {
        _teams[index] = Team(
          id: _teams[index].id,
          name: _teams[index].name,
          leaderName: _teams[index].leaderName,
          email: _teams[index].email,
          phone: _teams[index].phone,
          domain: _teams[index].domain,
          projectTitle: _teams[index].projectTitle,
          members: _teams[index].members,
          status: status,
          requirementResponses: _teams[index].requirementResponses,
        );
        notifyListeners();
      }
    }
  }

  // --- Scoring ---
  Future<void> addScore(Score score) async {
    if (_isFirestoreActive) {
      await _db.collection('scores').add(score.toMap());
    } else {
      _scores.add(score);
      notifyListeners();
    }
  }

  List<Score> getScoresForTeam(String teamId) {
    return _scores.where((s) => s.teamId == teamId).toList();
  }

  double getAverageScore(String teamId) {
    final teamScores = getScoresForTeam(teamId);
    if (teamScores.isEmpty) return 0.0;
    double sum = 0;
    for (var s in teamScores) {
      sum += s.average;
    }
    return sum / teamScores.length;
  }

  // --- Support ---
  Future<void> createTicket(SupportTicket ticket) async {
    if (_isFirestoreActive) {
      await _db.collection('support_tickets').add(ticket.toMap());
    } else {
      _supportTickets.add(ticket);
      notifyListeners();
    }
  }

  Future<void> addMessageToTicket(String ticketId, SupportMessage message) async {
    if (_isFirestoreActive) {
      await _db.collection('support_tickets').doc(ticketId).update({
        'messages': FieldValue.arrayUnion([message.toMap()])
      });
    } else {
      final index = _supportTickets.indexWhere((t) => t.id == ticketId);
      if (index != -1) {
        _supportTickets[index].messages.add(message);
        notifyListeners();
      }
    }
  }

  Future<void> resolveTicket(String ticketId) async {
    if (_isFirestoreActive) {
      await _db.collection('support_tickets').doc(ticketId).update({'isResolved': true});
    } else {
      final index = _supportTickets.indexWhere((t) => t.id == ticketId);
      if (index != -1) {
        _supportTickets[index].isResolved = true;
        notifyListeners();
      }
    }
  }

  // --- Seeding ---
  Future<void> seedDatabase() async {
    if (!_isFirestoreActive) {
      throw Exception("Firebase not initialized. Cannot seed database.");
    }

    // Seed Events
    for (var event in _events) {
      await _db.collection('events').doc(event.id).set(event.toMap());
    }

    // Seed Teams
    for (var team in _teams) {
      await _db.collection('teams').doc(team.id).set(team.toMap());
    }

    // Seed Announcements
    for (var msg in _announcements) {
      await _db.collection('announcements').add({
        'message': msg,
        'timestamp': FieldValue.serverTimestamp(),
      });
    }

    // Seed Authorized Judges
    for (var email in _authorizedJudges) {
      await addAuthorizedJudge(email, "judge123");
    }
  }
}
