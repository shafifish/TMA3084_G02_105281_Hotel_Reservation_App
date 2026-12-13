import 'package:flutter/material.dart';

import '../ai/ai_service.dart';
import '../auth/auth_service.dart';
import '../booking_form_page.dart';
import '../data/hotel_repository.dart';
import 'ai_screen.dart';
import 'login_screen.dart';
import 'map_screen.dart';
import 'signup_screen.dart';

/// The startup screen. Every feature of the app is reached from here.
class HomeScreen extends StatefulWidget {
  const HomeScreen({
    super.key,
    required this.auth,
    required this.repository,
    required this.ai,
  });

  final AuthService auth;
  final HotelRepository repository;
  final AiService ai;

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  void _open(Widget screen) {
    Navigator.push(
      context,
      MaterialPageRoute<void>(builder: (_) => screen),
    );
  }

  Future<void> _logOut() async {
    await widget.auth.signOut();
    if (mounted) setState(() {});
  }

  Widget _tile(IconData icon, String title, String subtitle, VoidCallback go) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: ListTile(
        leading: Icon(icon, size: 30),
        title: Text(title,
            style: const TextStyle(fontWeight: FontWeight.w600)),
        subtitle: Text(subtitle),
        trailing: const Icon(Icons.chevron_right),
        onTap: go,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final String? email = widget.auth.currentEmail;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Hotel Seri Pandan'),
        actions: <Widget>[
          if (email != null)
            IconButton(
              icon: const Icon(Icons.exit_to_app),
              tooltip: 'Log out',
              onPressed: _logOut,
            ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(18),
        children: <Widget>[
          Text(
            email == null ? 'Welcome, guest' : 'Signed in as $email',
            style: Theme.of(context).textTheme.titleMedium,
          ),
          const SizedBox(height: 18),
          if (email == null) ...<Widget>[
            _tile(Icons.person_add_alt, 'New User Account',
                'Create an account with your email',
                () => _open(SignUpScreen(auth: widget.auth))),
            _tile(Icons.login, 'Login', 'Sign in to book a room', () async {
              await Navigator.push(
                context,
                MaterialPageRoute<void>(
                  builder: (_) => LoginScreen(auth: widget.auth),
                ),
              );
              if (mounted) setState(() {});
            }),
          ],
          _tile(Icons.hotel, 'Book a Room',
              'Guest details, dates and room type',
              () => _open(const BookingFormPage())),
          _tile(Icons.map_outlined, 'Find a Hotel',
              'See our hotels on the map and find the nearest',
              () => _open(MapScreen(repository: widget.repository))),
          _tile(Icons.auto_awesome, 'Ask AI',
              'Ask a question about our hotels',
              () => _open(AiScreen(service: widget.ai))),
        ],
      ),
    );
  }
}
