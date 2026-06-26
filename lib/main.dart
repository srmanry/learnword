import 'package:flutter/material.dart';
import 'services/progress_service.dart';
import 'app.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await ProgressService().init();
  runApp(const WordLearnApp());
}
