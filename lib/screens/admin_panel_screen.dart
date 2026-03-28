import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/hackathon_provider.dart';
import '../models/event.dart';
import '../models/team.dart';
import '../models/support_ticket.dart';
import 'package:fl_chart/fl_chart.dart';

class AdminPanelScreen extends StatelessWidget {
  const AdminPanelScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final provider = Provider.of<HackathonProvider>(context);
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    final pendingTeams = provider.teams.where((t) => t.status == 'Pending').toList();
    final openTickets = provider.supportTickets.where((t) => !t.isResolved).toList();

    return Scaffold(
      backgroundColor: isDark ? const Color(0xFF0F172A) : const Color(0xFFF8FAFC),
      appBar: AppBar(
        title: const Text("Admin Dashboard", style: TextStyle(fontWeight: FontWeight.bold)),
        backgroundColor: Colors.transparent,
        elevation: 0,
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh_rounded),
            onPressed: () {},
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Stats Row
            Row(
              children: [
                _statCard("Teams", provider.teams.length.toString(), Icons.groups_rounded, Colors.blue),
                const SizedBox(width: 16),
                _statCard("Pending", pendingTeams.length.toString(), Icons.hourglass_empty_rounded, Colors.orange),
              ],
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                _statCard("Tickets", provider.supportTickets.length.toString(), Icons.support_agent_rounded, Colors.purple),
                const SizedBox(width: 16),
                _statCard("Scores", provider.scores.length.toString(), Icons.star_rounded, Colors.green),
              ],
            ),
            
