import 'dart:async';

import 'ai_service.dart';

/// Stands in for the real service in tests and in CI, where there are no
/// credentials. Each constructor sets up one outcome to exercise.
class FakeAiService implements AiService {
  FakeAiService.answers(this._answer)
      : _failure = null,
        _delay = Duration.zero;

  FakeAiService.fails(AiException failure)
      : _answer = null,
        _failure = failure,
        _delay = Duration.zero;

  FakeAiService.slow({Duration delay = const Duration(milliseconds: 50)})
      : _answer = null,
        _failure = null,
        _delay = delay;

  final String? _answer;
  final AiException? _failure;
  final Duration _delay;

  String? lastPrompt;

  @override
  Future<String> ask(String prompt) async {
    lastPrompt = prompt;
    if (_delay > Duration.zero) {
      await Future<void>.delayed(_delay);
    }
    final AiException? failure = _failure;
    if (failure != null) throw failure;
    final String? answer = _answer;
    if (answer == null || answer.trim().isEmpty) {
      throw AiException('No answer.');
    }
    return answer;
  }
}
