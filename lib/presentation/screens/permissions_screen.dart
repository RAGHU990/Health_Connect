import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:health/health.dart';

class PermissionsScreen extends StatefulWidget {
  const PermissionsScreen({super.key});

  @override
  State<PermissionsScreen> createState() => _PermissionsScreenState();
}

class _PermissionsScreenState extends State<PermissionsScreen>
    with WidgetsBindingObserver {
  final Health _health = Health();

  static const List<HealthDataType> _types = <HealthDataType>[
    HealthDataType.STEPS,
    HealthDataType.HEART_RATE,
  ];
  static const List<HealthDataAccess> _permissions = <HealthDataAccess>[
    HealthDataAccess.READ,
    HealthDataAccess.READ,
  ];

  bool _stepsGranted = false;
  bool _heartRateGranted = false;
  bool _isLoading = false;
  HealthConnectSdkStatus? _sdkStatus;
  String? _statusMessage;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _configure();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      _configure();
    }
  }

  Future<void> _configure() async {
    await _health.configure();
    await _checkHealthConnectAvailability();
    if (_hasBlockingSdkIssue) {
      return;
    }
    await _checkCurrentPermissions();
  }

  Future<void> _checkHealthConnectAvailability() async {
    if (!Platform.isAndroid) {
      return;
    }

    final HealthConnectSdkStatus status =
        await _health.getHealthConnectSdkStatus() ??
            HealthConnectSdkStatus.sdkUnavailable;
    if (!mounted) {
      return;
    }

    setState(() {
      _sdkStatus = status;
      _statusMessage = switch (status) {
        HealthConnectSdkStatus.sdkAvailable => null,
        HealthConnectSdkStatus.sdkUnavailable =>
          'Health Connect is not installed or not supported on this device yet.',
        HealthConnectSdkStatus.sdkUnavailableProviderUpdateRequired =>
          'Health Connect needs to be installed or updated before permissions can be requested.',
      };
    });
  }

  Future<void> _checkCurrentPermissions() async {
    bool granted = false;
    try {
      granted =
          await _health.hasPermissions(_types, permissions: _permissions) ??
              false;
    } on UnsupportedError {
      if (!mounted) {
        return;
      }
      setState(() {
        _sdkStatus ??= HealthConnectSdkStatus.sdkUnavailable;
        _statusMessage =
            'Health Connect is not available on this device yet. Install or update it and try again.';
      });
      return;
    }

    if (!mounted) {
      return;
    }
    setState(() {
      _stepsGranted = granted;
      _heartRateGranted = granted;
    });
    if (granted) {
      _navigateToDashboard();
    }
  }

  Future<void> _requestPermissions() async {
    setState(() => _isLoading = true);
    try {
      if (_hasBlockingSdkIssue) {
        await _health.installHealthConnect();
        if (!mounted) {
          return;
        }
        setState(() => _isLoading = false);
        return;
      }

      final bool granted = await _health.requestAuthorization(
        _types,
        permissions: _permissions,
      );
      if (!mounted) {
        return;
      }
      setState(() {
        _stepsGranted = granted;
        _heartRateGranted = granted;
        _isLoading = false;
      });
      if (granted) {
        _navigateToDashboard();
      } else {
        _showDenialBanner();
      }
    } catch (_) {
      if (!mounted) {
        return;
      }
      setState(() => _isLoading = false);
      _showDenialBanner();
    }
  }

  void _showDenialBanner() {
    ScaffoldMessenger.of(context)
      ..hideCurrentMaterialBanner()
      ..showMaterialBanner(
        MaterialBanner(
          content: const Text(
            'Permissions denied. You can retry without leaving the app.',
          ),
          actions: <Widget>[
            TextButton(
              onPressed: () {
                ScaffoldMessenger.of(context).hideCurrentMaterialBanner();
                _requestPermissions();
              },
              child: const Text('Retry'),
            ),
            TextButton(
              onPressed: () =>
                  ScaffoldMessenger.of(context).hideCurrentMaterialBanner(),
              child: const Text('Dismiss'),
            ),
          ],
        ),
      );
  }

  void _navigateToDashboard() {
    Navigator.of(context).pushReplacementNamed('/dashboard');
  }

  bool get _hasBlockingSdkIssue =>
      Platform.isAndroid &&
      _sdkStatus != null &&
      _sdkStatus != HealthConnectSdkStatus.sdkAvailable;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Health Permissions')),
      body: SafeArea(
        child: LayoutBuilder(
          builder: (BuildContext context, BoxConstraints constraints) {
            return SingleChildScrollView(
              padding: const EdgeInsets.all(24),
              child: ConstrainedBox(
                constraints: BoxConstraints(minHeight: constraints.maxHeight),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(
                      'Grant Health Connect access to steps and heart rate so the app can keep the dashboard live.',
                      style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                            height: 1.45,
                          ),
                    ),
                    const SizedBox(height: 24),
                    _PermissionTile(
                      label: 'Steps',
                      granted: _stepsGranted,
                      blockedBySdk: _hasBlockingSdkIssue,
                    ),
                    const SizedBox(height: 12),
                    _PermissionTile(
                      label: 'Heart Rate',
                      granted: _heartRateGranted,
                      blockedBySdk: _hasBlockingSdkIssue,
                    ),
                    if (_statusMessage != null) ...<Widget>[
                      const SizedBox(height: 16),
                      _StatusCard(
                        title: _hasBlockingSdkIssue
                            ? 'Health Connect Required'
                            : 'Permission Status',
                        message: _statusMessage!,
                      ),
                    ],
                    const SizedBox(height: 24),
                    SizedBox(
                      width: double.infinity,
                      child: FilledButton(
                        onPressed: _isLoading ? null : _requestPermissions,
                        child: _isLoading
                            ? const SizedBox.square(
                                dimension: 18,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                ),
                              )
                            : Text(_primaryButtonLabel),
                      ),
                    ),
                    if (_hasBlockingSdkIssue) ...<Widget>[
                      const SizedBox(height: 12),
                      SizedBox(
                        width: double.infinity,
                        child: OutlinedButton(
                          onPressed: _isLoading ? null : _configure,
                          child: const Text('Check Again'),
                        ),
                      ),
                    ],
                    if (kDebugMode) ...<Widget>[
                      const SizedBox(height: 12),
                      DecoratedBox(
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(color: const Color(0xFFD8E5E2)),
                        ),
                        child: ListTile(
                          leading: const Icon(Icons.bug_report_outlined),
                          title: const Text('Continue in Debug'),
                          subtitle: const Text(
                            'Open the dashboard without Health Connect for local UI testing.',
                          ),
                          trailing: TextButton(
                            onPressed: _navigateToDashboard,
                            child: const Text('Open'),
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            );
          },
        ),
      ),
    );
  }

  String get _primaryButtonLabel {
    return switch (_sdkStatus) {
      HealthConnectSdkStatus.sdkUnavailable => 'Install Health Connect',
      HealthConnectSdkStatus.sdkUnavailableProviderUpdateRequired =>
        'Install or Update Health Connect',
      _ => 'Request Permissions',
    };
  }
}

