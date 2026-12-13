import 'package:flutter_test/flutter_test.dart';
import 'package:hotel_reservation_app/data/hotel.dart';

void main() {
  group('Hotel', () {
    test('reads a Firestore map', () {
      final Hotel hotel = Hotel.fromMap('h9', <String, dynamic>{
        'name': 'Test Inn',
        'city': 'Kuching',
        'pricePerNight': 150,
        'latitude': 1.5,
        'longitude': 110.3,
      });
      expect(hotel.id, 'h9');
      expect(hotel.name, 'Test Inn');
      expect(hotel.pricePerNight, 150);
      expect(hotel.latitude, 1.5);
    });

    test('fills in defaults for missing fields', () {
      final Hotel hotel = Hotel.fromMap('h0', <String, dynamic>{});
      expect(hotel.name, '');
      expect(hotel.pricePerNight, 0);
      expect(hotel.longitude, 0);
    });

    test('round trips through toMap', () {
      const Hotel original = Hotel(
        id: 'h1',
        name: 'Seri Pandan',
        city: 'Samarahan',
        pricePerNight: 180,
        latitude: 1.46,
        longitude: 110.42,
      );
      final Hotel copy = Hotel.fromMap('h1', original.toMap());
      expect(copy.name, original.name);
      expect(copy.pricePerNight, original.pricePerNight);
    });
  });

  group('Reservation', () {
    test('parses the check-in date', () {
      final Reservation r = Reservation.fromMap('r1', <String, dynamic>{
        'hotelId': 'h1',
        'guestName': 'Aisyah',
        'phone': '0123456789',
        'checkIn': '2026-12-20T00:00:00.000',
        'guests': 2,
        'roomType': 'Double Room',
      });
      expect(r.guestName, 'Aisyah');
      expect(r.checkIn.year, 2026);
      expect(r.checkIn.month, 12);
    });

    test('survives a missing date', () {
      final Reservation r = Reservation.fromMap('r2', <String, dynamic>{});
      expect(r.checkIn.year, 1970);
      expect(r.guests, 1);
    });

    test('writes a map Firestore can store', () {
      final Reservation r = Reservation(
        id: 'r3',
        hotelId: 'h2',
        guestName: 'Lee',
        phone: '0129998888',
        checkIn: DateTime(2026, 12, 25),
        guests: 3,
        roomType: 'Family Room',
      );
      final Map<String, dynamic> map = r.toMap();
      expect(map['hotelId'], 'h2');
      expect(map['guests'], 3);
      expect(map['checkIn'], startsWith('2026-12-25'));
    });
  });
}