            const SizedBox(height: 32),
            const Text("Quick Management", style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
            const SizedBox(height: 16),
            
            _managementTile(
              context,
              "Team Management",
              "Approve or reject teams",
              Icons.how_to_reg_rounded,
              Colors.orange,
              () => _showAllTeamsSheet(context, provider),
            ),
            _managementTile(
              context,
              "Registered Teams",
              "View and edit all groups",
              Icons.people_alt_rounded,
              Colors.indigo,
              () => _showAllTeamsSheet(context, provider),
            ),
            _managementTile(
              context,
              "Support Tickets",
              "${openTickets.length} open issues",
              Icons.confirmation_num_rounded,
              Colors.purple,
              () => _showTicketsSheet(context, openTickets, provider),
            ),
            _managementTile(
              context,
              "Event Settings",
              "Manage dates & locations",
              Icons.settings_rounded,
              Colors.blueGrey,
              () => _showEventManagement(context, provider),
            ),
            _managementTile(
              context,
              "Send Announcement",
              "Broadcast to all users",
              Icons.campaign_rounded,
              Colors.redAccent,
              () => _showAnnouncementDialog(context, provider),
            ),
            _managementTile(
              context,
              "Judge Management",
              "Authorize judge emails",
              Icons.gavel_rounded,
              const Color(0xFFF59E0B),
              () => _showJudgeManagementDialog(context, provider),
            ),

            const SizedBox(height: 32),
            const Text("Domain Distribution", style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
            const SizedBox(height: 16),
            _domainChart(provider.teams),

            const SizedBox(height: 32),
            const Text("Recent System Activity", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            const SizedBox(height: 12),
            _activityItem("Score entered for Team Alpha", "2 mins ago", Icons.star, Colors.green),
            _activityItem("New support ticket: WiFi connection", "15 mins ago", Icons.error_outline, Colors.red),
            _activityItem("Team Beta registered", "1 hour ago", Icons.person_add, Colors.blue),
          ],
        ),
      ),
    );
  }

  Widget _statCard(String title, String value, IconData icon, Color color) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: color.withValues(alpha: 0.1),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: color.withValues(alpha: 0.2)),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(icon, color: color, size: 28),
            const SizedBox(height: 12),
            Text(value, style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold)),
            Text(title, style: TextStyle(color: color.withValues(alpha: 0.8), fontWeight: FontWeight.w500)),
          ],
        ),
      ),
    );
  }

  Widget _managementTile(BuildContext context, String title, String subtitle, IconData icon, Color color, VoidCallback onTap) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      child: ListTile(
        onTap: onTap,
        tileColor: isDark ? Colors.white.withValues(alpha: 0.05) : Colors.white,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        leading: Container(
          padding: const EdgeInsets.all(10),
          decoration: BoxDecoration(color: color.withValues(alpha: 0.1), shape: BoxShape.circle),
          child: Icon(icon, color: color),
        ),
        title: Text(title, style: const TextStyle(fontWeight: FontWeight.bold)),
        subtitle: Text(subtitle, style: const TextStyle(fontSize: 12)),
        trailing: const Icon(Icons.arrow_forward_ios_rounded, size: 16),
      ),
    );
  }

  Widget _activityItem(String title, String time, IconData icon, Color color) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Row(
        children: [
          Icon(icon, size: 16, color: color),
          const SizedBox(width: 12),
          Expanded(child: Text(title, style: const TextStyle(fontSize: 14))),
          Text(time, style: const TextStyle(fontSize: 12, color: Colors.grey)),
        ],
      ),
    );
  }

  void _showAllTeamsSheet(BuildContext context, HackathonProvider provider) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => DraggableScrollableSheet(
        initialChildSize: 0.8,
        maxChildSize: 0.95,
        builder: (_, scrollController) => Container(
          decoration: BoxDecoration(
            color: Theme.of(context).scaffoldBackgroundColor,
            borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
          ),
          child: Column(
            children: [
              const SizedBox(height: 12),
              Container(width: 40, height: 4, decoration: BoxDecoration(color: Colors.grey.shade300, borderRadius: BorderRadius.circular(2))),
              const Padding(
                padding: EdgeInsets.all(20),
                child: Text("All Teams Management", style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
              ),
              Expanded(
                child: ListView.builder(
                  controller: scrollController,
                  itemCount: provider.teams.length,
                  itemBuilder: (context, index) {
                    final team = provider.teams[index];
                    return ListTile(
                      title: Text(team.name, style: const TextStyle(fontWeight: FontWeight.bold)),
                      subtitle: Text("Status: ${team.status}"),
                      trailing: PopupMenuButton<String>(
                        icon: const Icon(Icons.more_vert_rounded),
                        onSelected: (String action) {
                          if (action == 'edit') {
                            _showEditTeamDialog(context, provider, team);
                          } else if (action == 'delete') {
                            provider.deleteTeam(team.id);
                          } else {
                            provider.updateTeamStatus(team.id, action);
                          }
                        },
                        itemBuilder: (context) => [
                          const PopupMenuItem(value: 'edit', child: ListTile(leading: Icon(Icons.edit_note_rounded, size: 20), title: Text("Edit"), dense: true, contentPadding: EdgeInsets.zero)),
                          const PopupMenuItem(value: 'Approved', child: ListTile(leading: Icon(Icons.check_circle_outline, color: Colors.green, size: 20), title: Text("Approve"), dense: true, contentPadding: EdgeInsets.zero)),
                          const PopupMenuItem(value: 'Rejected', child: ListTile(leading: Icon(Icons.cancel_outlined, color: Colors.red, size: 20), title: Text("Reject"), dense: true, contentPadding: EdgeInsets.zero)),
                          const PopupMenuItem(value: 'Pending', child: ListTile(leading: Icon(Icons.hourglass_empty_rounded, color: Colors.orange, size: 20), title: Text("Set Pending"), dense: true, contentPadding: EdgeInsets.zero)),
                          const PopupMenuItem(value: 'delete', child: ListTile(leading: Icon(Icons.delete_outline, color: Colors.grey, size: 20), title: Text("Delete"), dense: true, contentPadding: EdgeInsets.zero)),
                        ],
                      ),
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _showTicketsSheet(BuildContext context, List<SupportTicket> tickets, HackathonProvider provider) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => DraggableScrollableSheet(
        initialChildSize: 0.7,
        maxChildSize: 0.9,
        builder: (_, scrollController) => Container(
          decoration: BoxDecoration(
            color: Theme.of(context).scaffoldBackgroundColor,
            borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
          ),
          child: Column(
            children: [
              const SizedBox(height: 12),
              Container(width: 40, height: 4, decoration: BoxDecoration(color: Colors.grey.shade300, borderRadius: BorderRadius.circular(2))),
              const Padding(
                padding: EdgeInsets.all(20),
                child: Text("Open Support Tickets", style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
              ),
              Expanded(
                child: tickets.isEmpty 
                  ? const Center(child: Text("All tickets resolved!"))
                  : ListView.builder(
                      controller: scrollController,
                      itemCount: tickets.length,
                      itemBuilder: (context, index) {
                        final ticket = tickets[index];
                        return ListTile(
                          title: Text(ticket.subject, style: const TextStyle(fontWeight: FontWeight.bold)),
                          subtitle: Text("By: ${ticket.userName}\n${ticket.description}", style: const TextStyle(fontSize: 12)),
                          isThreeLine: true,
                          trailing: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              IconButton(
                                icon: const Icon(Icons.reply_rounded, color: Color(0xFF6366F1)),
                                onPressed: () => _showReplyDialog(context, ticket, provider),
                              ),
                              TextButton(
                                onPressed: () {
                                  provider.resolveTicket(ticket.id);
                                  Navigator.pop(context);
                                },
                                child: const Text("Resolve"),
                              ),
                            ],
                          ),
                        );
                      },
                    ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _showReplyDialog(BuildContext context, SupportTicket ticket, HackathonProvider provider) {
    final replyController = TextEditingController();
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text("Reply to ${ticket.userName}"),
        content: TextField(
          controller: replyController,
          maxLines: 4,
          decoration: const InputDecoration(hintText: "Enter your message...", border: OutlineInputBorder()),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text("Cancel")),
          ElevatedButton(
            onPressed: () {
              if (replyController.text.isNotEmpty) {
                provider.addMessageToTicket(ticket.id, SupportMessage(
                  senderId: "admin",
                  senderName: "Admin Support",
                  content: replyController.text,
                  timestamp: DateTime.now(),
                ));
                Navigator.pop(context);
                ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Reply sent!")));
              }
            },
            child: const Text("Send"),
          ),
        ],
      ),
    );
  }
  void _showEventManagement(BuildContext context, HackathonProvider provider) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => DraggableScrollableSheet(
        initialChildSize: 0.7,
        maxChildSize: 0.9,
        builder: (_, scrollController) => Container(
          decoration: BoxDecoration(
            color: Theme.of(context).scaffoldBackgroundColor,
            borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
          ),
          child: Column(
            children: [
              const SizedBox(height: 12),
              Container(width: 40, height: 4, decoration: BoxDecoration(color: Colors.grey.shade300, borderRadius: BorderRadius.circular(2))),
              Padding(
                padding: const EdgeInsets.all(20),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Expanded(child: Text("Event Management", style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold))),
                    const SizedBox(width: 8),
                    ElevatedButton.icon(
                      onPressed: () => _showAddEditEventDialog(context, provider),
                      icon: const Icon(Icons.add),
                      label: const Text("New Event"),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF6366F1),
                        foregroundColor: Colors.white,
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                      ),
                    ),
                  ],
                ),
              ),
              Expanded(
                child: ListView.builder(
                  controller: scrollController,
                  itemCount: provider.events.length,
                  itemBuilder: (context, index) {
                    final event = provider.events[index];
                    final bool isLive = event.status == "Live";
                    return ListTile(
                      leading: Icon(Icons.event, color: isLive ? Colors.green : Colors.grey),
                      title: Text(event.title),
                      subtitle: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text("${event.status} • ${event.location}"),
                          if (event.evaluationDate != null)
                            Text(
                              "Evaluation: ${event.evaluationDate!.toLocal()}".split(' ')[0],
                              style: const TextStyle(fontSize: 11, color: Colors.indigo),
                            ),
                        ],
                      ),
                      trailing: PopupMenuButton<String>(
                        icon: const Icon(Icons.more_vert_rounded),
                        onSelected: (String action) {
                          if (action == 'edit') {
                            _showAddEditEventDialog(context, provider, event: event);
                          } else if (action == 'toggle') {
                            provider.updateEvent(event.id, Event(
                              id: event.id,
                              title: event.title,
                              description: event.description,
                              date: event.date,
                              status: isLive ? "Completed" : "Live",
                              location: event.location,
                              evaluationDate: event.evaluationDate,
                              requirements: event.requirements,
                              prizePool: event.prizePool,
                            ));
                          } else if (action == 'delete') {
                            provider.deleteEvent(event.id);
                          }
                        },
                        itemBuilder: (context) => [
                          const PopupMenuItem(value: 'edit', child: ListTile(leading: Icon(Icons.edit_note_rounded, size: 20), title: Text("Edit"), dense: true, contentPadding: EdgeInsets.zero)),
                          PopupMenuItem(value: 'toggle', child: ListTile(
                            leading: Icon(isLive ? Icons.stop_circle_rounded : Icons.play_circle_fill_rounded, color: isLive ? Colors.red : Colors.green, size: 20), 
                            title: Text(isLive ? "Stop Live" : "Go Live"), dense: true, contentPadding: EdgeInsets.zero)),
                          const PopupMenuItem(value: 'delete', child: ListTile(leading: Icon(Icons.delete_outline, color: Colors.grey, size: 20), title: Text("Delete"), dense: true, contentPadding: EdgeInsets.zero)),
                        ],
                      ),
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _showAddEditEventDialog(BuildContext context, HackathonProvider provider, {Event? event}) {
    final titleController = TextEditingController(text: event?.title);
    final locController = TextEditingController(text: event?.location);
    final descController = TextEditingController(text: event?.description);
    final prizeController = TextEditingController(text: event?.prizePool);
    final reqController = TextEditingController();
    DateTime selectedDate = event?.date ?? DateTime.now();
    DateTime? evalDate = event?.evaluationDate;
    List<String> requirements = event?.requirements != null ? List.from(event!.requirements) : [];

    showDialog(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          title: Text(event == null ? "Create New Event" : "Edit Event"),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(controller: titleController, decoration: const InputDecoration(labelText: "Event Title")),
                TextField(controller: locController, decoration: const InputDecoration(labelText: "Location")),
                TextField(controller: descController, decoration: const InputDecoration(labelText: "Description")),
                TextField(controller: prizeController, decoration: const InputDecoration(labelText: "Prize Pool (Rupees)", hintText: "e.g. 50,000")),
                const SizedBox(height: 16),
                const Text("Registration Requirements", style: TextStyle(fontWeight: FontWeight.bold)),
                Row(
                  children: [
                    Expanded(child: TextField(controller: reqController, decoration: const InputDecoration(hintText: "Add Field..."))),
                    IconButton(
                      icon: const Icon(Icons.add_circle, color: Color(0xFF6366F1)),
                      onPressed: () {
                        if (reqController.text.isNotEmpty) {
                          setDialogState(() {
                            requirements.add(reqController.text);
                            reqController.clear();
                          });
                        }
                      },
                    ),
                  ],
                ),
                ...requirements.map((req) => ListTile(
                  title: Text(req, style: const TextStyle(fontSize: 14)),
                  contentPadding: EdgeInsets.zero,
                  trailing: IconButton(
                    icon: const Icon(Icons.remove_circle_outline, color: Colors.red, size: 20),
                    onPressed: () => setDialogState(() => requirements.remove(req)),
                  ),
                )),
                const Divider(),
                ListTile(
                  title: const Text("Event Date"),
                  subtitle: Text("${selectedDate.toLocal()}".split(' ')[0]),
                  trailing: const Icon(Icons.calendar_today),
                  onTap: () async {
                    final picked = await showDatePicker(
                      context: context,
                      initialDate: selectedDate,
                      firstDate: DateTime(2025),
                      lastDate: DateTime(2026),
                    );
                    if (picked != null) setDialogState(() => selectedDate = picked);
                  },
                ),
                ListTile(
                  title: const Text("Evaluation Date"),
                  subtitle: Text(evalDate == null ? "Not set" : "${evalDate!.toLocal()}".split(' ')[0]),
                  trailing: const Icon(Icons.assessment_rounded),
                  onTap: () async {
                    final picked = await showDatePicker(
                      context: context,
                      initialDate: evalDate ?? selectedDate.add(const Duration(days: 1)),
                      firstDate: DateTime(2025),
                      lastDate: DateTime(2026),
                    );
                    if (picked != null) setDialogState(() => evalDate = picked);
                  },
                ),
              ],
            ),
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(context), child: const Text("Cancel")),
            TextButton(
              onPressed: () {
                if (titleController.text.isNotEmpty) {
                  final newEvent = Event(
                    id: event?.id ?? DateTime.now().millisecondsSinceEpoch.toString(),
                    title: titleController.text,
                    description: descController.text,
                    date: selectedDate,
                    status: event?.status ?? "Upcoming",
                    location: locController.text,
                    evaluationDate: evalDate,
                    requirements: requirements,
                    prizePool: prizeController.text,
                  );
                  
                  if (event == null) {
                    provider.addEvent(newEvent);
                  } else {
                    provider.updateEvent(event.id, newEvent);
                  }
                  Navigator.pop(context);
                }
              },
              child: Text(event == null ? "Create" : "Save Changes"),
            ),
          ],
        ),
      ),
    );
  }

  void _showAnnouncementDialog(BuildContext context, HackathonProvider provider) {
    final controller = TextEditingController();
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text("Broadcast Announcement"),
        content: TextField(
          controller: controller,
          maxLines: 3,
          decoration: const InputDecoration(hintText: "Enter your message..."),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text("Cancel")),
          ElevatedButton(
            onPressed: () {
              if (controller.text.isNotEmpty) {
                provider.sendAnnouncement(controller.text);
                Navigator.pop(context);
                ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Announcement sent!")));
              }
            },
            child: const Text("Send"),
          ),
        ],
      ),
    );
  }

  Widget _domainChart(List<Team> teams) {
    if (teams.isEmpty) return const SizedBox(height: 150, child: Center(child: Text("No data available")));
    final Map<String, int> stats = {};
    for (var t in teams) {
      stats[t.domain] = (stats[t.domain] ?? 0) + 1;
    }
    final domains = stats.keys.toList();
    return Container(
      height: 200,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.05),
        borderRadius: BorderRadius.circular(20),
      ),
      child: BarChart(
        BarChartData(
          barGroups: domains.asMap().entries.map((e) {
            return BarChartGroupData(
              x: e.key,
              barRods: [
                BarChartRodData(
                  toY: stats[e.value]!.toDouble(),
                  color: const Color(0xFF6366F1),
                  width: 20,
                  borderRadius: BorderRadius.circular(4),
                ),
              ],
            );
          }).toList(),
          titlesData: FlTitlesData(
            leftTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
            rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
            topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
            bottomTitles: AxisTitles(
              sideTitles: SideTitles(
                showTitles: true,
                getTitlesWidget: (value, meta) {
                  if (value.toInt() < 0 || value.toInt() >= domains.length) return const Text("");
                  return Padding(
                    padding: const EdgeInsets.only(top: 8.0),
                    child: Text(domains[value.toInt()], style: const TextStyle(fontSize: 10, color: Colors.grey)),
                  );
                },
              ),
            ),
          ),
          gridData: const FlGridData(show: false),
          borderData: FlBorderData(show: false),
        ),
      ),
    );
  }
  void _showJudgeManagementDialog(BuildContext context, HackathonProvider provider) {
    final emailController = TextEditingController();
    final passwordController = TextEditingController();
    showDialog(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          title: const Text("Judge Management"),
          content: SizedBox(
            width: double.maxFinite,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Column(
                  children: [
                    TextField(
                      controller: emailController,
                      decoration: const InputDecoration(hintText: "Enter email...", border: OutlineInputBorder()),
                    ),
                    const SizedBox(height: 8),
                    TextField(
                      controller: passwordController,
                      obscureText: true,
                      decoration: const InputDecoration(hintText: "Set password...", border: OutlineInputBorder()),
                    ),
                    const SizedBox(height: 12),
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton.icon(
                        icon: const Icon(Icons.add_circle),
                        label: const Text("Authorize Judge"),
                        onPressed: () {
                          if (emailController.text.isNotEmpty && passwordController.text.isNotEmpty) {
                            provider.addAuthorizedJudge(emailController.text, passwordController.text);
                            emailController.clear();
                            passwordController.clear();
                            setDialogState(() {});
                          }
                        },
                      ),
                    ),
                  ],
                ),
                const Divider(height: 32),
                SizedBox(
                  height: 200,
                  child: ListView.builder(
                    itemCount: provider.authorizedJudges.length,
                    itemBuilder: (context, index) {
                      final email = provider.authorizedJudges[index];
                      return ListTile(
                        title: Text(email, style: const TextStyle(fontSize: 14)),
                        trailing: IconButton(
                          icon: const Icon(Icons.delete_outline, color: Colors.redAccent),
                          onPressed: () {
                            provider.removeAuthorizedJudge(email);
                            setDialogState(() {});
                          },
                        ),
                      );
                    },
                  ),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(context), child: const Text("Close")),
          ],
        ),
      ),
    );
  }


  void _showEditTeamDialog(BuildContext context, HackathonProvider provider, Team team) {
    final nameController = TextEditingController(text: team.name);
    final leaderController = TextEditingController(text: team.leaderName);
    final projectController = TextEditingController(text: team.projectTitle);
    String selectedDomain = team.domain;

    showDialog(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          title: const Text("Edit Team Details"),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(controller: nameController, decoration: const InputDecoration(labelText: "Team Name")),
                TextField(controller: leaderController, decoration: const InputDecoration(labelText: "Leader Name")),
                TextField(controller: projectController, decoration: const InputDecoration(labelText: "Project Title")),
                const SizedBox(height: 16),
                DropdownButton<String>(
                  value: selectedDomain,
                  isExpanded: true,
                  items: ["AI", "Web", "App", "IoT", "Blockchain"].map((d) => DropdownMenuItem(value: d, child: Text(d))).toList(),
                  onChanged: (val) {
                    if (val != null) setDialogState(() => selectedDomain = val);
                  },
                ),
              ],
            ),
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(context), child: const Text("Cancel")),
            ElevatedButton(
              onPressed: () {
                provider.updateTeam(team.id, Team(
                  id: team.id,
                  name: nameController.text,
                  leaderName: leaderController.text,
                  email: team.email,
                  phone: team.phone,
                  domain: selectedDomain,
                  projectTitle: projectController.text,
                  members: team.members,
                  status: team.status,
                  requirementResponses: team.requirementResponses,
                ));
                Navigator.pop(context);
              },
              child: const Text("Save"),
            ),
          ],
        ),
      ),
    );
  }
}