import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:health/health.dart';

class PermissionsScreen extends StatefulWidget {
  const PermissionsScreen({super.key});

  @override
  State<PermissionsScreen> createState() => _PermissionsScreenState();
}

class _PermissionsScreenState extends State<PermissionsScreen> {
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
    _configure();
  }

  Future<void> _configure() async {
    await _health.configure();
    await _checkHealthConnectAvailability();
    if (_sdkStatus != HealthConnectSdkStatus.sdkAvailable) {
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
          'Health Connect is not installed or not supported on this device.',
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
            'Health Connect is not available on this device yet. Install or update it and retry.';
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
      if (_sdkStatus != null &&
          _sdkStatus != HealthConnectSdkStatus.sdkAvailable) {
        await _health.installHealthConnect();
        await _checkHealthConnectAvailability();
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

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Health Permissions')),
      body: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Text(
              'Grant Health Connect access to steps and heart rate so the app can keep the dashboard live.',
              style: Theme.of(context).textTheme.bodyLarge,
            ),
            const SizedBox(height: 24),
            _PermissionTile(label: 'Steps', granted: _stepsGranted),
            const SizedBox(height: 12),
            _PermissionTile(label: 'Heart Rate', granted: _heartRateGranted),
            if (_statusMessage != null) ...<Widget>[
              const SizedBox(height: 16),
              DecoratedBox(
                decoration: BoxDecoration(
                  color: const Color(0xFFFFF7ED),
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: const Color(0xFFF59E0B)),
                ),
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Text(
                    _statusMessage!,
                    style: Theme.of(context).textTheme.bodyMedium,
                  ),
                ),
              ),
            ],
            const Spacer(),
            SizedBox(
              width: double.infinity,
              child: FilledButton(
                onPressed: _isLoading ? null : _requestPermissions,
                child: _isLoading
                    ? const SizedBox.square(
                        dimension: 18,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : Text(_primaryButtonLabel),
              ),
            ),
            if (kDebugMode) ...<Widget>[
              const SizedBox(height: 12),
              SizedBox(
                width: double.infinity,
                child: OutlinedButton(
                  onPressed: _navigateToDashboard,
                  child: const Text('Continue in Debug'),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  String get _primaryButtonLabel {
    return switch (_sdkStatus) {
      HealthConnectSdkStatus.sdkUnavailable => 'Install Health Connect',
      HealthConnectSdkStatus.sdkUnavailableProviderUpdateRequired =>
        'Update Health Connect',
      _ => 'Request Permissions',
    };
  }
}

class _PermissionTile extends StatelessWidget {
  const _PermissionTile({required this.label, required this.granted});

  final String label;
  final bool granted;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFD8E5E2)),
      ),
      child: ListTile(
        leading: Icon(
          granted ? Icons.check_circle : Icons.cancel_outlined,
          color: granted ? const Color(0xFF0F766E) : const Color(0xFFB91C1C),
        ),
        title: Text(label),
        subtitle: Text(granted ? 'Granted' : 'Awaiting access'),
      ),
    );
  }
}
