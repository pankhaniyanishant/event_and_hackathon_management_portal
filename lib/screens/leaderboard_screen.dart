import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/hackathon_provider.dart';
import '../models/team.dart';

class LeaderboardScreen extends StatelessWidget {
  const LeaderboardScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final provider = Provider.of<HackathonProvider>(context);
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    // Calculate rankings
    final teamsWithScores = provider.teams.map((team) {
      return {
        'team': team,
        'score': provider.getAverageScore(team.id),
      };
    }).toList();

    // Sort by score descending
    teamsWithScores.sort((a, b) => (b['score'] as double).compareTo(a['score'] as double));

    return Scaffold(
      backgroundColor: isDark ? const Color(0xFF0F172A) : const Color(0xFFF8FAFC),
      appBar: AppBar(
        title: const Text("Leaderboard", style: TextStyle(fontWeight: FontWeight.bold)),
        backgroundColor: Colors.transparent,
        elevation: 0,
      ),
      body: Column(
        children: [
          const SizedBox(height: 24),
          // Podium for Top 3
          if (teamsWithScores.length >= 3)
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  _podiumItem(context, teamsWithScores[1], "2", 80, Colors.grey),
                  _podiumItem(context, teamsWithScores[0], "1", 120, Colors.amber),
                  _podiumItem(context, teamsWithScores[2], "3", 70, Colors.brown),
                ],
              ),
            ),
          
          const SizedBox(height: 40),
          Expanded(
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              decoration: BoxDecoration(
                color: isDark ? Colors.white.withValues(alpha: 0.02) : Colors.white,
                borderRadius: const BorderRadius.vertical(top: Radius.circular(32)),
              ),
              child: ListView.builder(
                padding: const EdgeInsets.only(top: 24),
                itemCount: teamsWithScores.length,
                itemBuilder: (context, index) {
                  final item = teamsWithScores[index];
                  final team = item['team'] as Team;
                  final score = item['score'] as double;
                  
                  return _rankTile(context, team, score, index + 1);
                },
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _podiumItem(BuildContext context, Map<String, dynamic> item, String rank, double height, Color color) {
    final team = item['team'] as Team;
    final score = item['score'] as double;

    return Column(
      children: [
        CircleAvatar(
          radius: 30,
          backgroundColor: color.withValues(alpha: .2),
          child: Text(team.name[0], style: TextStyle(color: color, fontWeight: FontWeight.bold, fontSize: 24)),
        ),
        const SizedBox(height: 12),
        Text(team.name, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
        Text(score.toStringAsFixed(1), style: TextStyle(color: color, fontWeight: FontWeight.w600)),
        const SizedBox(height: 12),
        Container(
          width: 60,
          height: height,
          decoration: BoxDecoration(
            gradient: LinearGradient(colors: [color, color.withValues(alpha: 0.6)], begin: Alignment.topCenter, end: Alignment.bottomCenter),
            borderRadius: const BorderRadius.vertical(top: Radius.circular(12)),
          ),
          child: Center(child: Text(rank, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 24))),
        ),
      ],
    );
  }

  Widget _rankTile(BuildContext context, Team team, double score, int rank) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: isDark ? Colors.white.withValues(alpha: 0.05) : Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          if (!isDark) BoxShadow(color: Colors.black.withValues(alpha: 0.02), blurRadius: 4),
        ],
      ),
      child: Row(
        children: [
          Text("#$rank", style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18, color: Color(0xFF6366F1))),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(team.name, style: const TextStyle(fontWeight: FontWeight.bold)),
                Text(team.projectTitle, style: const TextStyle(fontSize: 12, color: Colors.grey)),
              ],
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            decoration: BoxDecoration(color: const Color(0xFF6366F1).withValues(alpha: 0.1), borderRadius: BorderRadius.circular(8)),
            child: Text(
              score.toStringAsFixed(1),
              style: const TextStyle(color: Color(0xFF6366F1), fontWeight: FontWeight.bold),
            ),
          ),
        ],
      ),
    );
  }
}