import 'package:flutter/material.dart';
import 'home_screen.dart';
import 'admin_panel_screen.dart';

class RoleScreen extends StatelessWidget {
  const RoleScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Select Role")),
      body: Column(
        children: [
          _card(context, "Participant", Icons.person, const HomeScreen()),
          _card(context, "Judge", Icons.gavel, const AdminPanelScreen()),
        ],
      ),
    );
  }

  Widget _card(BuildContext context, String title, IconData icon, Widget screen) {
    return GestureDetector(
      onTap: () => Navigator.push(
        context,
        MaterialPageRoute(builder: (_) => screen),
      ),
      child: Card(
        margin: const EdgeInsets.all(15),
        child: ListTile(
          leading: Icon(icon, size: 40),
          title: Text(title),
          trailing: const Icon(Icons.arrow_forward),
        ),
      ),
    );
  }
}