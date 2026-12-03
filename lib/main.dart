import 'package:flutter/material.dart';
import 'services/api_service.dart';
import 'views/login_screen.dart';
import 'views/home_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Api.initialize();
  runApp(const CornFarmApp());
}

class CornFarmApp extends StatelessWidget {
  const CornFarmApp({super.key});

  static const _primary = Color(0xFF245C43);
  static const _accent = Color(0xFFDDAE43);

  ThemeData _theme(Brightness brightness) {
    final isDark = brightness == Brightness.dark;
    final scheme = ColorScheme.fromSeed(
      seedColor: _primary,
      brightness: brightness,
      surface: isDark ? const Color(0xFF151D18) : const Color(0xFFFCFDF9),
    );
    return ThemeData(
      useMaterial3: true,
      colorScheme: scheme,
      scaffoldBackgroundColor: isDark
          ? const Color(0xFF101713)
          : const Color(0xFFF3F6F0),
      visualDensity: VisualDensity.adaptivePlatformDensity,
      textTheme: ThemeData(brightness: brightness).textTheme
          .apply(
            bodyColor: isDark
                ? const Color(0xFFE7ECE7)
                : const Color(0xFF202923),
            displayColor: isDark
                ? const Color(0xFFE7ECE7)
                : const Color(0xFF202923),
          )
          .copyWith(
            headlineSmall: TextStyle(
              fontSize: 24,
              height: 1.25,
              fontWeight: FontWeight.w800,
              color: isDark ? const Color(0xFFE7ECE7) : const Color(0xFF20352A),
            ),
            titleLarge: const TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w700,
            ),
            titleMedium: const TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w700,
            ),
          ),
      appBarTheme: AppBarTheme(
        backgroundColor: isDark
            ? const Color(0xFF151D18)
            : const Color(0xFFFCFDF9),
        foregroundColor: isDark ? Colors.white : const Color(0xFF20352A),
        elevation: 0,
        scrolledUnderElevation: 1,
        toolbarHeight: 72,
        centerTitle: false,
        titleTextStyle: TextStyle(
          fontSize: 18,
          fontWeight: FontWeight.w700,
          color: isDark ? Colors.white : const Color(0xFF20352A),
        ),
      ),
      cardTheme: CardThemeData(
        color: isDark ? const Color(0xFF18221B) : const Color(0xFFFCFDF9),
        elevation: 0,
        margin: const EdgeInsets.only(bottom: 12),
        clipBehavior: Clip.antiAlias,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(18),
          side: BorderSide(
            color: isDark
                ? Colors.white.withValues(alpha: 0.08)
                : const Color(0xFFE4EAE1),
          ),
        ),
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: isDark
            ? const Color(0xFF18221B)
            : const Color(0xFFFCFDF9),
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(22)),
        titleTextStyle: TextStyle(
          color: isDark ? Colors.white : const Color(0xFF20352A),
          fontSize: 20,
          fontWeight: FontWeight.w700,
        ),
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: isDark
            ? const Color(0xFF151D18)
            : const Color(0xFFFCFDF9),
        indicatorColor: _accent.withValues(alpha: isDark ? 0.25 : 0.3),
        height: 72,
        elevation: 8,
        labelBehavior: NavigationDestinationLabelBehavior.onlyShowSelected,
        labelTextStyle: WidgetStatePropertyAll(
          TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w600,
            color: isDark ? Colors.white70 : const Color(0xFF20352A),
          ),
        ),
      ),
      navigationRailTheme: NavigationRailThemeData(
        backgroundColor: isDark
            ? const Color(0xFF151D18)
            : const Color(0xFFFCFDF9),
        indicatorColor: _accent.withValues(alpha: isDark ? 0.25 : 0.3),
        selectedIconTheme: IconThemeData(
          color: isDark ? const Color(0xFF9BCDAA) : _primary,
        ),
        selectedLabelTextStyle: TextStyle(
          color: isDark ? const Color(0xFF9BCDAA) : _primary,
          fontWeight: FontWeight.w700,
        ),
      ),
      floatingActionButtonTheme: FloatingActionButtonThemeData(
        backgroundColor: _accent,
        foregroundColor: const Color(0xFF26311E),
        elevation: 2,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: isDark ? const Color(0xFF77B58B) : _primary,
          foregroundColor: isDark ? const Color(0xFF163321) : Colors.white,
          minimumSize: const Size(48, 48),
          padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(13),
          ),
          textStyle: const TextStyle(fontWeight: FontWeight.w600),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: isDark
            ? Colors.white.withValues(alpha: 0.04)
            : const Color(0xFFF7F9F4),
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 16,
          vertical: 15,
        ),
        labelStyle: TextStyle(
          color: isDark ? Colors.white70 : const Color(0xFF59665C),
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(13),
          borderSide: BorderSide(
            color: isDark ? Colors.white24 : const Color(0xFFD8E0D6),
          ),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(13),
          borderSide: BorderSide(
            color: isDark ? Colors.white24 : const Color(0xFFD8E0D6),
          ),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(13),
          borderSide: BorderSide(
            color: isDark ? const Color(0xFF77B58B) : _primary,
            width: 1.5,
          ),
        ),
      ),
      chipTheme: ChipThemeData(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
        side: BorderSide.none,
      ),
      dividerTheme: DividerThemeData(
        color: isDark ? Colors.white12 : Colors.black12,
      ),
      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'ပြောင်းဖူးခြံ စီမံခန့်ခွဲမှု',
      debugShowCheckedModeBanner: false,
      theme: _theme(Brightness.light),
      darkTheme: _theme(Brightness.dark),
      themeMode: ThemeMode.system,
      home: const _AuthGate(),
    );
  }
}

/// Keeps farm pages behind the PHP API's locally stored JWT session.
class _AuthGate extends StatelessWidget {
  const _AuthGate();

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder(
      valueListenable: Api.authState,
      builder: (context, user, _) =>
          user == null ? const LoginScreen() : const HomeScreen(),
    );
  }
}
