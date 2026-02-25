import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import 'screens/welcome_screen.dart';
import 'theme/app_tokens.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    final base = ThemeData(useMaterial3: true);
    return GetMaterialApp(
      title: "Money Savings Goal",
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(
          seedColor: AppColors.gold,
          primary: AppColors.gold,
          secondary: AppColors.slate,
          surface: AppColors.surface,
        ),
        scaffoldBackgroundColor: AppColors.lightBg,
        textTheme: GoogleFonts.interTextTheme(base.textTheme),
        appBarTheme: const AppBarTheme(
          centerTitle: true,
          backgroundColor: AppColors.slate,
          foregroundColor: AppColors.gold,
          iconTheme: IconThemeData(color: AppColors.gold),
          titleTextStyle: TextStyle(
              color: AppColors.gold, fontSize: 18, fontWeight: FontWeight.w600),
        ),
        tabBarTheme: const TabBarThemeData(
          labelColor: AppColors.gold,
          unselectedLabelColor: Colors.white70,
          indicatorColor: AppColors.gold,
        ),
        drawerTheme: const DrawerThemeData(backgroundColor: AppColors.surface),
        floatingActionButtonTheme: const FloatingActionButtonThemeData(
          backgroundColor: AppColors.surface,
          foregroundColor: AppColors.teal,
        ),
        cardTheme: CardThemeData(
          color: AppColors.surface,
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          elevation: 2,
          shadowColor: Colors.black12,
        ),
        inputDecorationTheme: InputDecorationTheme(
          filled: true,
          fillColor: AppColors.surface,
          contentPadding:
              EdgeInsets.symmetric(horizontal: AppSpacing.base, vertical: 12),
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide:
                const BorderSide(color: AppColors.inputFocus, width: 1.6),
          ),
          floatingLabelStyle: const TextStyle(color: AppColors.inputFocus),
        ),
        dialogTheme: const DialogThemeData(
          backgroundColor: AppColors.dialogBg,
          titleTextStyle: TextStyle(
              color: AppColors.slate,
              fontSize: 18,
              fontWeight: FontWeight.w600),
        ),
        radioTheme: const RadioThemeData(
          fillColor: WidgetStatePropertyAll<Color>(AppColors.slate),
        ),
        elevatedButtonTheme: ElevatedButtonThemeData(
          style: ElevatedButton.styleFrom(
            backgroundColor: AppColors.teal,
            foregroundColor: AppColors.surface,
            shape:
                RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
            padding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.base, vertical: 10),
          ),
        ),
        textButtonTheme: TextButtonThemeData(
          style: TextButton.styleFrom(
            foregroundColor: AppColors.slate,
            backgroundColor: AppColors.surface,
            side: const BorderSide(color: Colors.black12),
            shape:
                RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
          ),
        ),
      ),
      home: const WelcomeScreen(),
    );
  }
}
