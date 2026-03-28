import 'package:flutter/material.dart';
import 'dart:ui';
import 'package:provider/provider.dart';
import '../providers/hackathon_provider.dart';
import '../models/event.dart';
import '../models/team.dart';

class RegisterScreen extends StatefulWidget {
  final Event? event;
  const RegisterScreen({super.key, this.event});

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final _formKey = GlobalKey<FormState>();

  final teamName = TextEditingController();
  final leaderName = TextEditingController();
  final email = TextEditingController();
  final phone = TextEditingController();
  final projectTitle = TextEditingController();
  
  // Member Controllers
  final member1 = TextEditingController();
  final member2 = TextEditingController();
  final member3 = TextEditingController();

  // Dynamic Requirement Controllers
  final Map<String, TextEditingController> requirementControllers = {};

  @override
  void initState() {
    super.initState();
    final provider = Provider.of<HackathonProvider>(context, listen: false);
    
    // Auto-fill from logged-in user
    if (provider.userEmail != "hacker@example.com") {
      leaderName.text = provider.userName;
      email.text = provider.userEmail;
      phone.text = provider.userPhone;
    }

    if (widget.event != null) {
      for (var req in widget.event!.requirements) {
        requirementControllers[req] = TextEditingController();
      }
    }
  }

  @override
  void dispose() {
    for (var controller in requirementControllers.values) {
      controller.dispose();
    }
    super.dispose();
  }

  String domain = "AI";
  final List<String> domains = ["AI", "Web", "App", "IoT", "Blockchain"];

  void submit() async {
    if (_formKey.currentState!.validate()) {
      final provider = Provider.of<HackathonProvider>(context, listen: false);
      
      // Enforce login for team registration
      if (provider.userEmail == "hacker@example.com" && provider.userName == "Hacker Participant") {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("Please login first to register your team!")),
        );
        return;
      }

      final members = <String>[];
      if (member1.text.isNotEmpty) members.add(member1.text);
      if (member2.text.isNotEmpty) members.add(member2.text);
      if (member3.text.isNotEmpty) members.add(member3.text);

      final Map<String, String> responses = {};
      requirementControllers.forEach((key, controller) {
        responses[key] = controller.text;
      });

      final newTeam = Team(
        id: DateTime.now().millisecondsSinceEpoch.toString(),
        name: teamName.text,
        leaderName: leaderName.text,
        email: email.text,
        phone: phone.text,
        domain: domain,
        projectTitle: projectTitle.text,
        members: members,
        requirementResponses: responses,
      );

