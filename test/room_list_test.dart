import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hotel_reservation_app/room_list_page.dart';
import 'package:hotel_reservation_app/room_type.dart';

Future<void> pumpRoomList(
  WidgetTester tester,
  RoomPreference preferred,
) async {
  tester.view.physicalSize = const Size(800, 2400);
  tester.view.devicePixelRatio = 1.0;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    MaterialApp(
      home: RoomListPage(
        preferred: preferred,
        guests: 2,
        checkIn: 'Nov 30, 2026',
      ),
    ),
  );
}

// Reads the expanded flag straight off the panels, because a collapsed
// ExpansionPanel keeps its body in the tree and find.text still sees it.
List<bool> expandedFlags(WidgetTester tester) {
  final ExpansionPanelList list =
      tester.widget<ExpansionPanelList>(find.byType(ExpansionPanelList));
  return list.children.map((ExpansionPanel panel) => panel.isExpanded).toList();
}

void main() {
  testWidgets('the preferred room starts open', (WidgetTester tester) async {
    await pumpRoomList(tester, RoomPreference.double);

    expect(find.text('Double Room'), findsOneWidget);
    expect(expandedFlags(tester), [false, true, false]);
  });

  testWidgets('tapping a closed header opens it', (WidgetTester tester) async {
    await pumpRoomList(tester, RoomPreference.double);
    expect(expandedFlags(tester)[0], isFalse);

    await tester.tap(find.text('Single Room'));
    await tester.pumpAndSettle();

    expect(expandedFlags(tester)[0], isTrue);
  });
}
