import 'package:flutter/material.dart';

import 'app_theme.dart';
import 'room_list_page.dart';
import 'room_type.dart';
import 'validators.dart';

class BookingFormPage extends StatefulWidget {
  const BookingFormPage({super.key});

  @override
  State<BookingFormPage> createState() => _BookingFormPageState();
}

class _BookingFormPageState extends State<BookingFormPage> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _phoneController = TextEditingController();
  DateTime? _checkIn;
  double _guests = 2;
  RoomPreference _room = RoomPreference.double;
  bool _breakfast = false;
  bool _accepted = false;
  String? _dateError;
  String? _policyError;

  @override
  void initState() {
    super.initState();
    // Keeps the progress bar in step with what the guest has typed
    _nameController.addListener(_onFieldChanged);
    _phoneController.addListener(_onFieldChanged);
  }

  void _onFieldChanged() {
    if (mounted) setState(() {});
  }

  @override
  void dispose() {
    _nameController.removeListener(_onFieldChanged);
    _phoneController.removeListener(_onFieldChanged);
    _nameController.dispose();
    _phoneController.dispose();
    super.dispose();
  }

  // How much of the booking is filled in, 0 to 1
  double get _completion {
    int done = 0;
    if (validateName(_nameController.text) == null) done++;
    if (validatePhone(_phoneController.text) == null) done++;
    if (_checkIn != null) done++;
    if (_accepted) done++;
    return done / 4;
  }

  Future<void> _pickDate() async {
    final DateTime now = DateTime.now();
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: _checkIn ?? now,
      firstDate: now,
      lastDate: now.add(const Duration(days: 365)),
    );
    if (!mounted || picked == null) return;
    setState(() {
      _checkIn = picked;
      _dateError = null;
    });
  }

  void _submit() {
    final bool formIsValid = _formKey.currentState!.validate();
    final String? dateError = validateCheckIn(_checkIn);
    final String? policyError = validateAgreement(_accepted);
    setState(() {
      _dateError = dateError;
      _policyError = policyError;
    });
    if (!formIsValid || dateError != null || policyError != null) return;

    final String guest = _nameController.text.trim();
    final String checkInText =
        MaterialLocalizations.of(context).formatShortDate(_checkIn!);
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text('Booking saved for $guest')));
    Navigator.push(
      context,
      MaterialPageRoute<void>(
        builder: (_) => RoomListPage(
          preferred: _room,
          guests: _guests.round(),
          checkIn: checkInText,
        ),
      ),
    );
  }

  // Visual 2 and Animation 1: step header with a bar that grows as the
  // guest completes each required detail
  Widget _progressHeader(BuildContext context) {
    final ColorScheme colors = Theme.of(context).colorScheme;
    final double target = _completion;
    final int done = (target * 4).round();

    return Container(
      padding: const EdgeInsets.fromLTRB(18, 18, 18, 20),
      decoration: BoxDecoration(
        color: Colors.white,
        border: Border(bottom: BorderSide(color: colors.outlineVariant)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Text(
                'STEP 1 OF 2',
                style: TextStyle(
                  fontSize: 11,
                  letterSpacing: 1.6,
                  fontWeight: FontWeight.w700,
                  color: colors.primary,
                ),
              ),
              const Spacer(),
              Text(
                '$done of 4 done',
                style: TextStyle(fontSize: 12, color: colors.outline),
              ),
            ],
          ),
          const SizedBox(height: 6),
          const Text(
            'Your details',
            style: TextStyle(fontSize: 24, fontWeight: FontWeight.w600),
          ),
          const SizedBox(height: 14),
          TweenAnimationBuilder<double>(
            tween: Tween<double>(begin: 0, end: target),
            duration: const Duration(milliseconds: 400),
            curve: Curves.easeOut,
            builder: (BuildContext context, double value, Widget? child) {
              return ClipRRect(
                borderRadius: BorderRadius.circular(99),
                child: LinearProgressIndicator(
                  value: value,
                  minHeight: 8,
                  backgroundColor: colors.surfaceContainerHighest,
                  valueColor: AlwaysStoppedAnimation<Color>(colors.primary),
                ),
              );
            },
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final ColorScheme colors = Theme.of(context).colorScheme;
    final DateTime? checkIn = _checkIn;
    final String? dateError = _dateError;
    final String? policyError = _policyError;
    final TextStyle errorStyle = TextStyle(
      color: colors.error,
      fontSize: 12,
    );

    return Scaffold(
      appBar: gradientAppBar(context, 'Book a Room'),
      body: Form(
        key: _formKey,
        autovalidateMode: AutovalidateMode.onUserInteraction,
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              _progressHeader(context),
              Padding(
                padding: const EdgeInsets.all(18),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    TextFormField(
                      controller: _nameController,
                      decoration: const InputDecoration(
                        labelText: 'Guest name',
                      ),
                      validator: validateName,
                    ),
                    const SizedBox(height: 16),
                    TextFormField(
                      controller: _phoneController,
                      keyboardType: TextInputType.phone,
                      decoration: const InputDecoration(
                        labelText: 'Phone number',
                      ),
                      validator: validatePhone,
                    ),
                    const SizedBox(height: 16),
                    OutlinedButton.icon(
                      onPressed: _pickDate,
                      icon: const Icon(Icons.calendar_month),
                      label: Text(
                        checkIn == null
                            ? 'Choose check-in date'
                            : MaterialLocalizations.of(context)
                                .formatShortDate(checkIn),
                      ),
                    ),
                    if (dateError != null)
                      Padding(
                        padding: const EdgeInsets.only(top: 6, left: 12),
                        child: Text(dateError, style: errorStyle),
                      ),
                    const SizedBox(height: 16),
                    Text('Guests: ${_guests.round()}'),
                    Slider(
                      value: _guests,
                      min: 1,
                      max: 6,
                      divisions: 5,
                      label: '${_guests.round()}',
                      onChanged: (double value) {
                        setState(() => _guests = value);
                      },
                    ),
                    const SizedBox(height: 8),
                    SegmentedButton<RoomPreference>(
                      segments: const [
                        ButtonSegment(
                          value: RoomPreference.single,
                          label: Text('Single'),
                        ),
                        ButtonSegment(
                          value: RoomPreference.double,
                          label: Text('Double'),
                        ),
                        ButtonSegment(
                          value: RoomPreference.family,
                          label: Text('Family'),
                        ),
                      ],
                      selected: {_room},
                      onSelectionChanged: (Set<RoomPreference> selection) {
                        setState(() => _room = selection.first);
                      },
                    ),
                    const SizedBox(height: 8),
                    SwitchListTile(
                      title: const Text('Include breakfast'),
                      value: _breakfast,
                      onChanged: (bool value) {
                        setState(() => _breakfast = value);
                      },
                    ),
                    CheckboxListTile(
                      title: const Text('I accept the hotel policy'),
                      value: _accepted,
                      controlAffinity: ListTileControlAffinity.leading,
                      onChanged: (bool? value) {
                        setState(() {
                          _accepted = value ?? false;
                          _policyError = null;
                        });
                      },
                    ),
                    if (policyError != null)
                      Padding(
                        padding: const EdgeInsets.only(left: 12),
                        child: Text(policyError, style: errorStyle),
                      ),
                    const SizedBox(height: 20),
                    FilledButton(
                      onPressed: _submit,
                      child: const Text('Reserve'),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
