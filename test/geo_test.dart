import 'package:flutter_test/flutter_test.dart';
import 'package:hotel_reservation_app/data/geo.dart';
import 'package:hotel_reservation_app/data/hotel.dart';
import 'package:hotel_reservation_app/data/hotel_repository.dart';

void main() {
  group('distanceMetres', () {
    test('is zero for the same point', () {
      expect(distanceMetres(1.4, 110.4, 1.4, 110.4), closeTo(0, 0.001));
    });

    test('one degree of latitude is about 111 km', () {
      final double d = distanceMetres(0, 0, 1, 0);
      expect(d, closeTo(111195, 500));
    });

    test('is symmetric', () {
      final double there = distanceMetres(1.46, 110.42, 1.55, 110.34);
      final double back = distanceMetres(1.55, 110.34, 1.46, 110.42);
      expect(there, closeTo(back, 0.001));
    });
  });

  group('nearestHotel', () {
    test('returns null for an empty list', () {
      expect(nearestHotel(<Hotel>[], 1.46, 110.42), isNull);
    });

    test('finds the closest of the seeded hotels', () {
      // A point beside Hotel Seri Pandan on the Samarahan campus.
      final Hotel? found = nearestHotel(seedHotels, 1.46830, 110.42900);
      expect(found?.name, 'Hotel Seri Pandan');
    });

    test('finds a different hotel from across the river', () {
      final Hotel? found = nearestHotel(seedHotels, 1.55700, 110.34400);
      expect(found?.name, 'Riverside Majestic');
    });

    test('returns the only hotel when there is one', () {
      final Hotel? found =
          nearestHotel(<Hotel>[seedHotels.last], 1.0, 110.0);
      expect(found?.id, 'h3');
    });
  });

  group('describeDistance', () {
    test('uses metres below a kilometre',
        () => expect(describeDistance(840), '840 m away'));
    test('uses kilometres at a kilometre and above',
        () => expect(describeDistance(1240), '1.2 km away'));
  });
}
