import 'package:flutter/material.dart';
import 'package:get/get.dart';

import 'screens/bug_list_screen.dart';

void main() {
  runApp(GetMaterialApp(
    debugShowCheckedModeBanner: false,
    home: BugListScreen(),
  ));
}