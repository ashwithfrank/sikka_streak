import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'logic.dart';
import 'screens.dart';

const _key = 'challenge';
const marigold = Color(0xFFF2A900);

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(App(await SharedPreferences.getInstance()));
}

const ink = Color(0xFF2A1F4E);

ThemeData _theme(Brightness b) {
  final scheme = ColorScheme.fromSeed(seedColor: const Color(0xFF5B45A8), brightness: b);
  return ThemeData(
    colorScheme: scheme,
    appBarTheme: const AppBarTheme(centerTitle: false, scrolledUnderElevation: 0),
    navigationBarTheme: NavigationBarThemeData(
        height: 72, indicatorColor: marigold.withOpacity(.3)),
    filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
            minimumSize: const Size.fromHeight(56),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)))),
    inputDecorationTheme: InputDecorationTheme(
        filled: true,
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(16))),
  );
}

class App extends StatefulWidget {
  const App(this.prefs, {super.key});
  final SharedPreferences prefs;
  @override
  State<App> createState() => _AppState();
}

class _AppState extends State<App> with WidgetsBindingObserver {
  Challenge? c;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    final raw = widget.prefs.getString(_key);
    if (raw != null) {
      try {
        c = Challenge.fromJson(jsonDecode(raw));
      } catch (_) {
        widget.prefs.remove(_key); // unreadable data: start fresh
      }
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  // Refresh "today" when the app comes back after midnight.
  @override
  void didChangeAppLifecycleState(AppLifecycleState s) => setState(() {});

  void save(Challenge? next) {
    setState(() => c = next);
    next == null
        ? widget.prefs.remove(_key)
        : widget.prefs.setString(_key, jsonEncode(next.toJson()));
  }

  @override
  Widget build(BuildContext context) => MaterialApp(
        title: 'Sikka Streak',
        debugShowCheckedModeBanner: false,
        theme: _theme(Brightness.light),
        darkTheme: _theme(Brightness.dark),
        home: c == null ? Setup(onStart: save) : Home(c: c!, onChange: save),
      );
}
