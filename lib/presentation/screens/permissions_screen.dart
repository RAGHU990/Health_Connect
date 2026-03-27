import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:health/health.dart';

import '../../core/constants/app_constants.dart';
import '../widgets/layout/clinical_scaffold.dart';

enum _PermissionTone {
  neutral,
  warning,
  success,
  error,
}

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
  HealthConnectSdkStatus? _sdkStatus;
  String? _statusMessage;
  _PermissionTone _statusTone = _PermissionTone.neutral;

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
          'Health Connect is missing on this device. Install it before permissions can be requested.',
        HealthConnectSdkStatus.sdkUnavailableProviderUpdateRequired =>
          'Health Connect is installed, but the current version must be updated before access can be requested.',
      };
      _statusTone = status == HealthConnectSdkStatus.sdkAvailable
          ? _PermissionTone.neutral
          : _PermissionTone.warning;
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
            'Health Connect is not available yet. Install or update it and try again.';
        _statusTone = _PermissionTone.warning;
      });
      return;
    }

    if (!mounted) {
      return;
    }
    setState(() {
      _stepsGranted = granted;
      _heartRateGranted = granted;
      if (!granted && _statusMessage == null) {
        _statusMessage = 'Some vital records are currently inaccessible.';
        _statusTone = _PermissionTone.error;
      }
      if (granted) {
        _statusMessage = null;
        _statusTone = _PermissionTone.success;
      }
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
          _statusMessage = opened
              ? 'Health Connect has been opened in Play Store. Finish the install or update, then return here and retry access.'
              : 'Play Store could not be opened automatically. Search for Health Connect manually, then return here.';
          _statusTone =
              opened ? _PermissionTone.success : _PermissionTone.error;
        });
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
        _statusMessage =
            granted ? null : 'Some vital records are currently inaccessible.';
        _statusTone = granted ? _PermissionTone.success : _PermissionTone.error;
      });
      if (granted) {
        _navigateToDashboard();
      }
    } catch (_) {
      if (!mounted) {
        return;
      }
      setState(() {
        _isLoading = false;
        _statusMessage =
            'Something went wrong while requesting Health Connect access.';
        _statusTone = _PermissionTone.error;
      });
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

  void _navigateToDashboard() {
    Navigator.of(context).pushReplacementNamed('/dashboard');
  }

  bool get _hasBlockingSdkIssue =>
      Platform.isAndroid &&
      _sdkStatus != null &&
      _sdkStatus != HealthConnectSdkStatus.sdkAvailable;

  String get _primaryButtonLabel {
    return switch (_sdkStatus) {
      HealthConnectSdkStatus.sdkUnavailable => 'Install Health Connect',
      HealthConnectSdkStatus.sdkUnavailableProviderUpdateRequired =>
        'Update Health Connect',
      _ => 'Request Permissions',
    };
  }

  String get _secondaryButtonLabel {
    if (_hasBlockingSdkIssue) {
      return 'Check Again';
    }
    return 'Retry Access';
  }

  Future<void> _handleSecondaryAction() async {
    if (_hasBlockingSdkIssue) {
      await _configure();
      return;
    }
    await _requestPermissions();
  }

  @override
  Widget build(BuildContext context) {
    return ClinicalScaffold(
      currentTab: ClinicalTab.permissions,
      onUtilityTap: _configure,
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(14, 10, 14, 12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Text(
              'Health Connect\nPermissions',
              style: Theme.of(context).textTheme.headlineLarge?.copyWith(
                    fontSize: 32,
                  ),
            ),
            const SizedBox(height: 10),
            Text(
              'Manage how data is shared between your health sensors and the central clinical database for real-time monitoring.',
              style: Theme.of(context).textTheme.bodyLarge,
            ),
            if (_statusMessage != null) ...<Widget>[
              const SizedBox(height: 20),
              _StatusBanner(
                title: _statusTone == _PermissionTone.error
                    ? 'Permission Denied'
                    : _statusTone == _PermissionTone.success
                        ? 'Action Ready'
                        : 'Health Connect Required',
                message: _statusMessage!,
                tone: _statusTone,
                actionLabel: _statusTone == _PermissionTone.error
                    ? 'Retry Access'
                    : null,
                onAction: _statusTone == _PermissionTone.error
                    ? _requestPermissions
                    : null,
              ),
            ],
            const SizedBox(height: 18),
            _PermissionCapabilityCard(
              icon: Icons.directions_walk_rounded,
              iconColor: const Color(0xFF006A6A),
              iconBackground: const Color(0xFF9BECEF),
              title: 'StepsRecord',
              description:
                  'Captures locomotion data to calculate distance, calories burned, and total activity duration.',
              granted: _stepsGranted,
              blocked: _hasBlockingSdkIssue,
            ),
            const SizedBox(height: 16),
            _PermissionCapabilityCard(
              icon: Icons.favorite_rounded,
              iconColor: const Color(0xFF690008),
              iconBackground: const Color(0xFFFFD9D7),
              title: 'HeartRateRecord',
              description:
                  'Monitors cardiac variability and pulse intervals to detect anomalies in physical exertion levels.',
              granted: _heartRateGranted,
              blocked: _hasBlockingSdkIssue,
            ),
            const SizedBox(height: 22),
            Container(
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: <Color>[Color(0xFF0B4C79), Color(0xFF003354)],
                ),
                borderRadius: BorderRadius.circular(24),
                boxShadow: const <BoxShadow>[
                  BoxShadow(
                    color: Color(0x18001933),
                    blurRadius: 24,
                    offset: Offset(0, 16),
                  ),
                ],
              ),
              padding: const EdgeInsets.fromLTRB(18, 20, 18, 18),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Text(
                    'Sync your clinical pulse across all devices.',
                    style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                          color: Colors.white,
                          fontSize: 22,
                        ),
                  ),
                  const SizedBox(height: 12),
                  Text(
                    'To provide an accurate health profile, we require high-precision access to your biometric sensors.',
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                          color: Colors.white.withValues(alpha: 0.78),
                        ),
                  ),
                  const SizedBox(height: 20),
                  FilledButton(
                    onPressed: _isLoading ? null : _requestPermissions,
                    style: FilledButton.styleFrom(
                      backgroundColor: Colors.white,
                      foregroundColor: const Color(0xFF003354),
                    ),
                    child: _isLoading
                        ? const SizedBox.square(
                            dimension: 18,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          )
                        : Text(_primaryButtonLabel),
                  ),
                  const SizedBox(height: 12),
                  FilledButton.tonal(
                    onPressed: _isLoading ? null : _handleSecondaryAction,
                    style: FilledButton.styleFrom(
                      backgroundColor: Colors.white.withValues(alpha: 0.02),
                      foregroundColor: Colors.white,
                    ),
                    child: Text(_secondaryButtonLabel),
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

class _StatusBanner extends StatelessWidget {
  const _StatusBanner({
    required this.title,
    required this.message,
    required this.tone,
    this.actionLabel,
    this.onAction,
  });

  final String title;
  final String message;
  final _PermissionTone tone;
  final String? actionLabel;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) {
    final Color accent = switch (tone) {
      _PermissionTone.success => const Color(0xFF0C7A66),
      _PermissionTone.error => const Color(0xFFD91E18),
      _PermissionTone.warning => const Color(0xFFB86B28),
      _PermissionTone.neutral => const Color(0xFF006A6A),
    };
    final Color background = switch (tone) {
      _PermissionTone.success => const Color(0xFFE8F7F1),
      _PermissionTone.error => const Color(0xFFFFE7E7),
      _PermissionTone.warning => const Color(0xFFFFF1E4),
      _PermissionTone.neutral => const Color(0xFFE8F5F4),
    };
    final IconData icon = switch (tone) {
      _PermissionTone.success => Icons.check_circle_rounded,
      _PermissionTone.error => Icons.block_rounded,
      _PermissionTone.warning => Icons.info_rounded,
      _PermissionTone.neutral => Icons.health_and_safety_rounded,
    };

    return Container(
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(16),
      ),
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Container(
                width: 42,
                height: 42,
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.64),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(icon, color: accent),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(
                      title,
                      style: Theme.of(context).textTheme.titleSmall?.copyWith(
                            color: accent,
                          ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      message,
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                            color: accent.withValues(alpha: 0.88),
                          ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          if (actionLabel != null && onAction != null) ...<Widget>[
            const SizedBox(height: 14),
            FilledButton.icon(
              onPressed: onAction,
              style: FilledButton.styleFrom(
                backgroundColor: accent,
                foregroundColor: Colors.white,
              ),
              icon: const Icon(Icons.refresh_rounded),
              label: Text(actionLabel!),
            ),
          ],
        ],
      ),
    );
  }
}

