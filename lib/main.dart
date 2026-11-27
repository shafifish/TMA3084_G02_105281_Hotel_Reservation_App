import 'package:flutter/material.dart';

import 'app_theme.dart';
import 'booking_form_page.dart';

void main() {
  runApp(const HotelApp());
}

class HotelApp extends StatelessWidget {
  const HotelApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Hotel Seri Pandan',
      debugShowCheckedModeBanner: false,
      theme: buildHotelTheme(),
      home: const BookingFormPage(),
    );
  }
}
