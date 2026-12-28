import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../controllers/auth_controller.dart';
import '../controllers/bug_controller.dart';
import '../models/bug.dart';
import 'bug_detail_screen.dart';
import 'dashboard_screen.dart';

Color _statusColor(String status) {
  if (status == 'Fixed') return Colors.green;
  if (status == 'In Progress') return Colors.orange;
  return Colors.red;
}

class BugListScreen extends StatelessWidget {
  BugListScreen({super.key});

  final BugController c = Get.put(BugController());
  final AuthController auth = Get.find<AuthController>();

  Future<void> openBug(Bug bug) async {
    final updated = await Get.to<Bug>(() => BugDetailScreen(bug: bug));
    if (updated != null) c.updateBug(bug, updated);
  }

  // Asks before deleting, because a deleted bug cannot be brought back
  Future<void> confirmDelete(Bug bug) async {
    final ok = await Get.dialog<bool>(
      AlertDialog(
        title: const Text('Delete bug?'),
        content: Text('"${bug.title}" will be deleted permanently.'),
        actions: [
          TextButton(
            onPressed: () => Get.back(result: false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Get.back(result: true),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
    if (ok == true) c.deleteBug(bug);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        // Small search icon on the left; it becomes ✕ while searching
        leading: Obx(
          () => IconButton(
            icon: Icon(c.isSearching.value ? Icons.close : Icons.search),
            onPressed: c.toggleSearch,
          ),
        ),
        title: Obx(() {
          if (c.isSearching.value) {
            return TextField(
              autofocus: true,
              decoration: const InputDecoration(
                hintText: 'Search bugs',
                border: InputBorder.none,
              ),
              onChanged: (value) => c.search.value = value,
            );
          }

          final name = auth.userName.value;
          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text('Bug Tracker'),
              if (name.isNotEmpty)
                Text('Hi, $name', style: const TextStyle(fontSize: 12)),
            ],
          );
        }),
        actions: [
          IconButton(
            icon: const Icon(Icons.bar_chart),
            onPressed: () => Get.to(() => const DashboardScreen()),
          ),
          IconButton(icon: const Icon(Icons.logout), onPressed: auth.logout),
        ],
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(12),
            child: Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: c.titleController,
                    decoration: const InputDecoration(labelText: 'Bug title'),
                    onSubmitted: (_) => c.addBug(),
                  ),
                ),
                const SizedBox(width: 12),
                Obx(
                  () => DropdownButton<String>(
                    value: c.severity.value,
                    items: severities
                        .map((s) => DropdownMenuItem(value: s, child: Text(s)))
                        .toList(),
                    onChanged: (value) => c.severity.value = value!,
                  ),
                ),
                IconButton(icon: const Icon(Icons.add), onPressed: c.addBug),
              ],
            ),
          ),
          Obx(
            () => Wrap(
              spacing: 8,
              children: ['All', ...statuses]
                  .map(
                    (name) => ChoiceChip(
                      label: Text('$name (${c.countFor(name)})'),
                      selected: c.filter.value == name,
                      onSelected: (_) => c.filter.value = name,
                    ),
                  )
                  .toList(),
            ),
          ),
          Expanded(
            child: Obx(() {
              final shown = c.filtered;
              if (shown.isEmpty) {
                return const Center(child: Text('No bugs found'));
              }
              return ListView.builder(
                itemCount: shown.length,
                itemBuilder: (context, index) {
                  final bug = shown[index];
                  return ListTile(
                    key: ObjectKey(bug),
                    leading: Icon(
                      Icons.bug_report,
                      color: _statusColor(bug.status),
                    ),
                    title: Text(bug.title),
                    subtitle: Text('${bug.severity} - ${bug.status}'),
                    trailing: IconButton(
                      icon: const Icon(Icons.delete),
                      onPressed: () => confirmDelete(bug),
                    ),
                    onTap: () => openBug(bug),
                  );
                },
              );
            }),
          ),
        ],
      ),
    );
  }
}
