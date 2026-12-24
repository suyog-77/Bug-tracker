import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../models/bug.dart';

class BugController extends GetxController {
  // .obs makes a value "observable": screens update when it changes
  final bugs = <Bug>[].obs;
  final search = ''.obs;
  final filter = 'All'.obs;
  final severity = 'Low'.obs;
  final isSearching = false.obs;
  final titleController = TextEditingController();

  @override
  void onInit() {
    super.onInit();
    loadBugs();
  }

  @override
  void onClose() {
    titleController.dispose();
    super.onClose();
  }

  void toggleSearch() {
    isSearching.toggle();
    if (!isSearching.value) search.value = '';
  }

  Future<void> loadBugs() async {
    final prefs = await SharedPreferences.getInstance();
    final saved = prefs.getStringList('bugs') ?? [];
    bugs.assignAll(saved.map((text) => Bug.fromMap(jsonDecode(text))));
  }

  Future<void> saveBugs() async {
    final prefs = await SharedPreferences.getInstance();
    final data = bugs.map((bug) => jsonEncode(bug.toMap())).toList();
    await prefs.setStringList('bugs', data);
  }

  void addBug() {
    final title = titleController.text.trim();
    if (title.isEmpty) return;

    bugs.add(Bug(title: title, severity: severity.value));
    titleController.clear();
    saveBugs();
  }

  void updateBug(Bug old, Bug updated) {
    final index = bugs.indexOf(old);
    if (index == -1) return;

    bugs[index] = updated;
    saveBugs();
  }

  void deleteBug(Bug bug) {
    bugs.remove(bug);
    saveBugs();
  }

  int countFor(String name) {
    if (name == 'All') return bugs.length;
    return bugs.where((b) => b.status == name).length;
  }

  List<Bug> get filtered {
    final text = search.value.toLowerCase();
    return bugs.where((b) {
      final matchesSearch = b.title.toLowerCase().contains(text);
      final matchesFilter = filter.value == 'All' || b.status == filter.value;
      return matchesSearch && matchesFilter;
    }).toList();
  }
}