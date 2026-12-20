import 'package:flutter/material.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:venuemate_app/core/app.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await Supabase.initialize(
    url: 'https://ektztagtxzognquawodp.supabase.co',
    anonKey: 'eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJzdXBhYmFzZSIsInJlZiI6ImVrdHp0YWd0eHpvZ25xdWF3b2RwIiwicm9sZSI6ImFub24iLCJpYXQiOjE3NzU1NDc4MDgsImV4cCI6MjA5MTEyMzgwOH0.FdCjz8cVT9q41EpdkTqRtqUTQ4x9K8KSy9Q-eONEZig',
  );

  runApp(
    const ProviderScope(
      child: VenueMateApp(),
    ),
  );
}
