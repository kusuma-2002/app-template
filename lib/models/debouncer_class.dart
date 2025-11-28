import 'dart:async';

class DebouncerService<String> {
  final Duration delay;
  Timer? _timer;

  DebouncerService({required this.delay});

  void run(void Function(String value) action, String value) {
    _timer?.cancel();
    _timer = Timer(delay, () {
      action(value);
    });
  }

  void dispose() {
    _timer?.cancel();
  }
}