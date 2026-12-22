import 'package:flutter/material.dart';

import 'app.dart';
import 'data/local_storage_repository.dart';
import 'state/calendar_controller.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final controller = CalendarController(LocalStorageRepository());
  await controller.load();
  runApp(CalendarCraftApp(controller: controller));
}
