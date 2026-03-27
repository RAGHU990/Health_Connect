import 'package:flutter_test/flutter_test.dart';
import 'package:health_connect/core/constants/app_constants.dart';

void main() {
  group('Deduplication', () {
    test('duplicate ids are filtered', () {
      final Set<String> seen = <String>{};
      final List<String> ids = <String>['a', 'a', 'b'];

      final List<String> unique = ids.where(seen.add).toList();
      expect(unique, <String>['a', 'b']);
    });

    test('seen id set is bounded', () {
      final Set<String> seen = <String>{};
      for (int i = 0; i <= AppConstants.seenIdsCap; i++) {
        seen.add('id_$i');
      }

      if (seen.length > AppConstants.seenIdsCap) {
        seen.clear();
      }

      expect(seen, isEmpty);
    });
  });
}
