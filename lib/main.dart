import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'providers/theme_provider.dart';
import 'services/lottery_service.dart';
import 'screens/splash_screen.dart';
import 'screens/home_page.dart';
import 'screens/create_lottery_page.dart';
import 'screens/go_live_page.dart';
import 'screens/profile_page.dart';
import 'screens/settings_page.dart';
import 'screens/winners_page.dart';

void main() {
  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => LotteryService()),
        ChangeNotifierProvider(create: (_) => ThemeProvider()),
      ],
      child: const MyApp(),
    ),
  );
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    final themeProvider = Provider.of<ThemeProvider>(context);

    return MaterialApp(
      debugShowCheckedModeBanner: false,

      title: "Luxury Car Lottery",

      theme: ThemeData.light(),
      darkTheme: ThemeData.dark(),
      themeMode: themeProvider.themeMode,

      initialRoute: '/',
      routes: {
        '/': (context) => const AnimatedSplashScreen(),
        '/home': (context) => const HomePage(),
        '/createLottery': (context) => const CreateLotteryPage(),
        '/goLive': (context) => const GoLivePage(),
        '/profile': (context) => const ProfilePage(),
        '/settings': (context) => const SettingsPage(),
        '/winners': (context) => const WinnersPage(),
      },
    );
  }
}
