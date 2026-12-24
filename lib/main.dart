import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  runApp(const MaterialApp(home: BugListScreen()));
}

class Bug {
  Bug(this.title, this.severity, {this.isFixed = false});

  final String title;
  final String severity;
  bool isFixed;

  Map<String, dynamic> toMap() => {
    'title': title,
    'severity': severity,
    'isFixed': isFixed,
  };

  static Bug fromMap(Map<String, dynamic> map) =>
      Bug(map['title'], map['severity'], isFixed: map['isFixed']);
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

    setState(() => bugs.add(Bug(title, severity)));
    controller.clear();
    saveBugs();
  }

  @override
  void dispose() {
    controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final fixed = bugs.where((b) => b.isFixed).length;
    final counts = {
      'All': bugs.length,
      'Open': bugs.length - fixed,
      'Fixed': fixed,
    };

    final shown = bugs.where((b) {
      final matchesSearch = b.title.toLowerCase().contains(
        search.toLowerCase(),
      );
      final matchesFilter = filter == 'All' || b.isFixed == (filter == 'Fixed');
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
                  items: ['Low', 'Medium', 'High']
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
                      return CheckboxListTile(
                        key: ObjectKey(bug),
                        title: Text(bug.title),
                        subtitle: Text(
                          '${bug.severity} - ${bug.isFixed ? 'Fixed' : 'Open'}',
                        ),
                        value: bug.isFixed,
                        secondary: IconButton(
                          icon: const Icon(Icons.delete),
                          onPressed: () {
                            setState(() => bugs.remove(bug));
                            saveBugs();
                          },
                        ),
                        onChanged: (value) {
                          setState(() => bug.isFixed = value ?? false);
                          saveBugs();
                        },
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }
}
