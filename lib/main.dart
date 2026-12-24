import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  runApp(
    const MaterialApp(debugShowCheckedModeBanner: false, home: BugListScreen()),
  );
}

const severities = ['Low', 'Medium', 'High'];
const statuses = ['Open', 'In Progress', 'Fixed'];

class Bug {
  Bug({
    required this.title,
    required this.severity,
    this.status = 'Open',
    this.description = '',
    this.steps = '',
  });

  final String title;
  final String severity;
  final String status;
  final String description;
  final String steps;

  Map<String, dynamic> toMap() => {
    'title': title,
    'severity': severity,
    'status': status,
    'description': description,
    'steps': steps,
  };

  // Also reads bugs saved by the older version of the app
  static Bug fromMap(Map<String, dynamic> map) => Bug(
    title: map['title'],
    severity: map['severity'],
    status: map['status'] ?? (map['isFixed'] == true ? 'Fixed' : 'Open'),
    description: map['description'] ?? '',
    steps: map['steps'] ?? '',
  );
}

class BugListScreen extends StatefulWidget {
  const BugListScreen({super.key});

  @override
  State<BugListScreen> createState() => _BugListScreenState();
}

class _BugListScreenState extends State<BugListScreen> {
  final List<Bug> bugs = [];
  final TextEditingController controller = TextEditingController();
  String severity = 'Low';
  String search = '';
  String filter = 'All';

  @override
  void initState() {
    super.initState();
    loadBugs();
  }

  Future<void> loadBugs() async {
    final prefs = await SharedPreferences.getInstance();
    final saved = prefs.getStringList('bugs') ?? [];
    if (!mounted) return;
    setState(() {
      bugs.clear();
      bugs.addAll(saved.map((text) => Bug.fromMap(jsonDecode(text))));
    });
  }

  Future<void> saveBugs() async {
    final prefs = await SharedPreferences.getInstance();
    final data = bugs.map((bug) => jsonEncode(bug.toMap())).toList();
    await prefs.setStringList('bugs', data);
  }

  void addBug() {
    final title = controller.text.trim();
    if (title.isEmpty) return;

    setState(() => bugs.add(Bug(title: title, severity: severity)));
    controller.clear();
    saveBugs();
  }

  // Open the details screen and replace the bug if it was edited
  Future<void> openBug(Bug bug) async {
    final updated = await Navigator.push<Bug>(
      context,
      MaterialPageRoute(builder: (_) => BugDetailScreen(bug: bug)),
    );
    if (updated == null || !mounted) return;

    setState(() => bugs[bugs.indexOf(bug)] = updated);
    saveBugs();
  }

  Color statusColor(String status) {
    if (status == 'Fixed') return Colors.green;
    if (status == 'In Progress') return Colors.orange;
    return Colors.red;
  }

