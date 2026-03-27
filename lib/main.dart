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
    final ColorScheme scheme = ColorScheme.fromSeed(
      seedColor: const Color(0xFF0F766E),
      brightness: Brightness.light,
    ).copyWith(
      surface: const Color(0xFFFFFCF7),
      surfaceContainerHighest: const Color(0xFFF0F4EF),
      primary: const Color(0xFF0F766E),
      secondary: const Color(0xFFCC6B49),
    );

    return MaterialApp(
      title: 'Health Connect Dashboard',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: scheme,
        scaffoldBackgroundColor: const Color(0xFFF6F3EC),
        useMaterial3: true,
        appBarTheme: const AppBarTheme(
          backgroundColor: Colors.transparent,
          foregroundColor: Color(0xFF132A24),
          elevation: 0,
          scrolledUnderElevation: 0,
          centerTitle: false,
          titleTextStyle: TextStyle(
            fontSize: 28,
            fontWeight: FontWeight.w700,
            color: Color(0xFF132A24),
            letterSpacing: -0.8,
          ),
        ),
        textTheme: const TextTheme(
          bodyLarge: TextStyle(
            fontSize: 18,
            height: 1.5,
            color: Color(0xFF2E3C38),
          ),
          bodyMedium: TextStyle(
            fontSize: 16,
            height: 1.45,
            color: Color(0xFF50615B),
          ),
          titleMedium: TextStyle(
            fontSize: 24,
            fontWeight: FontWeight.w700,
            color: Color(0xFF132A24),
            letterSpacing: -0.6,
          ),
          titleSmall: TextStyle(
            fontSize: 17,
            fontWeight: FontWeight.w700,
            color: Color(0xFF132A24),
          ),
          labelLarge: TextStyle(
            fontSize: 15,
            fontWeight: FontWeight.w600,
            color: Color(0xFF5C6D67),
          ),
          bodySmall: TextStyle(
            fontSize: 13,
            height: 1.35,
            color: Color(0xFF677A73),
          ),
          headlineSmall: TextStyle(
            fontSize: 32,
            fontWeight: FontWeight.w800,
            color: Color(0xFF132A24),
            letterSpacing: -1.2,
          ),
        ),
        filledButtonTheme: FilledButtonThemeData(
          style: FilledButton.styleFrom(
            minimumSize: const Size.fromHeight(56),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(18),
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
            side: const BorderSide(color: Color(0xFFBFCFCA)),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(18),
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
              return const Color(0xFF0F766E);
            }
            return const Color(0xFFB8C3BF);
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
