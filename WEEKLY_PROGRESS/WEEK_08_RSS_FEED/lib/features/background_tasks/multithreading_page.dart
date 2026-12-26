import 'package:material_ui/material_ui.dart';

import 'background_task_runner.dart';

class MultiThreadingPage extends StatefulWidget {
  const MultiThreadingPage({
    required this.runner,
    this.iterations = 20000000,
    super.key,
  });

  final BackgroundTaskRunner runner;
  final int iterations;

  @override
  State<MultiThreadingPage> createState() => _MultiThreadingPageState();
}

class _MultiThreadingPageState extends State<MultiThreadingPage> {
  bool _isRunning = false;
  int _completedIterations = 0;
  int? _checksum;
  Duration? _elapsed;
  String? _errorMessage;

  Future<void> _startTask() async {
    setState(() {
      _isRunning = true;
      _completedIterations = 0;
      _checksum = null;
      _elapsed = null;
      _errorMessage = null;
    });

    final stopwatch = Stopwatch()..start();
    try {
      final checksum = await widget.runner.run(
        iterations: widget.iterations,
        onProgress: (completed, _) {
          if (!mounted) return;
          setState(() => _completedIterations = completed);
        },
      );
      stopwatch.stop();
      if (!mounted) return;
      setState(() {
        _checksum = checksum;
        _elapsed = stopwatch.elapsed;
      });
    } on Exception catch (error) {
      if (!mounted) return;
      setState(() => _errorMessage = 'Task failed: $error');
    } finally {
      if (mounted) setState(() => _isRunning = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final progress = _completedIterations / widget.iterations;
    return Column(
      key: const Key('week5-multithreading-page'),
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Card(
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    const Icon(
                      Icons.memory_outlined,
                      color: Color(0xFF245B52),
                      size: 28,
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        'Asynchronous processing lab',
                        style: Theme.of(context).textTheme.titleLarge?.copyWith(
                          color: const Color(0xFF183D37),
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                Text(
                  'Calculate a checksum across ${widget.iterations} values '
                  'while the interface remains responsive.',
                  style: TextStyle(color: Color(0xFF65766F), height: 1.45),
                ),
                const SizedBox(height: 16),
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: const Color(0xFFEDF5F0),
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Current strategy: ${widget.runner.executionMode}',
                        key: const Key('task-execution-mode'),
                        style: const TextStyle(
                          color: Color(0xFF245B52),
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        widget.runner.executionMode == 'Android compute isolate'
                            ? 'Android runs each batch in a background isolate.'
                            : 'Chrome runs small batches on the main event loop '
                                  'and yields between them; Dart compute does not '
                                  'move Web work to a worker thread.',
                        style: const TextStyle(
                          color: Color(0xFF65766F),
                          height: 1.4,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 18),
                FilledButton.icon(
                  key: const Key('start-background-task'),
                  onPressed: _isRunning ? null : _startTask,
                  icon: _isRunning
                      ? const SizedBox(
                          width: 18,
                          height: 18,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : const Icon(Icons.play_arrow),
                  label: Text(_isRunning ? 'Processing...' : 'Start task'),
                ),
                const SizedBox(height: 18),
                LinearProgressIndicator(
                  key: const Key('background-task-progress'),
                  value: progress,
                  minHeight: 8,
                  borderRadius: BorderRadius.circular(8),
                ),
                const SizedBox(height: 8),
                Text(
                  '$_completedIterations / ${widget.iterations} iterations',
                  key: const Key('background-task-progress-label'),
                  style: const TextStyle(
                    color: Color(0xFF65766F),
                    fontSize: 13,
                  ),
                ),
                if (_checksum != null && _elapsed != null) ...[
                  const SizedBox(height: 12),
                  Text(
                    'Completed in ${_elapsed!.inMilliseconds} ms · checksum $_checksum',
                    key: const Key('background-task-result'),
                    style: const TextStyle(
                      color: Color(0xFF245B52),
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ],
                if (_errorMessage != null) ...[
                  const SizedBox(height: 12),
                  Text(
                    _errorMessage!,
                    key: const Key('background-task-error'),
                    style: const TextStyle(color: Color(0xFF9B2C2C)),
                  ),
                ],
              ],
            ),
          ),
        ),
        const SizedBox(height: 12),
        const Card(
          child: Padding(
            padding: EdgeInsets.all(16),
            child: Text(
              'The checksum task is local demonstration work, not a financial '
              'calculation. Future and async/await keep the UI flow non-blocking; '
              'the execution strategy differs between Web and Android.',
              style: TextStyle(color: Color(0xFF65766F), height: 1.45),
            ),
          ),
        ),
      ],
    );
  }
}
