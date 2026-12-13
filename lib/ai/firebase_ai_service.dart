import 'dart:async';

import 'package:firebase_ai/firebase_ai.dart';

import 'ai_service.dart';

/// Calls Gemini through Firebase AI Logic.
///
/// No API key lives in this file or anywhere in the app. Firebase brokers
/// the call, so there is nothing to extract from the compiled binary.
class FirebaseAiService implements AiService {
  FirebaseAiService({String model = 'gemini-3.8-flash'})
      : _model = FirebaseAI.googleAI().generativeModel(model: model);

  final GenerativeModel _model;

  static const Duration timeout = Duration(seconds: 20);

  @override
  Future<String> ask(String prompt) async {
    try {
      final GenerateContentResponse response = await _model
          .generateContent(<Content>[Content.text(prompt)])
          .timeout(timeout);

      final String text = response.text?.trim() ?? '';
      // An empty reply is a failure, not a success with nothing in it.
      if (text.isEmpty) throw AiException('No answer.');
      return text;
    } on TimeoutException {
      throw AiException('The AI took too long. Try again.');
    } on FirebaseAIException catch (e) {
      // Quota and rate limiting get their own type so the screen can
      // offer a wait-and-retry instead of a generic error.
      final String message = e.message.toLowerCase();
      if (message.contains('quota') ||
          message.contains('rate') ||
          message.contains('429')) {
        throw RateLimitException();
      }
      throw AiException(e.message);
    }
  }
}
