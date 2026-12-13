import 'ai_service.dart';

/// Retries a task that hit the rate limit, waiting twice as long each time.
Future<T> withBackoff<T>(
  Future<T> Function() task, {
  int retries = 3,
  Duration first = const Duration(seconds: 1),
}) async {
  Duration delay = first;
  for (int attempt = 0;; attempt++) {
    try {
      return await task();
    } on RateLimitException {
      if (attempt >= retries) rethrow;
      await Future<void>.delayed(delay);
      delay *= 2;
    }
  }
}