  @override
  void dispose() {
    controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final counts = {
      'All': bugs.length,
      for (final s in statuses) s: bugs.where((b) => b.status == s).length,
    };

    final shown = bugs.where((b) {
      final matchesSearch = b.title.toLowerCase().contains(
        search.toLowerCase(),
      );
      final matchesFilter = filter == 'All' || b.status == filter;
      return matchesSearch && matchesFilter;
    }).toList();

    return Scaffold(
      appBar: AppBar(title: const Text('Bug Tracker')),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(12),
            child: Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: controller,
                    decoration: const InputDecoration(labelText: 'Bug title'),
                    onSubmitted: (_) => addBug(),
                  ),
                ),
                const SizedBox(width: 12),
                DropdownButton<String>(
                  value: severity,
                  items: severities
                      .map((s) => DropdownMenuItem(value: s, child: Text(s)))
                      .toList(),
                  onChanged: (value) => setState(() => severity = value!),
                ),
                IconButton(icon: const Icon(Icons.add), onPressed: addBug),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12),
            child: TextField(
              decoration: const InputDecoration(
                labelText: 'Search bugs',
                prefixIcon: Icon(Icons.search),
              ),
              onChanged: (value) => setState(() => search = value),
            ),
          ),
          const SizedBox(height: 12),
          Wrap(
            spacing: 8,
            children: counts.entries
                .map(
                  (e) => ChoiceChip(
                    label: Text('${e.key} (${e.value})'),
                    selected: filter == e.key,
                    onSelected: (_) => setState(() => filter = e.key),
                  ),
                )
                .toList(),
          ),
          Expanded(
            child: shown.isEmpty
                ? const Center(child: Text('No bugs found'))
                : ListView.builder(
                    itemCount: shown.length,
                    itemBuilder: (context, index) {
                      final bug = shown[index];
                      return ListTile(
                        key: ObjectKey(bug),
                        leading: Icon(
                          Icons.bug_report,
                          color: statusColor(bug.status),
                        ),
                        title: Text(bug.title),
                        subtitle: Text('${bug.severity} - ${bug.status}'),
                        trailing: IconButton(
                          icon: const Icon(Icons.delete),
                          onPressed: () {
                            setState(() => bugs.remove(bug));
                            saveBugs();
                          },
                        ),
                        onTap: () => openBug(bug),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }
}

class BugDetailScreen extends StatefulWidget {
  const BugDetailScreen({super.key, required this.bug});

  final Bug bug;

  @override
  State<BugDetailScreen> createState() => _BugDetailScreenState();
}

class _BugDetailScreenState extends State<BugDetailScreen> {
  late final TextEditingController titleController;
  late final TextEditingController descriptionController;
  late final TextEditingController stepsController;
  late String severity;
  late String status;

  @override
  void initState() {
    super.initState();
    titleController = TextEditingController(text: widget.bug.title);
    descriptionController = TextEditingController(text: widget.bug.description);
    stepsController = TextEditingController(text: widget.bug.steps);
    severity = widget.bug.severity;
    status = widget.bug.status;
  }

  @override
  void dispose() {
    titleController.dispose();
    descriptionController.dispose();
    stepsController.dispose();
    super.dispose();
  }

  void save() {
    final title = titleController.text.trim();
    if (title.isEmpty) {
      ScaffoldMessenger.of(context)
          .showSnackBar(const SnackBar(content: Text('Title cannot be empty')));
      return;
    }

    // Send the edited bug back to the list screen
    Navigator.pop(
      context,
      Bug(
        title: title,
        severity: severity,
        status: status,
        description: descriptionController.text.trim(),
        steps: stepsController.text.trim(),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Bug Details')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          TextField(
            controller: titleController,
            decoration: const InputDecoration(labelText: 'Title'),
          ),
          const SizedBox(height: 16),
          DropdownButtonFormField<String>(
            value: severity,
            decoration: const InputDecoration(labelText: 'Severity'),
            items: severities
                .map((s) => DropdownMenuItem(value: s, child: Text(s)))
                .toList(),
            onChanged: (value) => setState(() => severity = value!),
          ),
          const SizedBox(height: 16),
          DropdownButtonFormField<String>(
            value: status,
            decoration: const InputDecoration(labelText: 'Status'),
            items: statuses
                .map((s) => DropdownMenuItem(value: s, child: Text(s)))
                .toList(),
            onChanged: (value) => setState(() => status = value!),
          ),
          const SizedBox(height: 16),
          TextField(
            controller: descriptionController,
            maxLines: 3,
            decoration: const InputDecoration(
              labelText: 'Description',
              border: OutlineInputBorder(),
            ),
          ),
          const SizedBox(height: 16),
          TextField(
            controller: stepsController,
            maxLines: 5,
            decoration: const InputDecoration(
              labelText: 'Steps to reproduce',
              hintText: '1. Open the app\n2. Tap Login\n3. Nothing happens',
              border: OutlineInputBorder(),
            ),
          ),
          const SizedBox(height: 24),
          FilledButton(onPressed: save, child: const Text('Save changes')),
        ],
      ),
    );
  }
}
