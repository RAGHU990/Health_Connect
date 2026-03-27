import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../providers/dashboard_provider.dart';

class HeartRateCard extends ConsumerWidget {
  const HeartRateCard({
    super.key,
    this.compact = false,
  });

  final bool compact;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(dashboardProvider);
    final bool hasLiveValue = state.currentHeartRate > 0;
    final String value = hasLiveValue ? '${state.currentHeartRate}' : '--';

    return DecoratedBox(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: const <BoxShadow>[
          BoxShadow(
            color: Color(0x0D001933),
            blurRadius: 22,
            offset: Offset(0, 14),
          ),
        ],
      ),
      child: Padding(
        padding: EdgeInsets.all(compact ? 14 : 16),
        child: compact
            ? _CompactHeartRateCardContent(
                value: value,
                hasLiveValue: hasLiveValue,
              )
            : _FullHeartRateCardContent(
                value: value,
                hasLiveValue: hasLiveValue,
                checkedLabel: hasLiveValue
                    ? 'Checked ${state.lastUpdated == null ? 'just now' : 'moments ago'}'
                    : 'Awaiting first sample',
              ),
      ),
    );
  }
}

class _CompactHeartRateCardContent extends StatelessWidget {
  const _CompactHeartRateCardContent({
    required this.value,
    required this.hasLiveValue,
  });

  final String value;
  final bool hasLiveValue;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Row(
          children: <Widget>[
            Container(
              width: 38,
              height: 38,
              decoration: BoxDecoration(
                color: const Color(0xFFFFE5E9),
                borderRadius: BorderRadius.circular(12),
              ),
              child: const Icon(
                Icons.favorite_rounded,
                color: Color(0xFFB0183C),
                size: 21,
              ),
            ),
            const Spacer(),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              decoration: BoxDecoration(
                color: hasLiveValue
                    ? const Color(0xFFFFF1F2)
                    : const Color(0xFFF2F4F7),
                borderRadius: BorderRadius.circular(999),
              ),
              child: Text(
                hasLiveValue ? 'LIVE' : 'WAITING',
                style: Theme.of(context).textTheme.labelSmall?.copyWith(
                      color: hasLiveValue
                          ? const Color(0xFFB0183C)
                          : const Color(0xFF6F7585),
                      letterSpacing: 1.0,
                    ),
              ),
            ),
          ],
        ),
        const Spacer(),
        Text(
          value,
          maxLines: 1,
          overflow: TextOverflow.fade,
          softWrap: false,
          style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                fontSize: 26,
                color: const Color(0xFF191C1F),
                height: 1.0,
              ),
        ),
        const SizedBox(height: 2),
        Text(
          'bpm',
          style: Theme.of(context).textTheme.labelLarge?.copyWith(
                color: const Color(0xFF6F7585),
              ),
        ),
      ],
    );
  }
}

class _FullHeartRateCardContent extends StatelessWidget {
  const _FullHeartRateCardContent({
    required this.value,
    required this.hasLiveValue,
    required this.checkedLabel,
  });

  final String value;
  final bool hasLiveValue;
  final String checkedLabel;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Row(
          children: <Widget>[
            Container(
              width: 42,
              height: 42,
              decoration: BoxDecoration(
                color: const Color(0xFFFFE5E9),
                borderRadius: BorderRadius.circular(12),
              ),
              child: const Icon(
                Icons.favorite_rounded,
                color: Color(0xFFB0183C),
              ),
            ),
            const Spacer(),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              decoration: BoxDecoration(
                color: hasLiveValue
                    ? const Color(0xFFFFF1F2)
                    : const Color(0xFFF2F4F7),
                borderRadius: BorderRadius.circular(999),
              ),
              child: Text(
                hasLiveValue ? 'LIVE' : 'WAITING',
                style: Theme.of(context).textTheme.labelSmall?.copyWith(
                      color: hasLiveValue
                          ? const Color(0xFFB0183C)
                          : const Color(0xFF6F7585),
                      letterSpacing: 1.1,
                    ),
              ),
            ),
          ],
        ),
        const Spacer(),
        Text(
          value,
          maxLines: 1,
          overflow: TextOverflow.fade,
          softWrap: false,
          style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                fontSize: 34,
                color: const Color(0xFF191C1F),
              ),
        ),
        const SizedBox(height: 2),
        Text(
          'bpm',
          style: Theme.of(context).textTheme.labelLarge?.copyWith(
                color: const Color(0xFF6F7585),
              ),
        ),
        const SizedBox(height: 16),
        Text(
          checkedLabel,
          style: Theme.of(context).textTheme.bodySmall?.copyWith(
                color: const Color(0xFF6F7585),
              ),
        ),
      ],
    );
  }
}