      try {
        await provider.addTeam(newTeam);
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: const Text("Team Registered Successfully!"),
              backgroundColor: const Color(0xFF10B981),
              behavior: SnackBarBehavior.floating,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
            ),
          );
          Navigator.pop(context);
        }
      } catch (e) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text("Error: ${e.toString()}"),
              backgroundColor: Colors.redAccent,
              behavior: SnackBarBehavior.floating,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
            ),
          );
        }
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0F172A),
      appBar: AppBar(
        title: const Text("Register Team", style: TextStyle(fontWeight: FontWeight.bold)),
        backgroundColor: Colors.transparent,
        elevation: 0,
        centerTitle: true,
      ),
      extendBodyBehindAppBar: false,
      body: Stack(
        children: [
          Positioned(
            top: 50,
            right: -100,
            child: Container(
              width: 250,
              height: 250,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: RadialGradient(
                  colors: [
                    const Color(0xFF8B5CF6).withValues(alpha: 0.4),
                    Colors.transparent,
                  ],
                ),
              ),
            ),
          ),
          
          SafeArea(
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
              physics: const BouncingScrollPhysics(),
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      "Join the Challenge",
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 32,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      "Fill out team details for validation",
                      style: TextStyle(
                        color: Colors.white.withValues(alpha: 0.6),
                        fontSize: 16,
                      ),
                    ),
                    if (widget.event?.prizePool != null && widget.event!.prizePool!.isNotEmpty) ...[
                      const SizedBox(height: 24),
                      Container(
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: const Color(0xFFF59E0B).withValues(alpha: 0.1),
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(color: const Color(0xFFF59E0B).withValues(alpha: 0.3)),
                        ),
                        child: Row(
                          children: [
                            const Icon(Icons.emoji_events_rounded, color: Color(0xFFF59E0B)),
                            const SizedBox(width: 12),
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const Text("Challenge Prize Pool", style: TextStyle(color: Colors.white70, fontSize: 12)),
                                Text("₹${widget.event!.prizePool}", style: const TextStyle(color: Color(0xFFF59E0B), fontSize: 20, fontWeight: FontWeight.bold)),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ],
                    const SizedBox(height: 32),

                    ClipRRect(
                      borderRadius: BorderRadius.circular(24),
                      child: BackdropFilter(
                        filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
                        child: Container(
                          padding: const EdgeInsets.all(24),
                          decoration: BoxDecoration(
                            color: Colors.white.withValues(alpha: 0.05),
                            borderRadius: BorderRadius.circular(24),
                            border: Border.all(color: Colors.white.withValues(alpha: 0.1)),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              _buildField("Team Name", teamName, Icons.group_work_rounded),
                              const SizedBox(height: 20),
                              
                              _buildField("Leader Name", leaderName, Icons.person_rounded),
                              const SizedBox(height: 20),
                              
                              _buildField("Email Address", email, Icons.email_rounded, inputType: TextInputType.emailAddress),
                              const SizedBox(height: 20),
                              
                              _buildField("Phone Number", phone, Icons.phone_rounded, inputType: TextInputType.phone),
                              const SizedBox(height: 20),
                              
                              _buildDropdown(),
                              const SizedBox(height: 20),
                              
                              _buildField("Project Title", projectTitle, Icons.lightbulb_outline_rounded),
                              
                              if (requirementControllers.isNotEmpty) ...[
                                const SizedBox(height: 32),
                                const Text(
                                  "Challenge Specific Requirements",
                                  style: TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold),
                                ),
                                const SizedBox(height: 16),
                                ...requirementControllers.entries.map((req) => Padding(
                                  padding: const EdgeInsets.only(bottom: 20),
                                  child: _buildField(req.key, req.value, Icons.extension_rounded),
                                )),
                              ],
                            ],
                          ),
                        ),
                      ),
                    ),
                    
                    const SizedBox(height: 32),
                    const Text(
                      "Team Members",
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 16),
                    
                    _buildMemberField("Member 1 Name (Optional)", member1),
                    _buildMemberField("Member 2 Name (Optional)", member2),
                    _buildMemberField("Member 3 Name (Optional)", member3),
                    
                    const SizedBox(height: 40),
                    
                    SizedBox(
                      width: double.infinity,
                      height: 56,
                      child: ElevatedButton(
                        onPressed: submit,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFF6366F1),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(16),
                          ),
                          elevation: 10,
                          shadowColor: const Color(0xFF6366F1).withValues(alpha: 0.5),
                        ),
                        child: const Text(
                          "Complete Registration",
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                            letterSpacing: 1,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 40),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildField(String label, TextEditingController controller, IconData icon, {TextInputType inputType = TextInputType.text}) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: TextStyle(color: Colors.white.withValues(alpha: 0.9), fontWeight: FontWeight.w500),
        ),
        const SizedBox(height: 8),
        TextFormField(
          controller: controller,
          keyboardType: inputType,
          style: const TextStyle(color: Colors.white),
          validator: (val) {
            if (val == null || val.isEmpty) return "Required field";
            if (label == "Email Address" && !val.contains("@")) return "Invalid email";
            return null;
          },
          decoration: InputDecoration(
            hintText: "Enter $label",
            hintStyle: TextStyle(color: Colors.white.withValues(alpha: 0.3)),
            prefixIcon: Icon(icon, color: Colors.white.withValues(alpha: 0.5)),
            filled: true,
            fillColor: Colors.black.withValues(alpha: 0.2),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(16),
              borderSide: BorderSide.none,
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(16),
              borderSide: const BorderSide(color: Color(0xFF6366F1), width: 1.5),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildDropdown() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          "Project Domain",
          style: TextStyle(color: Colors.white.withValues(alpha: 0.9), fontWeight: FontWeight.w500),
        ),
        const SizedBox(height: 8),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          decoration: BoxDecoration(
            color: Colors.black.withValues(alpha: 0.2),
            borderRadius: BorderRadius.circular(16),
          ),
          child: DropdownButtonHideUnderline(
            child: DropdownButton<String>(
              value: domain,
              isExpanded: true,
              dropdownColor: const Color(0xFF1E293B),
              icon: Icon(Icons.keyboard_arrow_down_rounded, color: Colors.white.withValues(alpha: 0.5)),
              style: const TextStyle(color: Colors.white, fontSize: 16),
              items: domains.map((e) => DropdownMenuItem(value: e, child: Text(e))).toList(),
              onChanged: (val) {
                if (val != null) setState(() => domain = val);
              },
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildMemberField(String hint, TextEditingController controller) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: TextFormField(
        controller: controller,
        style: const TextStyle(color: Colors.white),
        decoration: InputDecoration(
          hintText: hint,
          hintStyle: TextStyle(color: Colors.white.withValues(alpha: 0.3)),
          prefixIcon: Icon(Icons.person_outline_rounded, color: Colors.white.withValues(alpha: 0.5)),
          filled: true,
          fillColor: Colors.white.withValues(alpha: 0.05),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(16),
            borderSide: BorderSide(color: Colors.white.withValues(alpha: 0.1)),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(16),
            borderSide: const BorderSide(color: Color(0xFF6366F1), width: 1.5),
          ),
        ),
      ),
    );
  }
}