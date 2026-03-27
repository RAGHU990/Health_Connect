import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

enum ClinicalTab {
  dashboard,
  permissions,
  debug,
}

class ClinicalScaffold extends StatelessWidget {
  const ClinicalScaffold({
    super.key,
    required this.currentTab,
    required this.child,
    this.onUtilityTap,
  });

  final ClinicalTab currentTab;
  final Widget child;
  final VoidCallback? onUtilityTap;

  void _navigate(BuildContext context, ClinicalTab tab) {
    if (tab == currentTab) {
      return;
    }

    final String route = switch (tab) {
      ClinicalTab.dashboard => '/dashboard',
      ClinicalTab.permissions => '/',
      ClinicalTab.debug => '/debug',
    };
    Navigator.of(context).pushReplacementNamed(route);
  }

  @override
  Widget build(BuildContext context) {
    final List<_NavItem> items = <_NavItem>[
      const _NavItem(
        tab: ClinicalTab.dashboard,
        icon: Icons.grid_view_rounded,
        label: 'Dashboard',
      ),
      const _NavItem(
        tab: ClinicalTab.permissions,
        icon: Icons.health_and_safety_rounded,
        label: 'Permissions',
      ),
      if (!kReleaseMode)
        const _NavItem(
          tab: ClinicalTab.debug,
          icon: Icons.bug_report_outlined,
          label: 'Debug',
        ),
    ];

    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      body: DecoratedBox(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: <Color>[
              Color(0xFFF7F8FC),
              Color(0xFFF2F4FA),
              Color(0xFFF8FAFD),
            ],
          ),
        ),
        child: SafeArea(
          child: Column(
            children: <Widget>[
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 10, 16, 8),
                child: Row(
                  children: <Widget>[
                    Container(
                      width: 42,
                      height: 42,
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(14),
                        gradient: const LinearGradient(
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                          colors: <Color>[
                            Color(0xFFD9F5F4),
                            Color(0xFFBEE7F0),
                          ],
                        ),
                        boxShadow: const <BoxShadow>[
                          BoxShadow(
                            color: Color(0x10003354),
                            blurRadius: 18,
                            offset: Offset(0, 10),
                          ),
                        ],
                      ),
                      child: const Icon(
                        Icons.monitor_heart_outlined,
                        color: Color(0xFF003354),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Text(
                      'Health Connect',
                      style: Theme.of(context).textTheme.titleLarge,
                    ),
                    const Spacer(),
                    IconButton(
                      onPressed: onUtilityTap,
                      icon: const Icon(Icons.settings_rounded),
                      tooltip: 'Refresh',
                      style: IconButton.styleFrom(
                        backgroundColor: Colors.white.withValues(alpha: 0.72),
                        foregroundColor: const Color(0xFF6E7A96),
                      ),
                    ),
                  ],
                ),
              ),
              Expanded(
                child: child,
              ),
            ],
          ),
        ),
      ),
      bottomNavigationBar: SafeArea(
        top: false,
        minimum: const EdgeInsets.fromLTRB(12, 0, 12, 10),
        child: Container(
          decoration: BoxDecoration(
            color: Colors.white.withValues(alpha: 0.82),
            borderRadius: BorderRadius.circular(24),
            boxShadow: const <BoxShadow>[
              BoxShadow(
                color: Color(0x14001933),
                blurRadius: 24,
                offset: Offset(0, 10),
              ),
            ],
          ),
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
          child: Row(
            children: items.map((_NavItem item) {
              final bool selected = item.tab == currentTab;
              return Expanded(
                child: InkWell(
                  onTap: () => _navigate(context, item.tab),
                  borderRadius: BorderRadius.circular(18),
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 200),
                    curve: Curves.easeOut,
                    padding: const EdgeInsets.symmetric(vertical: 10),
                    decoration: BoxDecoration(
                      color: selected
                          ? const Color(0xFFDFF7F6)
                          : Colors.transparent,
                      borderRadius: BorderRadius.circular(18),
                    ),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: <Widget>[
                        Icon(
                          item.icon,
                          size: 19,
                          color: selected
                              ? const Color(0xFF006A6A)
                              : const Color(0xFF97A2BA),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          item.label.toUpperCase(),
                          style:
                              Theme.of(context).textTheme.labelSmall?.copyWith(
                                    color: selected
                                        ? const Color(0xFF006A6A)
                                        : const Color(0xFF8B95AB),
                                    letterSpacing: 1.0,
                                  ),
                        ),
                      ],
                    ),
                  ),
                ),
              );
            }).toList(),
          ),
        ),
      ),
    );
  }
}

class _NavItem {
  const _NavItem({
    required this.tab,
    required this.icon,
    required this.label,
  });

  final ClinicalTab tab;
  final IconData icon;
  final String label;
}
