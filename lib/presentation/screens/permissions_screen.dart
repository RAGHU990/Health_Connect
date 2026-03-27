import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:health/health.dart';

import '../../core/constants/app_constants.dart';

class PermissionsScreen extends StatefulWidget {
  const PermissionsScreen({super.key});

  @override
  State<PermissionsScreen> createState() => _PermissionsScreenState();
}

class _PermissionsScreenState extends State<PermissionsScreen>
    with WidgetsBindingObserver {
  static const MethodChannel _systemChannel =
      MethodChannel(AppConstants.systemChannelName);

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
  bool _statusIsSuccess = false;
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
      _statusIsSuccess = false;
      _statusMessage = switch (status) {
        HealthConnectSdkStatus.sdkAvailable => null,
        HealthConnectSdkStatus.sdkUnavailable =>
          'Health Connect is missing on this device. Open the Play Store flow, install it, then come back here.',
        HealthConnectSdkStatus.sdkUnavailableProviderUpdateRequired =>
          'Health Connect is installed but needs an update before permissions can be requested.',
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
        _statusIsSuccess = false;
        _statusMessage =
            'Health Connect is not available yet. Install or update it and try again.';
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
        final bool opened = await _openHealthConnectStore();
        if (!mounted) {
          return;
        }

        setState(() {
          _isLoading = false;
          _statusIsSuccess = opened;
          _statusMessage = opened
              ? 'Play Store should be open now. Install or update Health Connect, return to the app, then tap Check Again.'
              : 'We could not open Play Store automatically. Search for "Health Connect" manually, then return here.';
        });

        if (!opened) {
          _showSnackBar(
            'Could not open the Play Store automatically.',
            error: true,
          );
        }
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
        _statusIsSuccess = false;
      });
      if (granted) {
        _navigateToDashboard();
      } else {
        _showSnackBar(
          'Permissions were denied. You can retry without leaving the app.',
          error: true,
        );
      }
    } catch (_) {
      if (!mounted) {
        return;
      }
      setState(() => _isLoading = false);
      _statusIsSuccess = false;
      _showSnackBar(
        'Something went wrong while opening the permission flow.',
        error: true,
      );
    }
  }

  Future<bool> _openHealthConnectStore() async {
    try {
      final bool? opened = await _systemChannel.invokeMethod<bool>(
        'openHealthConnectStore',
      );
      return opened ?? false;
    } on PlatformException {
      return false;
    }
  }

  void _showSnackBar(String message, {required bool error}) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(message),
          backgroundColor:
              error ? const Color(0xFF8D3B2F) : const Color(0xFF1B5E57),
          behavior: SnackBarBehavior.floating,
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

  String get _summaryTitle {
    if (_statusIsSuccess) {
      return 'Store opened';
    }
    if (_sdkStatus == HealthConnectSdkStatus.sdkUnavailable) {
      return 'Install Health Connect';
    }
    if (_sdkStatus ==
        HealthConnectSdkStatus.sdkUnavailableProviderUpdateRequired) {
      return 'Update Health Connect';
    }
    return 'Ready to request access';
  }

  String get _summaryBody {
    if (_statusIsSuccess) {
      return 'Complete the install or update in Play Store, then return here. We will re-check the status automatically when the app resumes.';
    }
    if (_sdkStatus == HealthConnectSdkStatus.sdkUnavailable) {
      return 'This device needs Health Connect before we can ask for steps and heart-rate permissions.';
    }
    if (_sdkStatus ==
        HealthConnectSdkStatus.sdkUnavailableProviderUpdateRequired) {
      return 'Health Connect is present, but the installed version is too old for permission requests.';
    }
    return 'The app only reads steps and heart rate. Data stays on-device and you can revoke access later from Health Connect.';
  }

  bool get _summaryBlocking => _hasBlockingSdkIssue && !_statusIsSuccess;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Health Permissions',
          style: TextStyle(fontSize: 22, fontWeight: FontWeight.w700),
        ),
      ),
      body: DecoratedBox(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: <Color>[
              Color(0xFFF8F4EC),
              Color(0xFFF2F7F1),
              Color(0xFFE8F1EE),
            ],
          ),
        ),
        child: SafeArea(
          top: false,
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(20, 8, 20, 28),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(
                  'Setup',
                  style: Theme.of(context).textTheme.labelLarge?.copyWith(
                        letterSpacing: 0.8,
                        color: const Color(0xFF6A7A74),
                      ),
                ),
                const SizedBox(height: 8),
                _StatusSummaryCard(
                  title: _summaryTitle,
                  body: _summaryBody,
                  blocking: _summaryBlocking,
                  success: _statusIsSuccess,
                ),
                const SizedBox(height: 16),
                _PermissionPanel(
                  stepsGranted: _stepsGranted,
                  heartRateGranted: _heartRateGranted,
                  blockedBySdk: _hasBlockingSdkIssue,
                ),
                if (_statusMessage != null) ...<Widget>[
                  const SizedBox(height: 12),
                  _InlineNotice(
                    message: _statusMessage!,
                    success: _statusIsSuccess,
                    highlight: _hasBlockingSdkIssue,
                  ),
                ],
                const SizedBox(height: 18),
                FilledButton.icon(
                  onPressed: _isLoading ? null : _requestPermissions,
                  icon: _isLoading
                      ? const SizedBox.square(
                          dimension: 18,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : Icon(
                          _hasBlockingSdkIssue
                              ? Icons.open_in_new_rounded
                              : Icons.health_and_safety_outlined,
                        ),
                  label: Text(_primaryButtonLabel),
                ),
                if (_hasBlockingSdkIssue) ...<Widget>[
                  const SizedBox(height: 10),
                  Row(
                    children: <Widget>[
                      Expanded(
                        child: OutlinedButton.icon(
                          onPressed: _isLoading ? null : _configure,
                          icon: const Icon(Icons.refresh_rounded),
                          label: const Text('Check Again'),
                        ),
                      ),
                    ],
                  ),
                ],
                if (kDebugMode) ...<Widget>[
                  const SizedBox(height: 14),
                  Center(
                    child: TextButton.icon(
                      onPressed: _navigateToDashboard,
                      icon: const Icon(Icons.bug_report_outlined),
                      label: const Text('Preview dashboard in debug'),
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }

  String get _primaryButtonLabel {
    return switch (_sdkStatus) {
      HealthConnectSdkStatus.sdkUnavailable => 'Open Health Connect in Store',
      HealthConnectSdkStatus.sdkUnavailableProviderUpdateRequired =>
        'Update Health Connect',
      _ => 'Request Permissions',
    };
  }
}

class _StatusSummaryCard extends StatelessWidget {
  const _StatusSummaryCard({
    required this.title,
    required this.body,
    required this.blocking,
    required this.success,
  });

  final String title;
  final String body;
  final bool blocking;
  final bool success;

  @override
  Widget build(BuildContext context) {
    final List<Color> colors = success
        ? const <Color>[Color(0xFFDFF3EB), Color(0xFFF9FFFC)]
        : blocking
            ? const <Color>[Color(0xFFF9E8D7), Color(0xFFFFF8EF)]
            : const <Color>[Color(0xFFDCEEE7), Color(0xFFFFFBF6)];
    final Color borderColor = success
        ? const Color(0xFF7BB59E)
        : blocking
            ? const Color(0xFFE1A15A)
            : const Color(0xFFBFD7CF);
    final Color iconColor = success
        ? const Color(0xFF1B7A62)
        : blocking
            ? const Color(0xFF9A4F1F)
            : Colors.white;

    return DecoratedBox(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(24),
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: colors,
        ),
        border: Border.all(color: borderColor),
        boxShadow: const <BoxShadow>[
          BoxShadow(
            color: Color(0x120F172A),
            blurRadius: 18,
            offset: Offset(0, 10),
          ),
        ],
      ),
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Container(
              width: 44,
              height: 44,
              decoration: BoxDecoration(
                color: success
                    ? const Color(0xFFE9F7F1)
                    : blocking
                        ? const Color(0xFFFBE7D3)
                        : const Color(0xFF0F766E),
                borderRadius: BorderRadius.circular(14),
              ),
              child: Icon(
                success
                    ? Icons.check_circle_outline_rounded
                    : blocking
                        ? Icons.health_and_safety_outlined
                        : Icons.favorite,
                color: iconColor,
                size: 24,
              ),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Text(title, style: Theme.of(context).textTheme.titleMedium),
                  const SizedBox(height: 8),
                  Text(body, style: Theme.of(context).textTheme.bodyMedium),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _PermissionPanel extends StatelessWidget {
  const _PermissionPanel({
    required this.stepsGranted,
    required this.heartRateGranted,
    required this.blockedBySdk,
  });

  final bool stepsGranted;
  final bool heartRateGranted;
  final bool blockedBySdk;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.88),
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: const Color(0xFFD4DFD7)),
        boxShadow: const <BoxShadow>[
          BoxShadow(
            color: Color(0x0E0F172A),
            blurRadius: 18,
            offset: Offset(0, 10),
          ),
        ],
      ),
      child: Padding(
        padding: const EdgeInsets.all(6),
        child: Column(
          children: <Widget>[
            _PermissionRow(
              label: 'Steps',
              icon: Icons.directions_walk_rounded,
              granted: stepsGranted,
              blockedBySdk: blockedBySdk,
            ),
            const Divider(height: 1),
            _PermissionRow(
              label: 'Heart Rate',
              icon: Icons.favorite_rounded,
              granted: heartRateGranted,
              blockedBySdk: blockedBySdk,
            ),
          ],
        ),
      ),
    );
  }
}

