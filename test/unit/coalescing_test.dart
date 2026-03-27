import 'package:flutter_test/flutter_test.dart';

void main() {
  test(
      'bursts within one second can be coalesced into a single UI refresh tick',
      () {
    final List<int> timestamps = <int>[1000, 1200, 1800, 2400];
    final List<int> buckets = <int>[];
    int? currentBucket;

    for (final int timestamp in timestamps) {
      final int bucket = timestamp ~/ 1000;
      if (bucket != currentBucket) {
        buckets.add(bucket);
        currentBucket = bucket;
      }
    }

    expect(buckets, <int>[1, 2]);
  });
}
