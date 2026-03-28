import 'package:flutter/material.dart';
import 'dart:async';

class LiveScoreScreen extends StatefulWidget {
  const LiveScoreScreen({super.key});

  @override
  State<LiveScoreScreen> createState() => _LiveScoreScreenState();
}

class _LiveScoreScreenState extends State<LiveScoreScreen> {

  List<int> scores = [50, 60, 70, 80, 90];

  @override
  void initState() {
    super.initState();

    // Simulate real-time updates
    Timer.periodic(const Duration(seconds: 2), (timer) {
      setState(() {
        scores = scores.map((e) => e + (1)).toList();
      });
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Live Scores")),
      body: ListView.builder(
        itemCount: scores.length,
        itemBuilder: (_, i) => Card(
          margin: const EdgeInsets.all(10),
          child: ListTile(
            title: Text("Team ${i + 1}"),
            trailing: Text(
              scores[i].toString(),
              style: const TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: Colors.green,
              ),
            ),
          ),
        ),
      ),
    );
  }
}