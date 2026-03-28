import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/hackathon_provider.dart';
import '../models/team.dart';
import '../models/score.dart';

class TeamDetailScreen extends StatelessWidget {
  final Team team;

  const TeamDetailScreen({super.key, required this.team});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final provider = Provider.of<HackathonProvider>(context);
    final teamScores = provider.getScoresForTeam(team.id);

    return Scaffold(
      backgroundColor: isDark ? const Color(0xFF0F172A) : const Color(0xFFF8FAFC),
      appBar: AppBar(
        title: Text(team.name, style: const TextStyle(fontWeight: FontWeight.bold)),
        backgroundColor: Colors.transparent,
        elevation: 0,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _sectionHeader("Project Overview"),
            const SizedBox(height: 16),
            _infoCard(
              context,
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(team.projectTitle, style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: Color(0xFF6366F1))),
                  const SizedBox(height: 12),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      _badge(team.domain, Colors.indigo),
                      _statusChip(team.status),
                    ],
                  ),
                  const SizedBox(height: 20),
                  const Text(
                    "This project aims to solve complex problems using modern technologies and innovative approaches.",
                    style: TextStyle(height: 1.5, fontSize: 16),
                  ),
                  if (team.requirementResponses.isNotEmpty) ...[
                    const Divider(height: 32),
                    const Text("Challenge Requirements", style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: Colors.indigo)),
                    const SizedBox(height: 12),
                    ...team.requirementResponses.entries.map((e) => Padding(
                      padding: const EdgeInsets.only(bottom: 8),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text("${e.key}: ", style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
                          Expanded(child: Text(e.value, style: const TextStyle(fontSize: 13))),
                        ],
                      ),
                    )),
                  ],
                ],
              ),
            ),
            
            if (teamScores.isNotEmpty) ...[
              const SizedBox(height: 32),
              _sectionHeader("Judge Scores (Multi-Judge Average)"),
              const SizedBox(height: 16),
              _infoCard(
                context,
                Column(
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text("Average Score", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                        Text(provider.getAverageScore(team.id).toStringAsFixed(1), style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: Color(0xFF6366F1))),
                      ],
                    ),
                    const Divider(height: 32),
                    ...teamScores.map((s) => _scoreRow(s)),
                  ],
                ),
              ),
            ],
            
            const SizedBox(height: 32),
            _sectionHeader("Team Information"),
            const SizedBox(height: 16),
            _infoCard(
              context,
              Column(
                children: [
                  _detailRow(Icons.person, "Leader", team.leaderName),
                  const Divider(height: 32),
                  _detailRow(Icons.email, "Registration Email", team.email),
                  const Divider(height: 32),
                  _detailRow(Icons.phone, "Contact Phone", team.phone),
                ],
              ),
            ),
            
            const SizedBox(height: 32),
            _sectionHeader("Team Members (${team.members.length})"),
            const SizedBox(height: 16),
            ...team.members.map((member) => _memberTile(context, member)),
            
            const SizedBox(height: 48),
          ],
        ),
      ),
    );
  }

  Widget _scoreRow(Score score) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text("Judge Score Breakdown", style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600)),
              Text(score.average.toStringAsFixed(1), style: const TextStyle(fontWeight: FontWeight.bold)),
            ],
          ),
          const SizedBox(height: 4),
          Text(score.feedback, style: const TextStyle(fontSize: 12, color: Colors.grey, fontStyle: FontStyle.italic)),
        ],
      ),
    );
  }

  Widget _statusChip(String status) {
    Color color;
    switch (status) {
      case "Approved": color = const Color(0xFF10B981); break;
      case "Pending": color = const Color(0xFFF59E0B); break;
      case "Rejected": color = const Color(0xFFEF4444); break;
      default: color = Colors.grey;
    }
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(color: color.withValues(alpha: 0.1), borderRadius: BorderRadius.circular(8)),
      child: Text(status, style: TextStyle(color: color, fontSize: 12, fontWeight: FontWeight.bold)),
    );
  }

  Widget _sectionHeader(String title) {
    return Text(
      title,
      style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold, letterSpacing: 0.5),
    );
  }

  Widget _infoCard(BuildContext context, Widget child) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: isDark ? Colors.white.withValues(alpha: 0.05) : Colors.white,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: isDark ? Colors.white.withValues(alpha: 0.1) : Colors.grey.shade200),
      ),
      child: child,
    );
  }

  Widget _detailRow(IconData icon, String label, String value) {
    return Row(
      children: [
        Container(
          padding: const EdgeInsets.all(10),
          decoration: BoxDecoration(color: const Color(0xFF6366F1).withValues(alpha: 0.1), borderRadius: BorderRadius.circular(12)),
          child: Icon(icon, color: const Color(0xFF6366F1), size: 20),
        ),
        const SizedBox(width: 16),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(label, style: const TextStyle(color: Colors.grey, fontSize: 12)),
            Text(value, style: const TextStyle(fontSize: 15, fontWeight: FontWeight.bold)),
          ],
        ),
      ],
    );
  }

  Widget _memberTile(BuildContext context, String name) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: isDark ? Colors.white.withValues(alpha: 0.03) : Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: isDark ? Colors.white.withValues(alpha: 0.05) : Colors.grey.shade100),
      ),
      child: Row(
        children: [
          CircleAvatar(
            backgroundColor: const Color(0xFF6366F1).withValues(alpha: 0.1),
            child: Text(name[0], style: const TextStyle(color: Color(0xFF6366F1), fontWeight: FontWeight.bold)),
          ),
          const SizedBox(width: 16),
          Text(name, style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 16)),
          const Spacer(),
          const Icon(Icons.verified_user_rounded, color: Colors.indigo, size: 16),
        ],
      ),
    );
  }

  Widget _badge(String text, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(color: color.withValues(alpha: 0.1), borderRadius: BorderRadius.circular(8)),
      child: Text(text, style: TextStyle(color: color, fontWeight: FontWeight.bold, fontSize: 12)),
    );
  }
}