class _PermissionRow extends StatelessWidget {
  const _PermissionRow({
    required this.label,
    required this.icon,
    required this.granted,
    required this.blockedBySdk,
  });

  final String label;
  final IconData icon;
  final bool granted;
  final bool blockedBySdk;

  @override
  Widget build(BuildContext context) {
    final Color accent = granted
        ? const Color(0xFF0F766E)
        : blockedBySdk
            ? const Color(0xFFB86B28)
            : const Color(0xFF7A8B85);
    final String status = granted
        ? 'Access granted'
        : blockedBySdk
            ? 'Waiting for Health Connect'
            : 'Ready to request';

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
      child: Row(
        children: <Widget>[
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              color: accent.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(14),
            ),
            child: Icon(icon, color: accent),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(label, style: Theme.of(context).textTheme.titleSmall),
                const SizedBox(height: 3),
                Text(status, style: Theme.of(context).textTheme.bodySmall),
              ],
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            decoration: BoxDecoration(
              color: accent.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(999),
            ),
            child: Text(
              granted
                  ? 'Granted'
                  : blockedBySdk
                      ? 'Pending'
                      : 'Needed',
              style: TextStyle(
                color: accent,
                fontWeight: FontWeight.w700,
                fontSize: 12,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _InlineNotice extends StatelessWidget {
  const _InlineNotice({
    required this.message,
    required this.success,
    required this.highlight,
  });

  final String message;
  final bool success;
  final bool highlight;

  @override
  Widget build(BuildContext context) {
    final Color accent = success
        ? const Color(0xFF1B7A62)
        : highlight
            ? const Color(0xFFB86B28)
            : const Color(0xFF0F766E);

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(
        color: success
            ? const Color(0xFFE8F5F0)
            : highlight
                ? const Color(0xFFFFF5E8)
                : const Color(0xFFE8F5F1),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: accent.withValues(alpha: 0.45)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Icon(
            success
                ? Icons.check_circle_outline_rounded
                : highlight
                    ? Icons.info_outline_rounded
                    : Icons.check_circle_outline,
            color: accent,
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              message,
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: const Color(0xFF30413B),
                  ),
            ),
          ),
        ],
      ),
    );
  }
}
