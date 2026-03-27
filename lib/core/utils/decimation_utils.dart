import 'dart:math';

class ChartPoint {
  const ChartPoint(this.x, this.y);

  final double x;
  final double y;
}

List<ChartPoint> decimateLTTB(List<ChartPoint> data, int targetCount) {
  if (data.length <= targetCount) {
    return data;
  }
  if (targetCount < 3) {
    return <ChartPoint>[data.first, data.last];
  }

  final List<ChartPoint> result = <ChartPoint>[data.first];
  final double bucketSize = (data.length - 2) / (targetCount - 2);
  int previousIndex = 0;

  for (int bucketIndex = 0; bucketIndex < targetCount - 2; bucketIndex++) {
    final int nextBucketStart = ((bucketIndex + 1) * bucketSize + 1).floor();
    final int nextBucketEnd =
        min(((bucketIndex + 2) * bucketSize + 1).floor(), data.length);

    double avgX = 0;
    double avgY = 0;
    int avgCount = 0;
    for (int i = nextBucketStart; i < nextBucketEnd; i++) {
      avgX += data[i].x;
      avgY += data[i].y;
      avgCount++;
    }
    if (avgCount > 0) {
      avgX /= avgCount;
      avgY /= avgCount;
    } else {
      final ChartPoint fallback = data[min(nextBucketStart, data.length - 1)];
      avgX = fallback.x;
      avgY = fallback.y;
    }

    final int currentBucketStart = (bucketIndex * bucketSize + 1).floor();
    final int currentBucketEnd =
        min(((bucketIndex + 1) * bucketSize + 1).floor(), data.length - 1);
    final ChartPoint previous = data[previousIndex];

    double maxArea = -1;
    int selectedIndex = currentBucketStart;
    for (int i = currentBucketStart; i < currentBucketEnd; i++) {
      final double area = ((previous.x - avgX) * (data[i].y - previous.y) -
                  (previous.x - data[i].x) * (avgY - previous.y))
              .abs() *
          0.5;
      if (area > maxArea) {
        maxArea = area;
        selectedIndex = i;
      }
    }

    result.add(data[selectedIndex]);
    previousIndex = selectedIndex;
  }

  result.add(data.last);
  return result;
}

List<ChartPoint> bucketAverage(List<ChartPoint> data, int buckets) {
  if (data.isEmpty) {
    return const <ChartPoint>[];
  }
  if (data.length <= buckets) {
    return data;
  }

  final List<ChartPoint> result = <ChartPoint>[];
  final double bucketSize = data.length / buckets;
  for (int bucketIndex = 0; bucketIndex < buckets; bucketIndex++) {
    final int start = (bucketIndex * bucketSize).floor();
    final int end = min(((bucketIndex + 1) * bucketSize).floor(), data.length);
    if (end <= start) {
      continue;
    }
    double sumX = 0;
    double sumY = 0;
    for (int i = start; i < end; i++) {
      sumX += data[i].x;
      sumY += data[i].y;
    }
    final int count = end - start;
    result.add(ChartPoint(sumX / count, sumY / count));
  }
  return result;
}
