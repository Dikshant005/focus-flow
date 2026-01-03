import 'package:flutter/material.dart';
import 'package:focus_flow/models/activity_model.dart';
import 'package:focus_flow/models/activity_type.dart';
import 'package:focus_flow/models/session_model.dart';
import 'package:focus_flow/views/home_screen.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:focus_flow/services/notification_service.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:focus_flow/ui/colors.dart';


Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Timezone database and notification service init
  await NotificationService().init();

  if (await Permission.notification.isDenied) {
    await Permission.notification.request();
  }

  await Hive.initFlutter();

  Hive.registerAdapter(ActivityAdapter());
  Hive.registerAdapter(ActivityTypeAdapter());
  Hive.registerAdapter(SessionAdapter());

  await Hive.openBox<Activity>('activities');
  await Hive.openBox<Session>('sessions');

  runApp(const MyApp());
}


class MyApp extends StatefulWidget {
  const MyApp({super.key});

  @override
  State<MyApp> createState() => _MyAppState();
}

class _MyAppState extends State<MyApp> {
  ThemeMode _themeMode = ThemeMode.system;

  void _handleThemeChanged(ThemeMode mode) {
    setState(() => _themeMode = mode);
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Focus Flow',
      theme: ThemeData.light().copyWith(
        colorScheme: ThemeData.light().colorScheme.copyWith(primary: kPrimarySwatch),
        appBarTheme: const AppBarTheme(backgroundColor: kPrimary),
      ),
      darkTheme: ThemeData.dark().copyWith(
        colorScheme: ThemeData.dark().colorScheme.copyWith(primary: kPrimaryVariant),
        appBarTheme: const AppBarTheme(backgroundColor: kAppBarDark),
      ),
      themeMode: _themeMode,
      home: HomeScreen(initialThemeMode: _themeMode, onThemeModeChanged: _handleThemeChanged),
    );
  }
}
