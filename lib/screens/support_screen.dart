import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/hackathon_provider.dart';
import '../models/support_ticket.dart';

class SupportScreen extends StatefulWidget {
  const SupportScreen({super.key});

  @override
  State<SupportScreen> createState() => _SupportScreenState();
}

class _SupportScreenState extends State<SupportScreen> {
  final _subjectController = TextEditingController();
  final _descriptionController = TextEditingController();
  final _replyController = TextEditingController();

  SupportTicket? activeTicket;

  void _submitTicket() {
    if (_subjectController.text.isEmpty || _descriptionController.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Please fill in all fields")));
      return;
    }

    final provider = Provider.of<HackathonProvider>(context, listen: false);
    final ticket = SupportTicket(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      userId: "user_123",
      userName: "Participant Alpha",
      subject: _subjectController.text,
      description: _descriptionController.text,
      createdAt: DateTime.now(),
    );

    provider.createTicket(ticket);
    _subjectController.clear();
    _descriptionController.clear();
    ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Ticket submitted!")));
  }

  void _sendReply(String ticketId) {
    if (_replyController.text.isEmpty) return;
    final provider = Provider.of<HackathonProvider>(context, listen: false);
    final isAdm = provider.isAdmin || provider.isJudge;

    provider.addMessageToTicket(
      ticketId,
      SupportMessage(
        senderId: isAdm ? "admin_1" : "user_123",
        senderName: isAdm ? "Admin Staff" : "Participant Alpha",
        content: _replyController.text,
        timestamp: DateTime.now(),
      ),
    );
    _replyController.clear();
  }

  @override
  Widget build(BuildContext context) {
    final provider = Provider.of<HackathonProvider>(context);
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      backgroundColor: isDark ? const Color(0xFF0F172A) : const Color(0xFFF1F5F9),
      appBar: AppBar(
        title: Text(activeTicket == null ? "Support & Help" : activeTicket!.subject),
        leading: activeTicket != null 
          ? IconButton(icon: const Icon(Icons.arrow_back), onPressed: () => setState(() => activeTicket = null))
          : null,
      ),
      body: activeTicket == null ? _buildTicketList(provider) : _buildChat(activeTicket!),
    );
  }

  Widget _buildTicketList(HackathonProvider provider) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text("How can we help?", style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold)),
          const SizedBox(height: 24),
          if (provider.supportTickets.isNotEmpty) ...[
            const Text("Your Tickets", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            const SizedBox(height: 12),
            ...provider.supportTickets.where((t) => !t.isResolved).map((t) => _ticketCard(t)),
            const SizedBox(height: 32),
          ],
          _buildCreateForm(),
        ],
      ),
    );
  }

  Widget _buildChat(SupportTicket ticket) {
    return Column(
      children: [
        Expanded(
          child: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              _chatBubble(ticket.userName, ticket.description, ticket.createdAt, false),
              ...ticket.messages.map((m) => _chatBubble(m.senderName, m.content, m.timestamp, m.senderId == "admin_1")),
            ],
          ),
        ),
        if (!ticket.isResolved)
          _buildReplyInput(ticket.id),
      ],
    );
  }

  Widget _chatBubble(String sender, String text, DateTime time, bool isAdmin) {
    return Column(
      crossAxisAlignment: isAdmin ? CrossAxisAlignment.end : CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(left: 8, right: 8, bottom: 4),
          child: Text(sender, style: const TextStyle(fontSize: 12, color: Colors.grey)),
        ),
        Container(
          padding: const EdgeInsets.all(12),
          margin: const EdgeInsets.only(bottom: 16),
          decoration: BoxDecoration(
            color: isAdmin ? const Color(0xFF6366F1) : Colors.white.withValues(alpha: 0.1),
            borderRadius: BorderRadius.only(
              topLeft: const Radius.circular(16),
              topRight: const Radius.circular(16),
              bottomLeft: Radius.circular(isAdmin ? 16 : 0),
              bottomRight: Radius.circular(isAdmin ? 0 : 16),
            ),
          ),
          child: Text(text, style: TextStyle(color: isAdmin ? Colors.white : null)),
        ),
      ],
    );
  }

  Widget _buildReplyInput(String ticketId) {
    return Container(
      padding: const EdgeInsets.all(16),
      color: Colors.white.withValues(alpha: 0.05),
      child: Row(
        children: [
          Expanded(
            child: TextField(
              controller: _replyController,
              decoration: const InputDecoration(hintText: "Type your reply...", border: InputBorder.none),
            ),
          ),
          IconButton(
            icon: const Icon(Icons.send_rounded, color: Color(0xFF6366F1)),
            onPressed: () => _sendReply(ticketId),
          ),
        ],
      ),
    );
  }

  Widget _ticketCard(SupportTicket ticket) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: ListTile(
        title: Text(ticket.subject, style: const TextStyle(fontWeight: FontWeight.bold)),
        subtitle: Text(ticket.isResolved ? "Resolved" : "Active"),
        trailing: const Icon(Icons.chat_bubble_outline),
        onTap: () => setState(() => activeTicket = ticket),
      ),
    );
  }

  Widget _buildCreateForm() {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: isDark ? Colors.white.withValues(alpha: 0.05) : Colors.white,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text("Submit New Issue", style: TextStyle(fontWeight: FontWeight.bold)),
          const SizedBox(height: 16),
          TextField(controller: _subjectController, decoration: const InputDecoration(labelText: "Subject", border: OutlineInputBorder())),
          const SizedBox(height: 16),
          TextField(controller: _descriptionController, maxLines: 3, decoration: const InputDecoration(labelText: "Describe problem", border: OutlineInputBorder())),
          const SizedBox(height: 20),
          SizedBox(width: double.infinity, child: ElevatedButton(onPressed: _submitTicket, child: const Text("Submit"))),
        ],
      ),
    );
  }
}
