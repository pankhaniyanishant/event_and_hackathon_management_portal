import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/hackathon_provider.dart';
import '../models/team.dart';
import '../models/score.dart';

class JudgeScoreScreen extends StatefulWidget {
  const JudgeScoreScreen({super.key});

  @override
  State<JudgeScoreScreen> createState() => _JudgeScoreScreenState();
}

class _JudgeScoreScreenState extends State<JudgeScoreScreen> {
  Team? selectedTeam;
  final clarityController = TextEditingController(text: "5");
  final techController = TextEditingController(text: "5");
  final innovationController = TextEditingController(text: "5");
  final presentationController = TextEditingController(text: "5");
  final feedbackController = TextEditingController();

  void _submitScore() {
    if (selectedTeam == null) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Please select a team")));
      return;
    }

    if (clarityController.text.isEmpty || 
        techController.text.isEmpty || 
        innovationController.text.isEmpty || 
        presentationController.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Please fill all scoring criteria!")));
      return;
    }

    double c = double.tryParse(clarityController.text) ?? -1;
    double t = double.tryParse(techController.text) ?? -1;
    double i = double.tryParse(innovationController.text) ?? -1;
    double p = double.tryParse(presentationController.text) ?? -1;

    if (c < 0 || c > 10 || t < 0 || t > 10 || i < 0 || i > 10 || p < 0 || p > 10) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Scores must be between 0 and 10!")));
      return;
    }

    final provider = Provider.of<HackathonProvider>(context, listen: false);
    final score = Score(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      teamId: selectedTeam!.id,
      judgeId: "judge_1", // Mock judge ID
      clarity: c,
      technicality: t,
      innovation: i,
      presentation: p,
      feedback: feedbackController.text,
    );

    provider.addScore(score);
    
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text("Score submitted for ${selectedTeam!.name}!")),
    );
    
    setState(() {
      selectedTeam = null;
      feedbackController.clear();
      clarityController.text = "5";
      techController.text = "5";
      innovationController.text = "5";
      presentationController.text = "5";
    });
  }

  @override
  Widget build(BuildContext context) {
    final provider = Provider.of<HackathonProvider>(context);
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      backgroundColor: isDark ? const Color(0xFF0F172A) : const Color(0xFFF8FAFC),
      appBar: AppBar(
        title: const Text("Judging Panel", style: TextStyle(fontWeight: FontWeight.bold)),
        backgroundColor: Colors.transparent,
        elevation: 0,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text("Select Team to Score", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              decoration: BoxDecoration(
                color: isDark ? Colors.white.withValues(alpha: 0.05) : Colors.white,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: isDark ? Colors.white.withValues(alpha: 0.1) : Colors.grey.shade200),
              ),
              child: DropdownButtonHideUnderline(
                child: DropdownButton<Team>(
                  value: selectedTeam,
                  hint: const Text("Choose a team"),
                  isExpanded: true,
                  dropdownColor: isDark ? const Color(0xFF1E293B) : Colors.white,
                  items: provider.teams.map((t) => DropdownMenuItem(value: t, child: Text(t.name))).toList(),
                  onChanged: (val) => setState(() => selectedTeam = val),
                ),
              ),
            ),
            
            if (selectedTeam != null) ...[
              const SizedBox(height: 32),
               const Text("Scoring Criteria (0-10)", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
               const SizedBox(height: 16),
               _scoreInput("Clarity of Problem", clarityController),
               _scoreInput("Technical Complexity", techController),
               _scoreInput("Innovation", innovationController),
               _scoreInput("Presentation Quality", presentationController),
              
              const SizedBox(height: 24),
              const Text("Judge Feedback", style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
              const SizedBox(height: 8),
              TextField(
                controller: feedbackController,
                maxLines: 3,
                decoration: InputDecoration(
                  hintText: "Enter constructive feedback...",
                  filled: true,
                  fillColor: isDark ? Colors.white.withValues(alpha: 0.05) : Colors.white,
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                ),
              ),
              
              const SizedBox(height: 32),
              SizedBox(
                width: double.infinity,
                height: 56,
                child: ElevatedButton(
                  onPressed: _submitScore,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF6366F1),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                  ),
                  child: const Text("Submit Score", style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 18)),
                ),
              ),
              
              const SizedBox(height: 48),
              const Text("Judging History", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
              const SizedBox(height: 16),
              ...provider.getScoresForTeam(selectedTeam!.id).isEmpty 
                ? [const Text("No scores submitted yet for this team.", style: TextStyle(color: Colors.grey))]
                : provider.getScoresForTeam(selectedTeam!.id).map((s) => _historyCard(s, provider)),
            ],
          ],
        ),
      ),
    );
  }

  Widget _historyCard(Score score, HackathonProvider provider) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: isDark ? Colors.white.withValues(alpha: 0.05) : Colors.white,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text("Avg Score: ${score.average.toStringAsFixed(1)}", style: const TextStyle(fontWeight: FontWeight.bold, color: Color(0xFF6366F1))),
              Text(DateTime.fromMillisecondsSinceEpoch(int.parse(score.id)).toString().split(' ')[0], style: const TextStyle(fontSize: 10, color: Colors.grey)),
            ],
          ),
          const SizedBox(height: 8),
          Text(score.feedback, style: const TextStyle(fontSize: 12, fontStyle: FontStyle.italic)),
        ],
      ),
    );
  }

  Widget _scoreInput(String label, TextEditingController controller) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Expanded(child: Text(label, style: const TextStyle(fontWeight: FontWeight.w500))),
          SizedBox(
            width: 80,
            child: TextField(
              controller: controller,
              keyboardType: TextInputType.number,
              textAlign: TextAlign.center,
              decoration: InputDecoration(
                contentPadding: const EdgeInsets.symmetric(vertical: 8),
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
