import 'package:cloud_firestore/cloud_firestore.dart';

import 'hotel.dart';

/// Where hotels and reservations come from.
///
/// The screens depend on this, so tests and CI can supply a fake instead of
/// reaching Firestore.
abstract class HotelRepository {
  Future<List<Hotel>> hotels();
  Future<void> saveReservation(Reservation reservation);
}

class FirestoreHotelRepository implements HotelRepository {
  FirestoreHotelRepository({FirebaseFirestore? db})
      : _db = db ?? FirebaseFirestore.instance;

  final FirebaseFirestore _db;

  @override
  Future<List<Hotel>> hotels() async {
    final QuerySnapshot<Map<String, dynamic>> snapshot =
        await _db.collection('hotels').get();
    return snapshot.docs
        .map((QueryDocumentSnapshot<Map<String, dynamic>> d) =>
            Hotel.fromMap(d.id, d.data()))
        .toList();
  }

  @override
  Future<void> saveReservation(Reservation reservation) async {
    await _db.collection('reservations').add(reservation.toMap());
  }
}

/// Used by the widget tests and by CI, where there are no credentials.
class FakeHotelRepository implements HotelRepository {
  FakeHotelRepository(this._hotels);

  final List<Hotel> _hotels;
  final List<Reservation> saved = <Reservation>[];

  @override
  Future<List<Hotel>> hotels() async => _hotels;

  @override
  Future<void> saveReservation(Reservation reservation) async {
    saved.add(reservation);
  }
}

/// The three hotels seeded into Firestore for this lab.
const List<Hotel> seedHotels = <Hotel>[
  Hotel(
    id: 'h1',
    name: 'Hotel Seri Pandan',
    city: 'Kota Samarahan',
    pricePerNight: 180,
    latitude: 1.46829,
    longitude: 110.42905,
  ),
  Hotel(
    id: 'h2',
    name: 'Riverside Majestic',
    city: 'Kuching',
    pricePerNight: 260,
    latitude: 1.55742,
    longitude: 110.34390,
  ),
  Hotel(
    id: 'h3',
    name: 'Summer Lodge',
    city: 'Kuching',
    pricePerNight: 120,
    latitude: 1.45502,
    longitude: 110.45881,
  ),
];
