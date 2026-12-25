import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../models/bug.dart';

class BugController extends GetxController {
  // .obs makes a value "observable": screens update when it changes
  final bugs = <Bug>[].obs;
  final search = ''.obs;
  final filter = 'All'.obs;
  final severity = 'Low'.obs;
  final isSearching = false.obs;
  final titleController = TextEditingController();

  StreamSubscription<User?>? _authSub;
  StreamSubscription<QuerySnapshot<Map<String, dynamic>>>? _bugSub;
  CollectionReference<Map<String, dynamic>>? _collection;

  @override
  void onInit() {
    super.onInit();
    // Reload the bugs whenever someone logs in or out
    _authSub = FirebaseAuth.instance.authStateChanges().listen(_onUser);
  }

  @override
  void onClose() {
    _authSub?.cancel();
    _bugSub?.cancel();
    titleController.dispose();
    super.onClose();
  }

  void _onUser(User? user) {
    _bugSub?.cancel();
    _bugSub = null;

    if (user == null) {
      _collection = null;
      bugs.clear();
      return;
    }

    // Each user's bugs live in users/<uid>/bugs
    _collection = FirebaseFirestore.instance
        .collection('users')
        .doc(user.uid)
        .collection('bugs');

    _bugSub = _collection!
        .orderBy('createdAt', descending: true)
        .snapshots()
        .listen((snapshot) {
          bugs.assignAll(
            snapshot.docs.map((d) => Bug.fromMap(d.data(), id: d.id)),
          );
        }, onError: (_) => Get.snackbar('Error', 'Could not load your bugs'));
  }

  Future<void> _run(Future<dynamic> Function() action) async {
    try {
      await action();
    } on FirebaseException {
      Get.snackbar('Error', 'Could not save. Check your connection.');
    }
  }

  void toggleSearch() {
    isSearching.toggle();
    if (!isSearching.value) search.value = '';
  }

  void addBug() {
    final col = _collection;
    final title = titleController.text.trim();
    if (col == null || title.isEmpty) return;

    final bug = Bug(title: title, severity: severity.value);
    titleController.clear();
    _run(
      () => col.add({
        ...bug.toMap(),
        'createdAt': DateTime.now().millisecondsSinceEpoch,
      }),
    );
  }

  void updateBug(Bug old, Bug updated) {
    final col = _collection;
    if (col == null || old.id.isEmpty) return;

    _run(() => col.doc(old.id).update(updated.toMap()));
  }

  void deleteBug(Bug bug) {
    final col = _collection;
    if (col == null || bug.id.isEmpty) return;

    _run(() => col.doc(bug.id).delete());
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
