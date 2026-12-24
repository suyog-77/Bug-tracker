import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../models/bug.dart';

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
      Get.snackbar('Missing title', 'Title cannot be empty');
      return;
    }

    // Send the edited bug back to the list screen
    Get.back(
      result: Bug(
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