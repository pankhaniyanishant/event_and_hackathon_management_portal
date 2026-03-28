import 'package:flutter/material.dart';

class AnimatedCard extends StatelessWidget {
  final String title;

  const AnimatedCard({super.key, required this.title});

  @override
  Widget build(BuildContext context) {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 300),
      curve: Curves.easeInOut,
      child: Card(
        elevation: 10,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
        ),
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Text(title),
        ),
      ),
    );
  }
}