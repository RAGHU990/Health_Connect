import 'package:flutter_test/flutter_test.dart';
import 'package:health_connect/data/sources/health_source_interface.dart';

void main() {
  group('HealthEvent mapping', () {
    test('StepsEvent maps correctly from raw values', () {
      const StepsEvent event = StepsEvent(
        id: 'steps_1',
        timestampMs: 1700000000000,
        count: 1234,
      );

      expect(event.id, 'steps_1');
      expect(event.timestampMs, 1700000000000);
      expect(event.count, 1234);
    });

    test('HeartRateEvent maps correctly from raw values', () {
      const HeartRateEvent event = HeartRateEvent(
        id: 'hr_1',
        timestampMs: 1700000000000,
        bpm: 78,
      );

      expect(event.id, 'hr_1');
      expect(event.bpm, 78);
    });
  });
}
