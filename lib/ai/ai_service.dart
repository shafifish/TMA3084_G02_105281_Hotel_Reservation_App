/// The only AI contract the app screens know about.
///
/// The screen depends on this, never on Firebase types. In the app it is
/// given a FirebaseAiService. In tests it is given a FakeAiService.
abstract class AiService {
  Future<String> ask(String prompt);
}

class AiException implements Exception {
  AiException(this.message);

  final String message;

  @override
  String toString() => message;
}

class RateLimitException extends AiException {
  RateLimitException() : super('Too many requests. Wait and try again.');
}
