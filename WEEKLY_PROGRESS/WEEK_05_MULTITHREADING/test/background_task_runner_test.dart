import 'package:flutter_test/flutter_test.dart';
import 'package:week_05_multithreading/features/background_tasks/background_task_runner.dart';

void main() {
  test('Web batches yield progress and complete the full workload', () async {
    final progress = <int>[];
    final runner = BackgroundTaskRunner(useWebStrategy: true);

    final checksum = await runner.run(
      iterations: 250000,
      onProgress: (completed, total) {
        expect(total, 250000);
        progress.add(completed);
      },
    );

    expect(checksum, greaterThan(0));
    expect(progress, [100000, 200000, 250000]);
  });

  test(
    'Android compute isolate returns the same checksum as Web batches',
    () async {
      final webChecksum = await BackgroundTaskRunner(useWebStrategy: true)
          .run(iterations: 250000, onProgress: (_, _) {});
      final progress = <int>[];
      final androidChecksum = await BackgroundTaskRunner(useWebStrategy: false)
          .run(
            iterations: 250000,
            onProgress: (completed, _) => progress.add(completed),
          );

      expect(androidChecksum, webChecksum);
      expect(progress, [250000]);
    },
  );

  test('rejects empty workloads', () {
    final runner = BackgroundTaskRunner(useWebStrategy: true);

    expect(
      runner.run(iterations: 0, onProgress: (_, _) {}),
      throwsArgumentError,
    );
  });
}
