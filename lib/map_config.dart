import 'package:flutter_dotenv/flutter_dotenv.dart';

/// Read from .env at startup, which is in .gitignore, so the key never
/// reaches Git. CI supplies it as an environment variable instead.
String get mapTilerKey => dotenv.env['MAPTILER_KEY'] ?? '';
