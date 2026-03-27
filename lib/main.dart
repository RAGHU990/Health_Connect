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
    ).copyWith(surface: const Color(0xFFF7FAFC));

    return MaterialApp(
      title: 'Health Connect Dashboard',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: scheme,
        scaffoldBackgroundColor: const Color(0xFFF3F8F7),
        useMaterial3: true,
      ),
      routes: <String, WidgetBuilder>{
        '/': (_) => const PermissionsScreen(),
        '/dashboard': (_) => const DashboardScreen(),
        if (!kReleaseMode) '/debug': (_) => const DebugScreen(),
      },
    );
  }
}
