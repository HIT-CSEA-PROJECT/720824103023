import 'package:flutter/foundation.dart';

typedef TaskProgressCallback = void Function(int completed, int total);

class BackgroundTaskRunner {
  BackgroundTaskRunner({bool? useWebStrategy})
    : _useWebStrategy = useWebStrategy ?? kIsWeb;

  static const _webBatchSize = 100000;
  static const _isolateBatchSize = 2000000;

  final bool _useWebStrategy;

  String get executionMode =>
      _useWebStrategy ? 'Web event-loop batches' : 'Android compute isolate';

  Future<int> run({
    required int iterations,
    required TaskProgressCallback onProgress,
  }) async {
    if (iterations <= 0) {
      throw ArgumentError.value(iterations, 'iterations', 'Must be positive.');
    }

    final batchSize = _useWebStrategy ? _webBatchSize : _isolateBatchSize;
    var checksum = 0;
    for (var start = 0; start < iterations; start += batchSize) {
      final end = start + batchSize < iterations
          ? start + batchSize
          : iterations;
      final batchChecksum = _useWebStrategy
          ? _checksumRange([start, end])
          : await compute<List<int>, int>(_checksumRange, [
              start,
              end,
            ], debugLabel: 'campus-event-week5-task');
      checksum += batchChecksum;
      onProgress(end, iterations);

      if (_useWebStrategy) {
        await Future<void>.delayed(Duration.zero);
      }
    }
    return checksum;
  }
}

int _checksumRange(List<int> bounds) {
  final start = bounds[0];
  final end = bounds[1];
  var checksum = 0;
  for (var value = start; value < end; value++) {
    checksum += (value * 31 + 7) % 997;
  }
  return checksum;
}
