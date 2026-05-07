import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'services/hive_service.dart';
import 'utils/theme.dart';
import 'screens/home_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await SystemChrome.setPreferredOrientations([DeviceOrientation.portraitUp]);
  await HiveService.init();
  final isDark = HiveService.getSettings().get('isDarkMode', defaultValue: false) as bool;
  runApp(TrackWalletApp(isDarkMode: isDark));
}

class TrackWalletApp extends StatefulWidget {
  final bool isDarkMode;
  const TrackWalletApp({super.key, required this.isDarkMode});

  static TrackWalletAppState? of(BuildContext context) =>
      context.findAncestorStateOfType<TrackWalletAppState>();

  @override
  State<TrackWalletApp> createState() => TrackWalletAppState();
}

class TrackWalletAppState extends State<TrackWalletApp> {
  late bool _isDarkMode;

  @override
  void initState() {
    super.initState();
    _isDarkMode = widget.isDarkMode;
    _updateSystemUI();
  }

  bool get isDarkMode => _isDarkMode;

  void toggleTheme() {
    setState(() {
      _isDarkMode = !_isDarkMode;
      HiveService.getSettings().put('isDarkMode', _isDarkMode);
      _updateSystemUI();
    });
  }

  void _updateSystemUI() {
    SystemChrome.setSystemUIOverlayStyle(SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      statusBarIconBrightness: _isDarkMode ? Brightness.light : Brightness.dark,
      systemNavigationBarColor: _isDarkMode ? const Color(0xFF121212) : const Color(0xFFF7F7F7),
      systemNavigationBarIconBrightness: _isDarkMode ? Brightness.light : Brightness.dark,
    ));
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'TrackWallet Lite',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.lightTheme,
      darkTheme: AppTheme.darkTheme,
      themeMode: _isDarkMode ? ThemeMode.dark : ThemeMode.light,
      home: const HomeScreen(),
    );
  }
}
