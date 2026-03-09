import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:weatherfy/core/theme_provider.dart';
import 'package:weatherfy/core/theme/theme_data.dart';
import 'package:weatherfy/presentation/app_shell.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';

void main() async {
  // Инициализируем Flutter binding
  WidgetsFlutterBinding.ensureInitialized();
  await dotenv.load();
  runApp(const ProviderScope(child: MyApp()));
}

class MyApp extends ConsumerWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final currentTheme = ref.watch(themeProvider);

    return MaterialApp(
      title: 'Weatherfy',
      theme: getThemeData(currentTheme),
      home: const AppShell(),
    );
  }
}