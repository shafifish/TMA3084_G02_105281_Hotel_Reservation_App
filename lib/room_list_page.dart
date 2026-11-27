import 'package:flutter/material.dart';

import 'app_theme.dart';
import 'room_type.dart';

class RoomListPage extends StatefulWidget {
  const RoomListPage({
    super.key,
    required this.preferred,
    required this.guests,
    required this.checkIn,
  });

  final RoomPreference preferred;
  final int guests;
  final String checkIn;

  @override
  State<RoomListPage> createState() => _RoomListPageState();
}

class _RoomListPageState extends State<RoomListPage> {
  late final List<RoomType> _rooms;

  @override
  void initState() {
    super.initState();
    _rooms = buildRooms(widget.preferred);
  }

  // Visual 3: the two stat boxes above the room cards
  Widget _statBox(BuildContext context, IconData icon, String label,
      String value) {
    final ColorScheme colors = Theme.of(context).colorScheme;
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: colors.outlineVariant),
        ),
        child: Row(
          children: [
            Icon(icon, size: 20, color: colors.primary),
            const SizedBox(width: 10),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  label,
                  style: TextStyle(fontSize: 11, color: colors.outline),
                ),
                Text(
                  value,
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  // Visual 3: square colour tile, occupancy line and a price chip.
  // Animation 2: each card fades and scales in, one after another.
  Widget _roomHeader(BuildContext context, RoomType room, int index) {
    final ColorScheme colors = Theme.of(context).colorScheme;

    return TweenAnimationBuilder<double>(
      tween: Tween<double>(begin: 0, end: 1),
      duration: const Duration(milliseconds: 900),
      curve: Interval(index * 0.18, 1, curve: Curves.easeOutCubic),
      builder: (BuildContext context, double value, Widget? child) {
        return Opacity(
          opacity: value,
          child: Transform.scale(scale: 0.92 + 0.08 * value, child: child),
        );
      },
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 12, 8, 12),
        child: Row(
          children: [
            Container(
              width: 44,
              height: 44,
              decoration: BoxDecoration(
                color: colors.primaryContainer,
                borderRadius: BorderRadius.circular(8),
              ),
              child: Icon(room.icon, color: colors.onPrimaryContainer),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    room.name,
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  Text(
                    'Sleeps ${room.sleeps}',
                    style: TextStyle(fontSize: 12, color: colors.outline),
                  ),
                ],
              ),
            ),
            Chip(
              label: Text('RM ${room.pricePerNight}'),
              labelStyle: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w600,
                color: colors.onSecondaryContainer,
              ),
              backgroundColor: colors.secondaryContainer,
              side: BorderSide.none,
              visualDensity: VisualDensity.compact,
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: gradientAppBar(context, 'Choose Your Room'),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                _statBox(
                  context,
                  Icons.event_available,
                  'Check-in',
                  widget.checkIn,
                ),
                const SizedBox(width: 12),
                _statBox(
                  context,
                  Icons.people_outline,
                  'Guests',
                  '${widget.guests}',
                ),
              ],
            ),
            const SizedBox(height: 20),
            ExpansionPanelList(
              elevation: 1,
              expansionCallback: (int index, bool isExpanded) {
                setState(() {
                  _rooms[index].isExpanded = isExpanded;
                });
              },
              children: List<ExpansionPanel>.generate(_rooms.length, (int i) {
                final RoomType room = _rooms[i];
                return ExpansionPanel(
                  canTapOnHeader: true,
                  isExpanded: room.isExpanded,
                  headerBuilder: (BuildContext context, bool isExpanded) {
                    return _roomHeader(context, room, i);
                  },
                  body: Padding(
                    padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                    child: Text(room.description),
                  ),
                );
              }),
            ),
          ],
        ),
      ),
    );
  }
}
