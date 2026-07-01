import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'tugas16absensifinal/providers/auth_provider.dart';
import 'tugas16absensifinal/providers/theme_provider.dart';
import 'tugas16absensifinal/providers/attendance_provider.dart';
import 'tugas16absensifinal/theme/app_theme.dart';
import 'tugas16absensifinal/screens/login_screen.dart';
import 'tugas16absensifinal/screens/dashboard_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  
  // Initialize date formatting for id_ID locale
  await initializeDateFormatting('id_ID', null);

  final authProvider = AuthProvider();
  final hasToken = await authProvider.loginWithStoredToken(); // Let's quickly add this helper

  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => ThemeProvider()),
        ChangeNotifierProvider.value(value: authProvider),
        ChangeNotifierProvider(create: (_) => AttendanceProvider()),
      ],
      child: MyApp(hasToken: hasToken),
    ),
  );
}

class MyApp extends StatelessWidget {
  final bool hasToken;
  const MyApp({super.key, required this.hasToken});

  @override
  Widget build(BuildContext context) {
    final themeProvider = Provider.of<ThemeProvider>(context);

    return MaterialApp(
      title: 'Project Absensi Amow',
      theme: AppTheme.lightTheme,
      darkTheme: AppTheme.darkTheme,
      themeMode: themeProvider.isDarkMode ? ThemeMode.dark : ThemeMode.light,
      home: hasToken ? const DashboardScreen() : const LoginScreen(),
      debugShowCheckedModeBanner: false,
    );
  }
}