class _PermissionTile extends StatelessWidget {
  const _PermissionTile({
    required this.label,
    required this.granted,
    required this.blockedBySdk,
  });

  final String label;
  final bool granted;
  final bool blockedBySdk;

  @override
  Widget build(BuildContext context) {
    final IconData icon;
    final Color iconColor;
    final String subtitle;

    if (granted) {
      icon = Icons.check_circle;
      iconColor = const Color(0xFF0F766E);
      subtitle = 'Granted';
    } else if (blockedBySdk) {
      icon = Icons.health_and_safety_outlined;
      iconColor = const Color(0xFFD97706);
      subtitle = 'Unavailable until Health Connect is ready';
    } else {
      icon = Icons.hourglass_empty_rounded;
      iconColor = const Color(0xFF6B7280);
      subtitle = 'Awaiting access';
    }

    return DecoratedBox(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFD8E5E2)),
      ),
      child: ListTile(
        leading: Icon(icon, color: iconColor),
        title: Text(label),
        subtitle: Text(subtitle),
      ),
    );
  }
}

class _StatusCard extends StatelessWidget {
  const _StatusCard({
    required this.title,
    required this.message,
  });

  final String title;
  final String message;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        color: const Color(0xFFFFF7ED),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFF59E0B)),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            const Padding(
              padding: EdgeInsets.only(top: 2),
              child: Icon(
                Icons.info_outline,
                color: Color(0xFFD97706),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Text(
                    title,
                    style: Theme.of(context).textTheme.titleSmall?.copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    message,
                    style: Theme.of(context).textTheme.bodyMedium,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
