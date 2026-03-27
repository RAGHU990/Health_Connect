import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'core/performance/frame_timing_mixin.dart';
import 'presentation/screens/dashboard_screen.dart';
import 'presentation/screens/debug_screen.dart';
import 'presentation/screens/permissions_screen.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const ProviderScope(child: HealthConnectApp()));
}

class HealthConnectApp extends StatefulWidget {
  const HealthConnectApp({super.key});

  @override
  State<HealthConnectApp> createState() => _HealthConnectAppState();
}

class _HealthConnectAppState extends State<HealthConnectApp>
    with FrameTimingMixin<HealthConnectApp> {
  @override
  Widget build(BuildContext context) {
    const Color primary = Color(0xFF003354);
    const Color primaryContainer = Color(0xFF004A77);
    const Color secondary = Color(0xFF006A6A);
    const Color tertiary = Color(0xFF690008);
    const Color surface = Color(0xFFF7F8FC);
    const Color onSurface = Color(0xFF191C1F);
    const Color onSurfaceVariant = Color(0xFF41474F);

    final ColorScheme scheme = const ColorScheme.light(
      primary: primary,
      primaryContainer: primaryContainer,
      secondary: secondary,
      tertiary: tertiary,
      surface: surface,
      onSurface: onSurface,
      onSurfaceVariant: onSurfaceVariant,
    ).copyWith(
      surfaceContainer: const Color(0xFFEDEEF2),
      surfaceContainerLow: const Color(0xFFF3F5F8),
      surfaceContainerLowest: Colors.white,
      surfaceContainerHigh: const Color(0xFFE3E7EE),
      outlineVariant: const Color(0x26C1C7D0),
    );

    return MaterialApp(
      title: 'Health Connect Dashboard',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: scheme,
        scaffoldBackgroundColor: surface,
        useMaterial3: true,
        appBarTheme: const AppBarTheme(
          backgroundColor: Colors.transparent,
          foregroundColor: onSurface,
          elevation: 0,
          scrolledUnderElevation: 0,
          centerTitle: false,
          titleTextStyle: TextStyle(
            fontSize: 30,
            fontWeight: FontWeight.w700,
            color: onSurface,
            letterSpacing: -0.6,
          ),
        ),
        textTheme: const TextTheme(
          headlineLarge: TextStyle(
            fontSize: 42,
            fontWeight: FontWeight.w800,
            color: primary,
            height: 1.04,
            letterSpacing: -1.2,
          ),
          titleLarge: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w700,
            color: primary,
            letterSpacing: -0.2,
          ),
          bodyLarge: TextStyle(
            fontSize: 18,
            height: 1.55,
            color: onSurface,
          ),
          bodyMedium: TextStyle(
            fontSize: 16,
            height: 1.55,
            color: onSurfaceVariant,
          ),
          titleMedium: TextStyle(
            fontSize: 22,
            fontWeight: FontWeight.w700,
            color: primary,
            letterSpacing: -0.44,
          ),
          titleSmall: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.w700,
            color: primary,
            letterSpacing: -0.2,
          ),
          labelLarge: TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.w600,
            color: onSurfaceVariant,
            letterSpacing: 0.4,
          ),
          labelSmall: TextStyle(
            fontSize: 11,
            fontWeight: FontWeight.w500,
            color: onSurfaceVariant,
            letterSpacing: 1.1,
          ),
          bodySmall: TextStyle(
            fontSize: 12,
            height: 1.45,
            color: onSurfaceVariant,
            letterSpacing: 0.3,
          ),
          headlineSmall: TextStyle(
            fontSize: 30,
            fontWeight: FontWeight.w800,
            color: onSurface,
            letterSpacing: -1.2,
          ),
        ),
        filledButtonTheme: FilledButtonThemeData(
          style: FilledButton.styleFrom(
            minimumSize: const Size.fromHeight(56),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
            textStyle: const TextStyle(
              fontSize: 17,
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
        outlinedButtonTheme: OutlinedButtonThemeData(
          style: OutlinedButton.styleFrom(
            minimumSize: const Size.fromHeight(52),
            side: BorderSide.none,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
            textStyle: const TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
        switchTheme: SwitchThemeData(
          thumbColor:
              WidgetStateProperty.resolveWith((Set<WidgetState> states) {
            if (states.contains(WidgetState.selected)) {
              return const Color(0xFFFFFCF7);
            }
            return const Color(0xFFE8ECE8);
          }),
          trackColor:
              WidgetStateProperty.resolveWith((Set<WidgetState> states) {
            if (states.contains(WidgetState.selected)) {
              return secondary;
            }
            return const Color(0xFFC7D0DF);
          }),
        ),
      ),
      routes: <String, WidgetBuilder>{
        '/': (_) => const PermissionsScreen(),
        '/dashboard': (_) => const DashboardScreen(),
        if (!kReleaseMode) '/debug': (_) => const DebugScreen(),
      },
    );
  }
}