class _PermissionCapabilityCard extends StatelessWidget {
  const _PermissionCapabilityCard({
    required this.icon,
    required this.iconColor,
    required this.iconBackground,
    required this.title,
    required this.description,
    required this.granted,
    required this.blocked,
  });

  final IconData icon;
  final Color iconColor;
  final Color iconBackground;
  final String title;
  final String description;
  final bool granted;
  final bool blocked;

  @override
  Widget build(BuildContext context) {
    final String badgeLabel = granted
        ? 'GRANTED'
        : blocked
            ? 'PENDING'
            : 'DENIED';
    final Color badgeColor = granted
        ? const Color(0xFF006A6A)
        : blocked
            ? const Color(0xFFB86B28)
            : const Color(0xFFD91E18);
    final IconData badgeIcon = granted
        ? Icons.check_circle
        : blocked
            ? Icons.schedule_rounded
            : Icons.cancel;
    final String footerValue = granted
        ? 'Active Session'
        : blocked
            ? 'Awaiting Health Connect'
            : 'Access Restricted';

    return Container(
      decoration: BoxDecoration(
        color: const Color(0xFFF2F4FA),
        borderRadius: BorderRadius.circular(24),
      ),
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Row(
            children: <Widget>[
              Container(
                width: 52,
                height: 52,
                decoration: BoxDecoration(
                  color: iconBackground,
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Icon(icon, color: iconColor),
              ),
              const Spacer(),
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                decoration: BoxDecoration(
                  color: badgeColor.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(999),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: <Widget>[
                    Icon(
                      badgeIcon,
                      size: 14,
                      color: badgeColor,
                    ),
                    const SizedBox(width: 6),
                    Text(
                      badgeLabel,
                      style: Theme.of(context).textTheme.labelSmall?.copyWith(
                            color: badgeColor,
                          ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 18),
          Text(title, style: Theme.of(context).textTheme.titleMedium),
          const SizedBox(height: 10),
          Text(description, style: Theme.of(context).textTheme.bodyMedium),
          const SizedBox(height: 20),
          Row(
            children: <Widget>[
              Text(
                'CLINICAL AUTHORITY',
                style: Theme.of(context).textTheme.labelSmall,
              ),
              const Spacer(),
              Text(
                footerValue,
                style: Theme.of(context).textTheme.labelLarge?.copyWith(
                      color: badgeColor,
                    ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
