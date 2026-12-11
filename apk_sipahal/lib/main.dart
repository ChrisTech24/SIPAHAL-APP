import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

import 'core/theme.dart';
import 'data/app_store.dart';
import 'pages/home_router.dart';
import 'pages/opening.dart';
import 'services/notification_service.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  if (!kIsWeb && defaultTargetPlatform == TargetPlatform.android) {
    await Firebase.initializeApp();
  }
  await AppStore.instance.init();
  await NotificationService.instance.init();
  runApp(const SipahalApp());
}

class SipahalApp extends StatelessWidget {
  const SipahalApp({super.key});

  @override
  Widget build(BuildContext context) {
    final user = AppStore.instance.currentUser;
    return MaterialApp(
      title: 'SIPAHAL',
      debugShowCheckedModeBanner: false,
      theme: buildAppTheme(),
      home: user == null ? const OpeningPage() : homeForUser(user),
    );
  }
}
