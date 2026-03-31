import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:teste/home_page.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await Supabase.initialize(
    url: 'https://uadiojcrocuslnnbjbmc.supabase.co',
    anonKey:
        'eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJzdXBhYmFzZSIsInJlZiI6InVhZGlvamNyb2N1c2xubmJqYm1jIiwicm9sZSI6ImFub24iLCJpYXQiOjE3NzQ5OTE4ODUsImV4cCI6MjA5MDU2Nzg4NX0.2fgttV7El-6-4_Wd-0H_F2H367yO1srt0q9yjthSmw0',
  );

  runApp(const ProviderScope(child: MainApp()));
}

class MainApp extends StatelessWidget {
  const MainApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      themeMode: ThemeMode.light,
      darkTheme: ThemeData.dark(),
      home: const TodoPage(),
    );
  }
}
