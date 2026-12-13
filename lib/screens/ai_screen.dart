import 'package:flutter/material.dart';

import '../ai/ai_service.dart';

enum AiStatus { empty, loading, success, error }

/// Asks the AI one question and shows one of four states.
class AiScreen extends StatefulWidget {
  const AiScreen({super.key, required this.service});

  final AiService service;

  @override
  State<AiScreen> createState() => _AiScreenState();
}

class _AiScreenState extends State<AiScreen> {
  final TextEditingController _prompt = TextEditingController();
  AiStatus _status = AiStatus.empty;
  String _answer = '';
  String _error = '';

  @override
  void dispose() {
    _prompt.dispose();
    super.dispose();
  }

  Future<void> _ask() async {
    final String question = _prompt.text.trim();
    if (question.isEmpty) return;

    setState(() => _status = AiStatus.loading);
    try {
      final String answer = await widget.service.ask(question);
      if (!mounted) return;
      setState(() {
        _answer = answer;
        _status = AiStatus.success;
      });
    } on AiException catch (e) {
      _fail(e.message);
    } catch (_) {
      _fail('Something went wrong.');
    }
  }

  // One place sets the error, so no code path can forget a field.
  void _fail(String message) {
    if (!mounted) return;
    setState(() {
      _error = message;
      _status = AiStatus.error;
    });
  }

  Widget _body() {
    switch (_status) {
      case AiStatus.empty:
        return const Text('Ask a question to begin.');
      case AiStatus.loading:
        return const Column(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            CircularProgressIndicator(),
            SizedBox(height: 12),
            Text('Thinking...'),
          ],
        );
      case AiStatus.success:
        return Text(_answer);
      case AiStatus.error:
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            Text(_error),
            const SizedBox(height: 12),
            OutlinedButton(
              onPressed: _ask,
              child: const Text('Try again'),
            ),
          ],
        );
    }
  }

  @override
  Widget build(BuildContext context) {
    final bool busy = _status == AiStatus.loading;

    return Scaffold(
      appBar: AppBar(title: const Text('Ask AI')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            TextField(
              controller: _prompt,
              decoration: const InputDecoration(
                labelText: 'Your question',
                hintText: 'Which of our hotels is cheapest?',
              ),
              maxLines: 2,
            ),
            const SizedBox(height: 16),
            FilledButton(
              // Locked while a request is running, so one tap is one call.
              onPressed: busy ? null : _ask,
              child: Text(busy ? 'Asking...' : 'Ask'),
            ),
            const SizedBox(height: 28),
            Align(alignment: Alignment.centerLeft, child: _body()),
          ],
        ),
      ),
    );
  }
}
